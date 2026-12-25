#!/bin/bash

# Automatically recreates containers sharing Gluetun's network namespace
# whenever Gluetun starts or restarts.

set -Eeuo pipefail

# Path to the directory containing the Docker Compose file.
# Change this path if your Compose file is stored elsewhere.

COMPOSE_DIR="/opt/qbittorrent"

while true; do
    echo "Listening for Gluetun start events..."

    docker events \
        --filter type=container \
        --filter container=gluetun \
        --filter event=start \
        --format '{{.Action}}' |
    while read -r event; do

        echo "Gluetun started. Waiting for healthy status..."

        # Wait up to 120 seconds for Gluetun to become healthy.
        for attempt in {1..60}; do
            status=$(docker inspect \
                -f '{{.State.Health.Status}}' gluetun 2>/dev/null || true)

            if [[ "$status" == "healthy" ]]; then
                break
            fi

            sleep 2
        done

        if [[ "$status" != "healthy" ]]; then
            echo "Gluetun did not become healthy. Skipping recreation."
            continue
        fi

        echo "Gluetun is healthy. Recreating dependent containers..."

        cd "$COMPOSE_DIR"

        docker compose up -d --force-recreate --no-deps \
            qbittorrent prowlarr flaresolverr

        echo "Dependent containers recreated successfully."
    done

    echo "Docker Events disconnected. Reconnecting..."
    sleep 2
done
