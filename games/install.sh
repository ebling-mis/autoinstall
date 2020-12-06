#!/bin/sh

# Dependancies
DEPENDENCIES=""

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
fi

# Return value
exit $retval

