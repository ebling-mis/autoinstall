#!/bin/sh

# Dependancies
DEPENDENCIES="mcedit-unified.desktop mcedit-unified256.png"

# Load environment
. ./env.sh || exit 1

if [ "$install_games" = "true" ]; then
    # Install Minecraft
    start_doing "Downloading minecraft-launcher"
    installer=/tmp/minecraft-launcher.deb
    if ! wget --max-redirect=0 -O $installer https://launcher.mojang.com/download/Minecraft.deb > /dev/null 2>&1; then
        log "error: cannot download minecraft-launcher from launcher.mojang.com"
        finished_doing "$FAIL" "Failed to download minecraft-launcher from launcher.mojang.com!"
    else
        log "downloaded latest minecraft-launcher from launcher.mojang.com"
        finished_doing "$OK" "Downloaded package minecraft-launcher"
        package_install_from_deb "minecraft-launcher" $installer || retval=1
        rm -f $installer
    fi


    # Install MCedit prerequisites
    package_install python-pygame python-opengl python-yaml python-numpy python-xlib python-pillow || retval=1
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

