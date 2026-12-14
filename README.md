# Loja Teste

Projeto pequeno para testar o Clone Lab: site (nginx) + API (Node) + SQL Server.

## Como subir

```bash
cp .env.example .env            # preencha DB_PASSWORD (senha forte: ver abaixo)
cp api/.env.example api/.env    # mesma senha em DB_PASSWORD; PAGAMENTOS_TOKEN
make deploy                     # integrações reais
make populate                   # (opcional) produtos de exemplo
```

Com mocks (só nas branches que têm `docker-compose.mock.yml`):

```bash
make deploy-test
make populate-test
```

Abra `http://localhost:8080` (ou a porta de `NGINX_PORT`).

## Banco (SQL Server 2022)

- Usuário `sa`; a senha (`DB_PASSWORD`) precisa de 8+ caracteres com 3 destes: maiúscula, minúscula, número, símbolo.
- A imagem do SQL Server não cria bancos sozinha: `db/init/entrypoint.sh` sobe o servidor e, na **primeira vez**
  (volume novo), roda `db/init/*.sql` (cria o banco `DB_DATABASE` e as tabelas).
- `CARREGAR_DADOS_INICIAIS=1` (padrão): na criação também roda `db/init/dados/*.sql`, e o banco já nasce com produtos.
  Com `0`, só a estrutura.
- `make populate` / `make populate-test` inserem mais produtos (de exemplo / fictícios dos mocks).
- DBeaver: `localhost`, porta `DB_PORT`, usuário `sa`, banco `loja` ("Trust server certificate" ligado).
- Cada SQL Server usa ~1 a 2 GB de memória.

A página mostra a origem dos dados, o modo (real/mock), a branch e a versão da API.
Requer `envsubst` (pacote `gettext-base`) para gerar `web/config.js`.
