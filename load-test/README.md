# Load Test

Gatling load tests for the Java Restaurant Microservices. All requests go through the Gateway Service (`http://127.0.0.1:9099`).

## Tech Stack

- **Language:** Java, Gatling Java DSL
- **Build:** Gradle, Gatling Gradle Plugin

## Simulations

- `MenuAggregateByIdLoadTest` - `GET /v1/menu-aggregate/{id}` with a random menu id from 1 to 3 (public endpoint).
- `MenuAggregateListLoadTest` - `GET /v1/menu-aggregate?category=DRINKS` (public endpoint).
- `OrdersServiceLoadTest` - `POST /v1/menu-orders` as users `max` and `jane`. Access tokens are fetched from Keycloak with the password grant before the load starts and refreshed every 3 minutes.

Every simulation uses the same open injection profile:

1. 2 RPS for 10 seconds, ramp up to 100 RPS, and hold for 30 seconds.
2. Ramp up to 200 RPS and hold for 30 seconds.
3. Ramp up to the peak `RPS` and hold for `PEAK_PHASE_DURATION`.

A request fails if it takes longer than `HTTP_REQUEST_TIMEOUT_MILLIS` or returns an unexpected status. Peak load and timeouts are set in `Constants.java` (2000 RPS for 10 minutes by default; lower them on a laptop).

## Run

Start the deployment and create menu items `One`, `Two`, `Three` (e.g. with `../submit_requests.sh`) first.

```bash
# Run one simulation
./gradlew gatlingRun-ru.itlab.loadtest.MenuAggregateByIdLoadTest
./gradlew gatlingRun-ru.itlab.loadtest.MenuAggregateListLoadTest
./gradlew gatlingRun-ru.itlab.loadtest.OrdersServiceLoadTest

# Run all simulations
./gradlew gatlingRun
```

HTML reports are generated in `build/reports/gatling/`. Watch the services under load in Grafana: http://localhost:3000
