#! /bin/bash -e

cd "$(dirname "$0")/.."
mvn -pl :ftgo-end-to-end-tests -am verify -DskipTests -DskipE2e=false
