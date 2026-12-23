.DEFAULT_GOAL := help

include .env
export

export PROJECT_ROOT=${shell pwd}


##@ Postgres

postgres-up: ## Поднять контейнер с postgres
	@docker compose up -d my-food-postgres

postgres-down: ## Удалить контейнер с postgres
	@docker compose down my-food-postgres

postgres-cleanup: ## Удалить контейнер с postgres вместе с его volume-файлами
	@read -p "Вы действительно удалить контейнер postgres и очистить все его volume-файлы? Данные будут утеряны. [y/n]: " ans; \
	if [ $$ans = "y" ]; then \
		docker compose down -v my-food-postgres && \
		echo "Контейнер postgres удалён, его volume-файлы очищены"; \
	else \
		echo "Операция отменена"; \
	fi

postgres-port-forward: ## Пробросить порт postgres на основную систему (5432 -> 5433)
	@docker compose up -d my-food-postgres-port-forwarder

postgres-port-close: ## Перекрыть проброс проста postgres (5432 -> 5433)
	@docker compose down my-food-postgres-port-forwarder


##@ Миграции

migrate-create: ## Создать up и down файлы новой миграции с заданием имени через параметр seq=<имя_миграции>
	@if [ -z "$(seq)" ]; then \
		echo "Отсутствует необходимый параметр seq. Пример: make migrate-create seq=init"; \
		exit 1; \
	fi; \
	docker compose run --rm --user $$(id -u):$$(id -g) my-food-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up: ## Накатить миграции
	@make migrate-action action=up

migrate-down: ## Откатить миграции
	@make migrate-action action=down

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "Отсутствует необходимый параметр action. Пример: make migrate-action action=up"; \
		exit 1; \
	fi; \
	docker compose run --rm my-food-postgres-migrate \
		-path /migrations \
		-database postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@my-food-postgres:5432/${POSTGRES_DB}?sslmode=disable \
		"$(action)"


##@ Общее

help: ## Показать эту справку
	@awk 'BEGIN {FS = ":.*##"; printf "\nИспользование:\n  make \033[36m<команда> [параметры]\033[0m\n"} \
		/^[a-zA-Z0-9_-]+:.*?##/ { printf "  \033[36m%-24s\033[0m %s\n", $$1, $$2 } \
		/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)
