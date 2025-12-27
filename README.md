# Thor Robot - Docker Configuration

Isaac ROS Docker environment configuration for Thor robot.

## Components

- **Dockerfile**: Custom Isaac ROS image with depthai, utils
- **rebuild_isaac_ros_image.sh**: Builds `isaac_ros_dev-aarch64-custom-final` image
- **start_isaac_ros_daemon.sh**: Creates/connects to `isaac-custom-container`
- **.thor_bashrc**: Auto-start script (runs thor.launch in tmux)
- **isaac-ros.service**: Systemd service for boot startup

## Usage

### Build Docker Image
```bash
cd ~/workspaces/isaac_ros-dev
./rebuild_isaac_ros_image.sh
```

### Start Container
```bash
~/start_isaac_ros_daemon.sh
# or use alias: isaac_ros
```

### Auto-Start on Boot
```bash
sudo systemctl enable isaac-ros.service
sudo systemctl start isaac-ros.service
```

## Container Details

- **Image**: isaac_ros_dev-aarch64-custom-final
- **Container**: isaac-custom-container
- **GPU**: Connected
- **Mounts**: ~/workspaces → /workspaces

## Workflow

1. Systemd starts `isaac-ros.service` on boot
2. Service runs `start_isaac_ros_daemon.sh`
3. Docker starts container
4. Container runs `.thor_bashrc`
5. `.thor_bashrc` launches `robot_ws/ros/thor.launch` in tmux

## Related Repositories

- `thor-robot-ws` - Launch files mounted into container
- `thor-ros-packages` - ROS2 packages built in container
