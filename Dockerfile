FROM ros:humble-ros-base

# ===== 1. 拷入主机已装好的 OpenVINO 2025.3 =====
COPY openvino_2025.tgz /tmp/
RUN tar -C /usr -xzf /tmp/openvino_2025.tgz && rm /tmp/openvino_2025.tgz
ENV OpenVINO_DIR=/usr/lib/cmake/openvino2025.3.0

# create workspace
RUN mkdir -p /ros_ws/src
WORKDIR /ros_ws/

# clone projects
RUN git clone https://github.com/MOR595/gdrm.git --depth=1 /tmp/gdrm && \
    mv /tmp/gdrm/src/* /ros_ws/src/ && \
    mv /tmp/gdrm/rm_vision_bringup /ros_ws/src/ 2>/dev/null || true && \
    rm -rf /tmp/gdrm

# install dependencies and some tools

RUN apt-get update && rosdep install --from-paths src --ignore-src -r -y && \
    apt-get install ros-humble-foxglove-bridge wget htop vim -y
#  （临时不删缓存，方便后续调试，想删再打开即可）
#    rm -rf /var/lib/apt/lists/*

# setup zsh
#RUN sh -c "$(wget -O- https://ghproxy.com/https://github.com/deluan/zsh-in-docker/releases/download/v1.1.2/zsh-in-docker.sh)" -- \
#    -t jispwoso -p git \
#    -p https://ghproxy.com/https://github.com/zsh-users/zsh-autosuggestions \
#    -p https://ghproxy.com/https://github.com/zsh-users/zsh-syntax-highlighting && \
#    chsh -s /bin/zsh && \
#    rm -rf /var/lib/apt/lists/**

# build
RUN . /opt/ros/humble/setup.sh && colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=Release

# setup .zshrc
RUN echo 'export TERM=xterm-256color\n\
source /ros_ws/install/setup.zsh\n\
eval "$(register-python-argcomplete3 ros2)"\n\
eval "$(register-python-argcomplete3 colcon)"\n'\
>> /root/.zshrc

# source entrypoint setup
RUN sed --in-place --expression \
      '$isource "/ros_ws/install/setup.bash"' \
      /ros_entrypoint.sh
