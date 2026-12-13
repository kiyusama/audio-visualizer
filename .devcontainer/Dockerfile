FROM docker.io/nvidia/cuda:13.5.1-devel-ubuntu24.04

ENV SHELL=/bin/zsh
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

RUN apt-get update && \
  apt-get install -y --no-install-recommends \
  git \
  zsh \
  sudo \
  ca-certificates \
  build-essential \
  cmake \
  pkg-config \
  gdb \
  libpulse-dev \
  pulseaudio-utils && \
  rm -rf /var/lib/apt/lists/*

ARG USERNAME=ubuntu
RUN usermod --shell /bin/zsh ${USERNAME} && \
  echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} && \
  chmod 0440 /etc/sudoers.d/${USERNAME}

USER ${USERNAME}
WORKDIR /home/${USERNAME}

RUN touch ~/.zshrc
