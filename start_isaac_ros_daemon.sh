#!/bin/bash

IMAGE_NAME="isaac_ros_dev-aarch64-custom-final"
CONTAINER_NAME="isaac-custom-container"
WORKSPACE_DIR="$HOME/workspaces/isaac_ros-dev"
MICROROS_DIR="$HOME/workspaces/microros_ws" 
GALATIC_AGENT_DIR="$HOME/workspaces/galactic_agent"
COLCON_DIR="$HOME/workspaces/colcon_ws"
MAIN_DIR="$HOME/workspaces" 
USER_NAME="devuser"

# Parse command line arguments
ATTACH=false
if [ "$1" == "--attach" ] || [ "$1" == "-a" ]; then
    ATTACH=true
fi

# Wait for Docker to be ready
while ! docker info > /dev/null 2>&1; do
    echo "Waiting for Docker to be ready..."
    sleep 5
done

echo "Starting Isaac ROS container..."

# Check if container is already running
if [ "$(docker ps -q -f name=$CONTAINER_NAME)" ]; then
    echo "✅ Container $CONTAINER_NAME is already running."
    if [ "$ATTACH" = true ]; then
        echo "🔗 Attaching to container..."
        docker exec -it --user $USER_NAME $CONTAINER_NAME bash
    fi
    exit 0
fi

# Check if container exists but is stopped
if [ "$(docker ps -aq -f name=$CONTAINER_NAME)" ]; then
    echo "▶️  Starting existing container $CONTAINER_NAME..."
    docker start $CONTAINER_NAME
    if [ $? -eq 0 ]; then
        echo "✅ Container started successfully."
        if [ "$ATTACH" = true ]; then
            echo "🔗 Attaching to container..."
            docker exec -it --user $USER_NAME $CONTAINER_NAME bash
        fi
        exit 0
    else
        echo "❌ Failed to start container."
        exit 1
    fi
fi

# Build image if not present
if [[ "$(docker images -q $IMAGE_NAME 2> /dev/null)" == "" ]]; then
    echo "❌ Docker image not found. Cannot create container."
    echo "Please run ~/workspaces/rebuild_isaac_ros_image.sh to build the image."
    exit 1
fi

# Create new container in detached mode
echo "🚀 Creating new container $CONTAINER_NAME..."
docker run -d --privileged \
  --network host \
  --ipc=host \
  --cap-add=SYS_NICE \
  --cap-add=IPC_LOCK \
  --cap-add=SYS_RESOURCE \
  --ulimit rtprio=99 \
  --ulimit memlock=-1:-1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  -v $HOME/.Xauthority:/home/$USER_NAME/.Xauthority:rw \
  -e DISPLAY \
  -e NVIDIA_VISIBLE_DEVICES=all \
  -e NVIDIA_DRIVER_CAPABILITIES=all \
  -e ISAAC_ROS_WS=/workspaces/isaac_ros-dev \
  -v /dev/bus/usb:/dev/bus/usb \
  -v /dev:/dev \
  -v $HOME/workspaces:/workspaces \
  --name $CONTAINER_NAME \
  --runtime nvidia \
  --user $USER_NAME \
  --restart unless-stopped \
  -w /workspaces \
  $IMAGE_NAME \
  /bin/bash /workspaces/container_entrypoint.sh
  #tail -f /dev/null

if [ $? -eq 0 ]; then
    echo "✅ Container created and started successfully."
    if [ "$ATTACH" = true ]; then
        echo "🔗 Attaching to container..."
        docker exec -it --user $USER_NAME $CONTAINER_NAME bash
    fi
    exit 0
else
    echo "❌ Failed to create container."
    exit 1
fi