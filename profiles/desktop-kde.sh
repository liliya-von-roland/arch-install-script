#!/usr/bin/env bash

profile_init() {
  PROFILE_PACKAGES=(
    vim
    git
    networkmanager
    openssh
    xorg
    plasma-meta
    sddm
    konsole
    dolphin
    firefox
    ibus
    ibus-rime
    pipewire
    pipewire-alsa
    pipewire-pulse
    wireplumber
    pavucontrol
  )

  PROFILE_SERVICES=(
    NetworkManager
    sshd
    sddm
  )

  PROFILE_USER_GROUPS=(wheel)
}
