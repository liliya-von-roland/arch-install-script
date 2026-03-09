#!/usr/bin/env bash

profile_init() {
  PROFILE_PACKAGES=(
    vim
    git
    networkmanager
    openssh
    base-devel
    curl
    wget
    unzip
    zip
    htop
    tmux
    python
    python-pip
    nodejs
    npm
    docker
    docker-compose
  )

  PROFILE_SERVICES=(
    NetworkManager
    sshd
    docker
  )

  PROFILE_USER_GROUPS=(wheel docker)
}
