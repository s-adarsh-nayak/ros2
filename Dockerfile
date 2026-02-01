FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=kilted

# ----------------------------
# Core system deps
# ----------------------------
RUN apt-get update && apt-get install -y \
    locales \
    curl \
    gnupg2 \
    lsb-release \
    software-properties-common \
    build-essential \
    git \
    wget \
    && rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# ----------------------------
# ROS 2 Kilted Kaiju repo
# ----------------------------
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    | gpg --dearmor -o /usr/share/keyrings/ros-archive-keyring.gpg

RUN echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] \
    http://packages.ros.org/ros2/ubuntu noble main" \
    > /etc/apt/sources.list.d/ros2.list

# ----------------------------
# Gazebo (latest gz-* stack)
# ----------------------------
RUN curl -sSL https://packages.osrfoundation.org/gazebo.gpg \
    | gpg --dearmor -o /usr/share/keyrings/gazebo-archive-keyring.gpg

RUN echo "deb [signed-by=/usr/share/keyrings/gazebo-archive-keyring.gpg] \
    http://packages.osrfoundation.org/gazebo/ubuntu-stable noble main" \
    > /etc/apt/sources.list.d/gazebo.list

# ----------------------------
# Install ROS 2 + Gazebo
# ----------------------------
RUN apt-get update && apt-get install -y \
    ros-kilted-desktop \
    ros-kilted-ros-gz \
    gz-harmonic \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    && rm -rf /var/lib/apt/lists/*

# ----------------------------
# rosdep
# ----------------------------
RUN rosdep init || true
RUN rosdep update

# ----------------------------
# Environment
# ----------------------------
RUN echo "source /opt/ros/kilted/setup.bash" >> /root/.bashrc

WORKDIR /root

CMD ["bash"]
