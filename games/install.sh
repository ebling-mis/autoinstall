#!/bin/sh

# Dependancies
DEPENDENCIES="minecraft.desktop launcher.jar minecraft256.png mcedit-unified.desktop mcedit-unified256.png"

# Load environment
. ./env.sh || exit 1

if [ "$install_games" = "true" ]; then
    # Install Minecraft
    start_doing "Installing package minecraft"
    mkdir -p /opt/minecraft
    chown root:root /opt/minecraft
    chmod a+rx /opt/minecraft

    cp launcher.jar /opt/minecraft/
    cp minecraft256.png /opt/minecraft/
    chown root:root /opt/minecraft/*
    chmod a+r /opt/minecraft/*

    cp minecraft.desktop /usr/share/applications/
    chown root:root /usr/share/applications/minecraft.desktop
    chmod a+r /usr/share/applications/minecraft.desktop
    finished_doing "$OK" "Package installation completed: minecraft"


    # Install Minecraft Mapcrafter
    if [ $(grep -ic mapcrafter /etc/apt/sources.list) -eq 0 ]; then
        start_doing "Adding Mapcrafter repository to sources.list"
        log "updating APT sources.list with Mapcrafter repository"
        cat <<EOT >> /etc/apt/sources.list
# Minecraft Mapcrafter
deb http://packages.mapcrafter.org/debian $(lsb_release -sc) main

EOT
        if ! wget --max-redirect=0 -O - https://packages.mapcrafter.org/debian/keyring.gpg 2> /dev/null | apt-key add - > /dev/null 2>&1; then
            log "error: cannot add Mapcrafter key to APT"
            finished_doing "$FAIL" "Failed to add Mapcrafter repository to sources.list!"
        else
            package_update
            finished_doing "$OK" "Mapcrafter repository now part of APT sources.list"
        fi
    fi
    package_install mapcrafter


    # Install MCedit prerequisites
    package_install python-pygame python-opengl python-yaml python-numpy python-xlib || retval=1
    easy_install ftputil > /dev/null 2>&1
    log "installed ftputil"

    start_doing "Installing package mcedit-unified"
    mkdir -p /opt/mcedit-unified
    git clone https://github.com/Khroki/MCEdit-Unified /opt/mcedit-unified > /dev/null 2>&1
    cp mcedit-unified256.png /opt/mcedit-unified/
    chown -R root:root /opt/mcedit-unified/
    chmod -R 777 /opt/mcedit-unified/

    cp mcedit-unified.desktop /usr/share/applications/
    chown root:root /usr/share/applications/mcedit-unified.desktop
    chmod a+r /usr/share/applications/mcedit-unified.desktop
    finished_doing "$OK" "Package installation completed: mcedit-unified"
fi

# Return value
exit $retval

