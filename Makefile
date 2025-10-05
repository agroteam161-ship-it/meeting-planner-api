.PHONY: up down test lint clean migrate

# Start all services
up:
	docker-compose up -d

# Stop all services
down:
	docker-compose down

# Run tests
test:
	docker-compose exec api pytest tests/ -v

# Run linting
lint:
	docker-compose exec api flake8 app/ tests/
	docker-compose exec api black --check app/ tests/

# Format code
format:
	docker-compose exec api black app/ tests/

# Clean up containers and volumes
clean:
	docker-compose down -v
	docker system prune -f

# Run database migrations
migrate:
	docker-compose exec api alembic upgrade head

# Create new migration
migration:
	docker-compose exec api alembic revision --autogenerate -m "$(msg)"

# Show logs
logs:
	docker-compose logs -f

# Access database
db:
	docker-compose exec postgres psql -U postgres -d meeting_planner

# Access Redis
redis:
	docker-compose exec redis redis-cli
