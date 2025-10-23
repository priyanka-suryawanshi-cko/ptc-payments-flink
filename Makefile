#set up a makefile to a: update the build.gradle build file, then build for a specific target.
#cp build/libs/CheckoutTest-0.1-SNAPSHOT-all.jar jobs/aggregator.jar
.PHONY: build docker-images all python bash
build: clean jar docker-images
all: build run
docker-run: credentials run
ECR_REGISTRY:="791259062566.dkr.ecr.eu-west-1.amazonaws.com"
AWS_PROFILE=default

localdev-up:
	sh run_local.sh $(AWS_PROFILE)

localdev-down:
	docker compose down

test:
	./gradlew test

jar: clean-jar
	./gradlew shadowJar
	cp build/libs/*.jar docker/flink/files/main.jar

python: clean
	cp src/*.py docker/flink/files/
	cp src/requirements.txt docker/flink/files/

sql: clean
	cp -r src/sql/* docker/flink/files/

clean:
	./gradlew clean
	mkdir -p docker/flink/files/
	rm -r docker/flink/files/* || true

clean-jar:
	./gradlew clean

credentials:
	okta-aws-cli --org-domain checkout.okta.com --oidc-client-id 0oar3nsvk7VtIvsL3357 --aws-acct-fed-app-id 0oa423kknpZCS07GJ357 --session-duration 43200 -b -z

sql-client:
	$(aws configure export-credentials --profile $(AWS_PROFILE) --format env) \
	docker compose exec jobmanager /opt/flink/bin/sql-client.sh

bash:
	docker compose exec jobmanager bash

.ONESHELL:
setup:
	sh setup.sh

run-sql:
	docker compose exec jobmanager /opt/flink/bin/flink run job/main.jar /opt/flink/jobs/task.sql
	open http://localhost:8082

run-python:
	docker compose exec jobmanager /opt/flink/bin/flink run --python /opt/flink/jobs/main.py
	open http://localhost:8082

run-java:
	docker compose exec jobmanager /opt/flink/bin/flink run /opt/flink/jobs/main.jar
	open http://localhost:8082

build-java: jar

build-python: python

build-sql: sql

test-sql:
	echo "OK"
