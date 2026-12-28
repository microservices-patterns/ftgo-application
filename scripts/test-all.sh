#!/bin/bash
# Runs every test, then compares the test names with scripts/baseline-tests.txt
# WARNING: removes the existing containers and their data
source "$(dirname "$0")/common.sh"
failed=0

dc down >/dev/null 2>&1
dc up -d mysql zookeeper kafka dynamodblocal dynamodblocal-init >/dev/null 2>&1
wait_for_mysql || exit 1
sleep 15
mvn -B -fae clean verify -DskipITs=false > logs/unit-integration.log 2>&1; rc=$?
echo "unit + integration: mvn=$rc"; [ $rc = 0 ] || failed=1

scripts/up.sh || failed=1
scripts/test-e2e.sh > logs/e2e.log 2>&1; rc=$?
echo "end-to-end: mvn=$rc"; [ $rc = 0 ] || failed=1

for s in delivery order; do scripts/test-component.sh $s || failed=1; done
python3 scripts/compare_tests.py || failed=1
[ $failed = 0 ] && echo "ALL GREEN" || echo "FAILED"
exit $failed
