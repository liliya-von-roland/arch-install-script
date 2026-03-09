#!/usr/bin/env bash

profile_init() {
  PROFILE_PACKAGES=(
    vim
    git
    networkmanager
    openssh
    hyprland
    xdg-desktop-portal-hyprland
    waybar
    rofi-wayland
    kitty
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
  )

  PROFILE_USER_GROUPS=(wheel)
}
