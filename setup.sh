#!/bin/bash

COLOR_REST="$(tput sgr0)"
COLOR_GREEN="$(tput setaf 2)"

DEFAULT_PROJECT=`basename $PWD`
DEFAULT_TEAM="cko-data-platform"
DEFAULT_LANGUAGE="sql"
DEFAULT_EKS_CLUSTER="data-platform-eks"

# Function to set DOCKER_IMAGE_TAG based on language
set_docker_image_tag() {
    local language="$1"
    case "$language" in
        java)
            DOCKER_IMAGE_TAG="1_18-main-hive"
            ;;
        sql)
            DOCKER_IMAGE_TAG="1_18-main-sql"
            ;;
        python)
            DOCKER_IMAGE_TAG="1_18-main-python"
            ;;
        *)
            echo "Unsupported language: $language"
            ;;
    esac
}

read -p "Enter Your GitHub Organisation [${DEFAULT_TEAM}]: " TEAM
TEAM=${TEAM:-${DEFAULT_TEAM}}
echo "export TEAM=${TEAM}" >> settings.props

read -p "Enter Your GitHub Repository Name [${DEFAULT_PROJECT}]: " PROJECT
PROJECT=${PROJECT:-${DEFAULT_PROJECT}}
echo "export PROJECT=${PROJECT}" >> settings.props

read -p "Pick Your Language (python|java|sql) [${DEFAULT_LANGUAGE}]: " LANGUAGE
LANGUAGE=${LANGUAGE:-${DEFAULT_LANGUAGE}}
echo "export LANGUAGE=${LANGUAGE}" >> settings.props

set_docker_image_tag "$LANGUAGE"
echo "export IMAGE_TAG=${DOCKER_IMAGE_TAG}" >> settings.props

printf '%b ' "\033[1m"Preparing Template Variables: "\033[0m"
source settings.props
printf '%s%s%s\n' $COLOR_GREEN ' OK' $COLOR_REST

printf '%b ' "\033[1m"Configuring Project Setup: "\033[0m"
envsubst < .templates/base/settings.gradle > settings.gradle
printf '%s%s%s\n' $COLOR_GREEN ' OK' $COLOR_REST

echo "export DEFAULT_EKS_CLUSTER=${DEFAULT_EKS_CLUSTER}" >> settings.props
source settings.props

case "$LANGUAGE" in
  java|python|sql)
    printf '\033[1mUnpacking %s Pattern: \033[0m' "$LANGUAGE"
    mv ./src ./src.$(date "+%Y.%m.%d-%H.%M.%S") || true
    tar -zxvf ".templates/src/${LANGUAGE}.tgz"

    printf '%s%s%s\n' $COLOR_GREEN ' OK' $COLOR_REST

    if [ "$LANGUAGE" = "java" ]; then
      printf '\033[33;1mWarning: Please make sure you are using Java 11\033[0m\n'
    fi
    ;;
  *)
    echo "Unsupported language: $LANGUAGE"
    ;;
esac

printf '%b ' "\033[1m"Configuring Build Pipeline: "\033[0m"
envsubst < .templates/workflows/build-qa.yaml > .github/workflows/build-qa.yaml
envsubst < .templates/workflows/build-sbox.yaml > .github/workflows/build-sbox.yaml
envsubst < .templates/workflows/build-prod.yaml > .github/workflows/build-prod.yaml
envsubst '$PROJECT' < .templates/spacelift/config.yml > .spacelift/config.yml
printf '%s%s%s\n' $COLOR_GREEN ' OK' $COLOR_REST

printf '%b ' "\033[1m"Configuring IAC boilerplate: "\033[0m"
envsubst < .templates/iac/spacelift.tf > iac/spacelift.tf
envsubst < .templates/iac/topics/variables.tf > iac/topics/variables.tf
printf '%s%s%s\n' $COLOR_GREEN ' OK' $COLOR_REST

printf '%b ' "\033[1m"Configuring boilerplate Dockerfile: "\033[0m"
BASE_IMAGE="791259062566.dkr.ecr.eu-west-1.amazonaws.com/cko-dp/flink:1_20-v0.6.3"
# Check the value of the LANGUAGE variable
if [ "$LANGUAGE" == "java" ]; then
    export FINAL_IMAGE="$BASE_IMAGE"
else
    export FINAL_IMAGE="${BASE_IMAGE}-${LANGUAGE}"
fi

envsubst '$FINAL_IMAGE' < .templates/docker/Dockerfile > ./docker/Dockerfile
printf '%s%s%s\n' $COLOR_GREEN ' OK' $COLOR_REST
