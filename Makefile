.RECIPEPREFIX = >
.PHONY: test audit build up monitor down
test:
> pytest --cov=app --cov-report=term-missing --cov-fail-under=80
audit:
> pip-audit -r requirements.txt
build:
> docker build -t capstone-app:local .
up:
> docker compose up -d --build
monitor:
> docker compose --profile monitoring up -d
down:
> docker compose --profile monitoring down
