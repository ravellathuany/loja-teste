# Loja Teste: comandos do dia a dia.
# As portas e senhas vêm do .env (copie de .env.example).
include .env
export

.PHONY: deploy deploy-test populate populate-test build down logs config-web deploy-prod

## Sobe com as integrações reais (pagamentos de verdade)
deploy: config-web
	docker compose up -d
	@echo "Loja Teste no ar em $(APP_URL)"

## Sobe com mocks no lugar das integrações (docker-compose.mock.yml só existe nas branches de mock)
deploy-test: config-web
	docker compose -f docker-compose.yml -f docker-compose.mock.yml up -d
	@echo "Loja Teste (mocks) no ar em $(APP_URL)"

## Dados de exemplo para as integrações reais (espera o banco ser criado pelo entrypoint)
populate:
	docker compose exec -T db sh -c 'until test -f /var/opt/mssql/.loja-inicializado; do sleep 1; done'
	docker compose exec -T db bash -c '/opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$$MSSQL_SA_PASSWORD" -d "$$DB_DATABASE" -b -f 65001 -i /dev/stdin' < dados/seed.sql

## Dados fictícios usados com os mocks
populate-test:
	docker compose -f docker-compose.yml -f docker-compose.mock.yml exec -T db sh -c 'until test -f /var/opt/mssql/.loja-inicializado; do sleep 1; done'
	docker compose -f docker-compose.yml -f docker-compose.mock.yml exec -T db bash -c '/opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$$MSSQL_SA_PASSWORD" -d "$$DB_DATABASE" -b -f 65001 -i /dev/stdin' < mocks/seed-mock.sql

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
