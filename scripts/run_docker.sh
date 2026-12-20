#!/usr/bin/env bash
set -e

IMAGE_NAME="sophgo-build:latest"
CONTAINER_NAME="sophpi-build-env"

# Папка, где лежат и run_docker.sh, и Dockerfile (sophpi/scripts)
DOCKERFILE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Рабочая папка сборки на два уровня выше (~/devel/sophpi-test)
BUILD_DIR="$(cd "$DOCKERFILE_DIR/../.." && pwd)"

if ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
    echo ">>> Образ $IMAGE_NAME не найден. Собираю из $DOCKERFILE_DIR/Dockerfile..."
    docker build \
        --build-arg USER_ID="$(id -u)" \
        --build-arg GROUP_ID="$(id -g)" \
        -t "$IMAGE_NAME" \
        "$DOCKERFILE_DIR"
fi

if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    echo ">>> Подключаюсь к существующему контейнеру $CONTAINER_NAME..."
    docker start -ai "$CONTAINER_NAME"
else
    echo ">>> Создаю и запускаю новый контейнер $CONTAINER_NAME (рабочая папка: $BUILD_DIR)..."
    docker run -it \
        --name "$CONTAINER_NAME" \
        --network host \
        -v "$BUILD_DIR":"$BUILD_DIR" \
        -w "$BUILD_DIR" \
        "$IMAGE_NAME" /bin/bash
fi

