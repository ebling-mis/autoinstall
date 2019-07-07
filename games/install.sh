#!/bin/bash

# Dependancies
DEPENDENCIES="minecraft.desktop Minecraft.jar minecraft256.png mcedit-unified.desktop mcedit-unified256.png"

# Load environment
. env.sh || exit 1

if [ "$install_games" = "true" ]; then
    # Install Minecraft
    echo -en "$UNKNOWN Installing package minecraft..."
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
    echo -en "\r$OK Package installation completed: minecraft\n"


    # Install Minecraft Mapcrafter
    if [ $(grep -ic mapcrafter /etc/apt/sources.list) -eq 0 ]; then
        echo -en "$UNKNOWN Adding Mapcrafter repository to sources.list..."
        log "updating APT sources.list with Mapcrafter repository"
        echo -en "# Minecraft Mapcrafter\ndeb http://packages.mapcrafter.org/debian $(lsb_release -sc) main\n\n" >> /etc/apt/sources.list
        if ! wget --max-redirect=0 -O - https://packages.mapcrafter.org/debian/keyring.gpg 2> /dev/null | apt-key add - &> /dev/null; then
            log "error: cannot add Mapcrafter key to APT"
            echo -en "\r$FAIL Failed to add Mapcrafter repository to sources.list!\n"
        else
            package-update
            echo -en "\r$OK Mapcrafter repository now part of APT sources.list     \n"
        fi
    fi
    package-install mapcrafter


    # Install MCedit prerequisites
    package-install python-pygame python-opengl python-yaml python-numpy python-xlib || retval=1
    easy_install ftputil &> /dev/null
    log "installed ftputil"

    echo -en "$UNKNOWN Installing package mcedit-unified..."
    mkdir -p /opt/mcedit-unified
    git clone https://github.com/Khroki/MCEdit-Unified /opt/mcedit-unified &> /dev/null
    cp mcedit-unified256.png /opt/mcedit-unified/
    chown -R root:root /opt/mcedit-unified/
    chmod -R 777 /opt/mcedit-unified/

    cp mcedit-unified.desktop /usr/share/applications/
    chown root:root /usr/share/applications/mcedit-unified.desktop
    chmod a+r /usr/share/applications/mcedit-unified.desktop
    echo -en "\r$OK Package installation completed: mcedit-unified\n"
fi

# Return value
exit $retval

