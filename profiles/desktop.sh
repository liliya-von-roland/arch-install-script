#!/usr/bin/env bash

profile_init() {
  PROFILE_PACKAGES=(
    vim
    git
    networkmanager
    openssh
    xorg
    gnome
    gdm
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
    gdm
  )

  PROFILE_USER_GROUPS=(wheel)
}
