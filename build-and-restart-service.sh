#! /bin/bash -e

for SN in $* ; do

    mvn -pl :${SN?} -am package -DskipTests
    docker compose build ${SN?}
    docker compose up -d ${SN?}
done

docker compose logs -f $*

