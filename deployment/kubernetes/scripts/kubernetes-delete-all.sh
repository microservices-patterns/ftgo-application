#! /bin/bash -e

kubectl delete -f <(cat services/*/src/deployment/kubernetes/*.yml deployment/kubernetes/*/*.yml)
