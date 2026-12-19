#!/bin/bash
# Downloads the Debezium PostgreSQL connector plugin for Kafka Connect
# into ./debezium/debezium-connector-postgres (mounted into the "connect" container).
set -euo pipefail

DEBEZIUM_VERSION="${DEBEZIUM_VERSION:-2.5.1.Final}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="$SCRIPT_DIR/debezium"
PLUGIN_DIR="$TARGET_DIR/debezium-connector-postgres"
URL="https://repo1.maven.org/maven2/io/debezium/debezium-connector-postgres/${DEBEZIUM_VERSION}/debezium-connector-postgres-${DEBEZIUM_VERSION}-plugin.tar.gz"

if [ -f "$PLUGIN_DIR/debezium-connector-postgres-${DEBEZIUM_VERSION}.jar" ]; then
  echo "Debezium connector ${DEBEZIUM_VERSION} is already downloaded"
  exit 0
fi

echo "Downloading Debezium connector ${DEBEZIUM_VERSION}..."
rm -rf "$PLUGIN_DIR"
curl -fsSL "$URL" | tar -xz -C "$TARGET_DIR"
echo "Debezium connector extracted to $PLUGIN_DIR"
