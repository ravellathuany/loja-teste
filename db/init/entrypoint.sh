#!/bin/bash
# A imagem do SQL Server não tem docker-entrypoint-initdb.d (como o Postgres).
# Este script sobe o servidor, espera ficar pronto e, só na primeira vez (volume novo),
# roda os scripts db/init/*.sql com a variável BANCO = $DB_DATABASE. Depois fica esperando o servidor.
set -u
MARCA=/var/opt/mssql/.loja-inicializado

/opt/mssql/bin/sqlservr &
pid=$!

SQLCMD=/opt/mssql-tools18/bin/sqlcmd
export SQLCMDPASSWORD="$MSSQL_SA_PASSWORD"

if [ ! -f "$MARCA" ]; then
  echo "[init] esperando o SQL Server aceitar conexões..."
  for i in $(seq 1 90); do
    "$SQLCMD" -C -S localhost -U sa -Q "SELECT 1" -b >/dev/null 2>&1 && break
    if ! kill -0 "$pid" 2>/dev/null; then echo "[init] o SQL Server parou (veja as mensagens acima)"; exit 1; fi
    sleep 1
  done
  scripts=(/docker-entrypoint-initdb.d/*.sql)
  # Dados já preenchidos: opcionais (CARREGAR_DADOS_INICIAIS=1). O Clone Lab grava 0 ou 1 conforme a opção escolhida.
  if [ "${CARREGAR_DADOS_INICIAIS:-0}" = 1 ]; then
    scripts+=(/docker-entrypoint-initdb.d/dados/*.sql)
  else
    echo "[init] CARREGAR_DADOS_INICIAIS=${CARREGAR_DADOS_INICIAIS:-0}: só a estrutura, sem dados"
  fi
  for f in "${scripts[@]}"; do
    echo "[init] rodando $f no banco ${DB_DATABASE}"
    "$SQLCMD" -C -S localhost -U sa -b -f 65001 -v BANCO="$DB_DATABASE" -i "$f" || { echo "[init] falhou: $f"; kill "$pid"; exit 1; }
  done
  touch "$MARCA"
  echo "[init] banco ${DB_DATABASE} pronto"
fi

wait "$pid"
