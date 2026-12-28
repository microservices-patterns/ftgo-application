#!/bin/bash
# Starts everything from scratch. Build the jars first: mvn clean verify
# WARNING: removes the existing containers and their data
source "$(dirname "$0")/common.sh"

dc down >/dev/null 2>&1
dc build > logs/compose-build.log 2>&1 || { echo "image build failed, see logs/compose-build.log"; exit 1; }
dc up -d mysql zookeeper kafka >/dev/null 2>&1
wait_for_mysql || exit 1
dc up -d >/dev/null 2>&1

failed=0
for x in consumer-service:8081 order-service:8082 kitchen-service:8083 restaurant-service:8084 \
         accounting-service:8085 order-history-service:8086 api-gateway:8087 delivery-service:8089; do
  s=ftgo-${x%:*}; code=$(wait_for_health ${x#*:})
  # is the container really running the jar we just built?
  a=$(sha256sum < services/$s/target/$s.jar); b=$(dc exec -T $s sha256sum service.jar)
  [ "${a:0:64}" = "${b:0:64}" ] && jar=current || jar=OLD-JAR
  echo "$code $jar $s"
  [ "$code $jar" = "200 current" ] || failed=1
done
exit $failed
