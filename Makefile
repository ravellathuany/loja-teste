# Loja Teste: comandos do dia a dia.
# As portas e senhas vêm do .env (copie de .env.example).
include .env
export

.PHONY: deploy populate build down logs config-web deploy-prod

## Sobe com as integrações reais (pagamentos de verdade)
deploy: config-web
	docker compose up -d
	@echo "Loja Teste no ar em $(APP_URL)"

## Dados de exemplo para as integrações reais (espera o banco ser criado pelo entrypoint)
populate:
	docker compose exec -T db sh -c 'until test -f /var/opt/mssql/.loja-inicializado; do sleep 1; done'
	docker compose exec -T db bash -c '/opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$$MSSQL_SA_PASSWORD" -d "$$DB_DATABASE" -b -f 65001 -i /dev/stdin' < dados/seed.sql

## Reconstrói a imagem da API (necessário depois de mudar api/)
build:
	docker compose build

down:
	docker compose down

logs:
	docker compose logs -f --tail=100

## Gera web/config.js a partir do template (usa envsubst, do pacote gettext-base)
config-web:
	envsubst < web/config.template.js > web/config.js

## Publica em produção. Não é usado pelo Clone Lab (deve aparecer como "ignorado" na detecção).
deploy-prod:
	kubectl apply -f k8s/
