#!/bin/bash
set -e
cd "$(dirname "$0")"

./download_debezium.sh

# Recreate containers and clean volumes (db-data, kafka-data, connect-data) for a fresh start
docker compose down -v
docker compose up -d
