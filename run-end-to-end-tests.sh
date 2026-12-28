#! /bin/bash -e

mvn -pl :ftgo-end-to-end-tests -am verify -DskipTests -DskipE2e=false
