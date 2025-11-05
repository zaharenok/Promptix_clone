.PHONY: help install-backend install-all start-backend start-db stop-db seed-prompts test-backend clean

help:
	@echo "Available commands:"
	@echo "  make install-backend  - Install backend dependencies"
	@echo "  make install-all      - Install all dependencies"
	@echo "  make start-backend    - Start backend server"
	@echo "  make start-db         - Start MongoDB"
	@echo "  make stop-db          - Stop MongoDB"
	@echo "  make seed-prompts     - Seed default prompts"
	@echo "  make test-backend     - Run backend tests"
	@echo "  make clean            - Clean node_modules and build files"
	@echo "  make docker-up        - Start all services with Docker"
	@echo "  make docker-down      - Stop all Docker services"

install-backend:
	cd backend && npm install

install-all: install-backend
	@echo "All dependencies installed"

start-backend:
	cd backend && npm run dev

start-db:
	brew services start mongodb-community || sudo systemctl start mongod

stop-db:
	brew services stop mongodb-community || sudo systemctl stop mongod

seed-prompts:
	cd backend && node src/scripts/seedPrompts.js

test-backend:
	cd backend && npm test

clean:
	rm -rf backend/node_modules
	rm -rf backend/dist

docker-up:
	cd backend && docker-compose up -d

docker-down:
	cd backend && docker-compose down

docker-logs:
	cd backend && docker-compose logs -f
