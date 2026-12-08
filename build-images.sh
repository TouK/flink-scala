#!/bin/bash
set -e

VERSION=$(sbt --no-colors -Dsbt.supershell=false "show version" | grep "info" | tail -1 | awk '{print $2}')
FLINK_VERSION=$(sbt --no-colors -Dsbt.supershell=false "show flinkV" | grep "info" | tail -1 | awk '{print $2}')
echo "FLINK_SCALA_VERSION: ${VERSION}"
echo "FLINK_VERSION: ${FLINK_VERSION}"

if [[ "$1" == "--push" ]]; then
  OUTPUT_TYPE="registry"
else
  OUTPUT_TYPE="docker"
fi

JAR="flink-scala-assembly-${VERSION}.jar"
if [[ ! -f "$JAR" ]]; then
  sbt "+clean; +assembly"
  cp "target/scala-2.13/${JAR}" .
fi

IMAGE_TAG="${VERSION}-flink${FLINK_VERSION}-scala_2.13"
echo "Building Docker image with version: $IMAGE_TAG"

docker buildx build \
  --build-arg FLINK_VERSION=$FLINK_VERSION \
  --build-arg FLINK_SCALA_VERSION=$VERSION \
  --platform linux/amd64,linux/arm64 \
  --tag touk/flink:$IMAGE_TAG \
  --output=type=$OUTPUT_TYPE .
