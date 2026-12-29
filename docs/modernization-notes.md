# Modernization notes

One thing changes per step. After each step `scripts/test-all.sh` must run the same tests as the baseline.

| Step | Status | Tag |
|---|---|---|
| 0. Baseline: Gradle, Java 8, Spring Boot 2.2 | done | `baseline-green` |
| 1. Gradle to Maven | done | `maven-only` |
| 2. Spring Boot 2.2 to 2.7, still Java 8 | in progress | |
| 3. Java 8 to 17 | | |
| 4. Spring Boot 3, `javax` to `jakarta`, Sleuth to Micrometer Tracing | | |
| 5. Java 25 | | |
| 5b. Login with Keycloak | | |
| 6. Spring Boot 4 | | |

## Problems found in the application

Not caused by the upgrade and not fixed yet.

1. **`delivery-service` stops listening after one bad message.** An order for an unknown restaurant
   throws an exception and the consumer terminates. The health endpoint still returns 200.
2. **`delivery-service` calls itself `ftgo-order-service`** in logs and Zipkin (`spring.application.name`).
3. **`consumer-service` has no Zipkin address** in `docker-compose.yml`, so its traces are lost.
4. **No authentication.** Anyone can read the orders of any customer by sending a `consumerId`.
5. **`kubernetes-deploy-all.sh` reads `cdc-services/`, but the folder is `cdc-service/`.**
   The CDC service is not deployed, so sagas would never move forward.

## Written is not the same as real

- `gradle.properties` said Spring Boot 2.2.6, the services ran 2.2.5. A BOM changed the version.
- The project is "Java 8", but the Docker image runs Java 17.

## Step 2: Spring Boot 2.2 to 2.7

| Library | Before | After |
|---|---|---|
| Spring Boot | 2.2.5 | 2.7.18 |
| Spring Cloud | Sleuth 2.2.2, Contract 2.2.0 | 2021.0.9 (one BOM for both) |
| Eventuate platform | 2022.0 | 2023.1 |

How the versions were chosen: last 2.7 release first, then what its BOM manages, then the matching
Spring Cloud release train. For Eventuate: the release that was itself built with Boot 2.7.

What broke:

- **`spring-cloud-starter-zipkin` is gone in Sleuth 3.** It only combined two libraries.
  Use `spring-cloud-sleuth-zipkin` next to `spring-cloud-starter-sleuth`.
- **`TRACING_FILTER_ORDER` moved** from `TraceWebServletAutoConfiguration` to `SleuthWebProperties`.
  Same value, so the filter order did not change.
- **A dead Maven repository.** Spring Cloud Contract 3.1 still lists `maven.restlet.org`. It now redirects
  to a company web site, so Maven saved HTML pages as `.pom` files. The root POM points that
  repository id to Maven Central.
  Security lesson: whoever owns an old repository address can put files into your build.

Still to do:

- **Database change.** Eventuate 2023.1 adds the column `message_partition` to the `message` table and
  renames its SQL files. `docker/mysql/Dockerfile` downloads them by name.
- **JUnit 4 tests can be skipped silently.** Since Boot 2.4 the vintage engine is not included.
  The build can be green with zero tests, so always check the test count.
