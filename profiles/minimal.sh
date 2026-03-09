#!/usr/bin/env bash

profile_init() {
  PROFILE_PACKAGES=(
    vim
    git
    networkmanager
    openssh
  )

  PROFILE_SERVICES=(
    NetworkManager
    sshd
  )

  PROFILE_USER_GROUPS=(wheel)
}
