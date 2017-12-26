#!/bin/bash

# Dependancies
DEPENDENCIES="minecraft.desktop Minecraft.jar minecraft256.png"

# Load environment
. env.sh || exit 1

if [ "$install_games" = "true" ]; then
# Install Minecraft
    echo -en "$UNKNOWN Installing package Minecraft..."
    mkdir -p /opt/minecraft
    chown root:root /opt/minecraft
    chmod a+rx /opt/minecraft

    cp Minecraft.jar /opt/minecraft/
    cp minecraft256.png /opt/minecraft/
    chown root:root /opt/minecraft/*
    chmod a+r /opt/minecraft/*

    cp minecraft.desktop /usr/share/applications/
    chown root:root /usr/share/applications/minecraft.desktop
    chmod a+r /usr/share/applications/minecraft.desktop
    echo -en "\r$OK Package installation completed: Minecraft\n"
fi

# Return value
exit $retval

