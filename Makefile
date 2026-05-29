.PHONY: start stop restart reset logs status update backup shell help \
        tailscale-start tailscale-stop tailscale-restart tailscale-status tailscale-up tailscale-down tailscale-logs

TAILSCALE_DIR := $(HOME)/tailscale

help:
	@echo ""
	@echo "  Bala's Drive - Nextcloud Manager"
	@echo ""
	@echo "  make start             - Start all services"
	@echo "  make stop              - Stop all services"
	@echo "  make restart           - Restart all services"
	@echo "  make reset             - WIPE everything and start fresh"
	@echo "  make logs              - Follow live logs"
	@echo "  make status            - Show running containers"
	@echo "  make update            - Pull latest images and restart"
	@echo "  make backup            - Backup data folder to ~/nextcloud-backup"
	@echo "  make shell             - Open shell inside Nextcloud container"
	@echo "  make open              - Open Nextcloud in browser"
	@echo ""
	@echo "  Tailscale (isolated in Docker)"
	@echo "  make tailscale-start   - Start Tailscale container"
	@echo "  make tailscale-stop    - Stop Tailscale container"
	@echo "  make tailscale-restart - Restart Tailscale container"
	@echo "  make tailscale-status  - Show Tailscale connection status"
	@echo "  make tailscale-up      - Connect to Tailscale network"
	@echo "  make tailscale-down    - Disconnect from Tailscale network"
	@echo "  make tailscale-logs    - Follow Tailscale container logs"
	@echo ""

start:
	@echo "Starting Bala's Drive..."
	mkdir -p /home/balavigneshkumar/nextcloud-data
	docker compose up -d
	@sleep 3 && podman unshare chmod -R o+rx /home/balavigneshkumar/nextcloud-data 2>/dev/null || true
	@echo "Done! Open https://localhost:8443"

stop:
	@echo "Stopping Bala's Drive..."
	docker compose down

restart:
	@echo "Restarting Bala's Drive..."
	docker compose down
	docker compose up -d

reset:
	@echo ""
	@echo "WARNING: This will DELETE all data, database, and config!"
	@read -p "Type YES to confirm: " confirm && [ "$$confirm" = "YES" ] || (echo "Aborted." && exit 1)
	docker compose down -v
	sudo rm -rf /home/balavigneshkumar/nextcloud-data
	mkdir -p /home/balavigneshkumar/nextcloud-data
	docker compose up -d
	@echo "Reset complete. Open https://localhost:8443"

logs:
	docker compose logs -f nextcloud

logs-db:
	docker compose logs -f db

status:
	docker compose ps

update:
	@echo "Pulling latest images..."
	docker compose pull
	docker compose up -d
	@echo "Update complete."

backup:
	@echo "Backing up data..."
	mkdir -p /home/balavigneshkumar/nextcloud-backup
	docker compose exec -T nextcloud php occ maintenance:mode --on
	sudo cp -r /home/balavigneshkumar/nextcloud-data /home/balavigneshkumar/nextcloud-backup/data-$(shell date +%Y%m%d-%H%M%S)
	docker compose exec -T nextcloud php occ maintenance:mode --off
	@echo "Backup saved to ~/nextcloud-backup"

shell:
	docker exec -it nextcloud-app bash

open:
	xdg-open https://localhost:8443 2>/dev/null || echo "Open https://localhost:8443 in your browser"

# --- Tailscale (isolated Docker container) ---

tailscale-start:
	@echo "Starting Tailscale container..."
	docker compose -f $(TAILSCALE_DIR)/docker-compose.yml --env-file $(TAILSCALE_DIR)/.env up -d
	@echo "Tailscale container started."

tailscale-stop:
	@echo "Stopping Tailscale container..."
	docker compose -f $(TAILSCALE_DIR)/docker-compose.yml down

tailscale-restart:
	@echo "Restarting Tailscale container..."
	docker compose -f $(TAILSCALE_DIR)/docker-compose.yml --env-file $(TAILSCALE_DIR)/.env down
	docker compose -f $(TAILSCALE_DIR)/docker-compose.yml --env-file $(TAILSCALE_DIR)/.env up -d

tailscale-status:
	@docker exec tailscale tailscale status 2>/dev/null || echo "Tailscale container is not running."

tailscale-up:
	@docker exec tailscale tailscale up 2>/dev/null || echo "Start the container first: make tailscale-start"

tailscale-down:
	@docker exec tailscale tailscale down 2>/dev/null || echo "Tailscale container is not running."

tailscale-logs:
	docker compose -f $(TAILSCALE_DIR)/docker-compose.yml logs -f tailscale
