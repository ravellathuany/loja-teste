// API da Loja Teste: lê o banco (SQL Server) e consulta a integração de pagamentos (real ou mock).
const http = require('node:http');
const sql = require('mssql');

const VERSAO_API = '2';

const configBanco = {
  server: process.env.DB_HOST || 'db',
  port: Number(process.env.DB_PORT || 1433),
  user: process.env.DB_USERNAME || 'sa',
  password: process.env.DB_PASSWORD,
  database: process.env.DB_DATABASE,
  // SQL Server do Docker usa certificado próprio.
  options: { encrypt: false, trustServerCertificate: true },
  pool: { max: 5 },
};

let pool = null;
function conectar() {
  if (!pool) {
    pool = new sql.ConnectionPool(configBanco).connect().catch((e) => {
      pool = null;
      throw e;
    });
  }
  return pool;
}
const consulta = async (texto) => (await (await conectar()).request().query(texto)).recordset;

async function pagamentos() {
  const url = process.env.PAGAMENTOS_URL;
  if (!url) return { ok: false, erro: 'PAGAMENTOS_URL não configurada' };
  try {
    const r = await fetch(url, {
      signal: AbortSignal.timeout(3000),
      headers: { Authorization: `Bearer ${process.env.PAGAMENTOS_TOKEN || ''}` },
    });
    return { ok: r.ok, url, status: r.status, resposta: await r.json().catch(() => null) };
  } catch (e) {
    return { ok: false, url, erro: e.cause?.code || e.message };
  }
}

const rotas = {
  '/api/saude': async () => ({ ok: true, modo: process.env.APP_MODO || 'real', banco: (await consulta('SELECT 1 AS ok')).length === 1 }),
  '/api/versao': async () => ({ versao: VERSAO_API }),
  '/api/info': async () => Object.fromEntries((await consulta('SELECT chave, valor FROM info ORDER BY chave')).map((r) => [r.chave, r.valor])),
  '/api/produtos': () =>
    consulta(`SELECT p.id, p.nome, p.preco, p.origem, c.nome AS categoria
                FROM produtos p LEFT JOIN categorias c ON c.id = p.categoria_id
               ORDER BY p.id`),
  '/api/pagamentos': pagamentos,
};

http
  .createServer(async (req, res) => {
    const rota = rotas[req.url.split('?')[0]];
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    if (process.env.CORS_ORIGIN) res.setHeader('Access-Control-Allow-Origin', process.env.CORS_ORIGIN);
    if (!rota) {
      res.statusCode = 404;
      return res.end(JSON.stringify({ erro: 'rota não encontrada' }));
    }
    try {
      res.end(JSON.stringify(await rota()));
    } catch (e) {
      res.statusCode = 500;
      res.end(JSON.stringify({ erro: e.message }));
    }
  })
  .listen(3000, () => console.log(`API ${VERSAO_API} ouvindo na porta 3000 (modo ${process.env.APP_MODO || 'real'})`));
