#!/bin/bash
# usage: scripts/test-component.sh order|delivery
# Each service is tested alone: the test plays the role of the other services
source "$(dirname "$0")/common.sh"
case $1 in order) port=8082;; delivery) port=8089;; *) echo "usage: $0 order|delivery"; exit 1;; esac
s=ftgo-$1-service

dc down >/dev/null 2>&1
dc build $s > logs/compose-build.log 2>&1 || { echo "image build failed, see logs/compose-build.log"; exit 1; }
dc up -d mysql zookeeper kafka >/dev/null 2>&1
wait_for_mysql || exit 1
dc up -d $s >/dev/null 2>&1
echo "$s health=$(wait_for_health $port)"
mvn -B -pl :$s -am verify -DskipComponentTests=false > logs/component-$1.log 2>&1; rc=$?
echo "component $1: mvn=$rc"
exit $rc
