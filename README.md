# Deployment

A Docker Compose deployment of the Java Restaurant Microservices with all required infrastructure: databases, Kafka, CDC, security, and observability.

Part of: https://github.com/topics/korjick-java-microservice-restaurant

## Services

| Service | Port | Repository |
|---|---|---|
| Config Server | `9095` | https://github.com/Korjick/config-server-jrm |
| Config Repository | - | https://github.com/Korjick/config-repository-jrm |
| Discovery Service | `8761` | https://github.com/Korjick/discovery-service-jrm |
| Gateway Service | `9099` | https://github.com/Korjick/gateway-service-jrm |
| Menu Service | `9091` | https://github.com/Korjick/menu-service-jrm |
| Orders Service | `9092` | https://github.com/Korjick/orders-service-jrm |
| Review Service | `9093` | https://github.com/Korjick/review-service-jrm |
| Menu Aggregate Service | `9094` | https://github.com/Korjick/menu-aggregate-service-jrm |
| Dispatcher Service | `9096` | https://github.com/Korjick/dispatcher-service-jrm |

## Tech Stack

- **Containerization:** Docker Compose, Cloud Native Buildpacks images
- **Database:** PostgreSQL (`15432`)
- **Messaging:** Apache Kafka in KRaft mode (`9097`), Confluent Schema Registry (`8081`), Avro
- **Change Data Capture:** Kafka Connect (`8083`), Debezium PostgreSQL Connector (Transactional Outbox)
- **Rate Limiting:** Redis (`6379`)
- **Security:** Keycloak (`8080`), OAuth2 / OpenID Connect, JWT
- **Observability:** Prometheus (`9090`), Grafana (`3000`), Loki (`3100`), Tempo (`3200`, Zipkin `9411`)
- **Load Testing:** Gatling

## Requirements

- Docker with Docker Compose v2, Java 25
- Bash (Git Bash on Windows), `curl`
- The `keycloak` hostname resolves to localhost, so tokens issued for `http://keycloak:8080` also work from the host:

```
# /etc/hosts (Windows: C:\Windows\System32\drivers\etc\hosts)
127.0.0.1 keycloak
```

Configuration is loaded by Config Server from the `main` branch of [config-repository-jrm](https://github.com/Korjick/config-repository-jrm) with the `prod` profile.

## Build and Run

```bash
# Build Docker images in every service repository
cd ../config-server-jrm && ./gradlew bootBuildImage
cd ../discovery-service-jrm && ./gradlew bootBuildImage
cd ../gateway-service-jrm && ./gradlew bootBuildImage
cd ../menu-service-jrm && ./gradlew bootBuildImage
cd ../orders-service-jrm && ./gradlew bootBuildImage
cd ../review-service-jrm && ./gradlew bootBuildImage
cd ../menu-aggregate-service-jrm && ./gradlew bootBuildImage
cd ../dispatcher-service-jrm && ./gradlew bootBuildImage
cd ../deployment-jrm

# Download the Debezium connector, clean volumes, and start all containers
./start_containers.sh

# Register the Debezium connector (after orders-service has applied its Flyway migrations)
./register_debezium.sh

# Stop all containers and remove volumes
docker compose down -v
```

The Debezium PostgreSQL connector is not stored in the repository. `download_debezium.sh` downloads it from Maven Central into `debezium/debezium-connector-postgres`, which is mounted into the `connect` container.

## Testing

- `./submit_requests.sh` - Create menu items, orders, and reviews through the gateway with Keycloak tokens.
- `./read_topics.sh` - Read the `v1.public.orders_outbox` and `v1.orders_dispatch` Kafka topics.
- `postman/` - Postman collection and environment with authorized, forbidden, and unauthorized requests.

Keycloak realm `itlab` is imported on startup from `keycloak/itlab-realm.json`:

- Users: `alex` (`ADMIN`), `jane` (`USER`), `max` (`USER`), password `password`.
- Client: `itlab-gateway`.
- Admin console: http://localhost:8080 (`user` / `password`).

## Observability

- Grafana: http://localhost:3000 - provisioned Gateway, JVM, Resilience4j, and Spring Boot Observability dashboards with logs (Loki) and traces (Tempo).
- Prometheus: http://localhost:9090 - scrapes `/actuator/prometheus` of the gateway and business services.
- Eureka: http://localhost:8761

## Load Testing

Gatling simulations for Menu Aggregate and Orders Service through the gateway. See [load-test](load-test/README.md).

```bash
cd load-test
./gradlew gatlingRun
```
