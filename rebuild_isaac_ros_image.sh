#!/bin/bash

IMAGE_NAME="isaac_ros_dev-aarch64-custom-final"
CONTAINER_NAME="isaac-custom-container"
DOCKERFILE_PATH="$HOME/workspaces/isaac_ros-dev/dockerfile"

echo "🛠️  Rebuilding Isaac ROS Docker image..."
echo "================================================"

# Check if Dockerfile exists
if [ ! -f "$DOCKERFILE_PATH" ]; then
    echo "❌ Error: Dockerfile not found at $DOCKERFILE_PATH"
    exit 1
fi

# Stop and remove existing container if it exists
if [ "$(docker ps -aq -f name=$CONTAINER_NAME)" ]; then
    echo "🛑 Stopping and removing existing container '$CONTAINER_NAME'..."
    docker stop $CONTAINER_NAME 2>/dev/null
    docker rm $CONTAINER_NAME 2>/dev/null
    echo "✅ Container removed."
fi

# Build the image
echo "🔨 Building Docker image '$IMAGE_NAME'..."
cd "$(dirname "$DOCKERFILE_PATH")"
docker build -t $IMAGE_NAME -f "$DOCKERFILE_PATH" .

if [ $? -eq 0 ]; then
    echo "✅ Image built successfully!"
    echo ""
    echo "To start the container, run:"
    echo "  ~/start_isaac_ros_daemon.sh"
else
    echo "❌ Image build failed!"
    exit 1
fi