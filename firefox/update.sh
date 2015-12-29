#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Updating Flash plugin if installed
if [ -x /usr/sbin/update-flashplugin-nonfree ]; then
    echo -en "$UNKNOWN Updating Flash plugin..."
    if update-flashplugin-nonfree --install &> /dev/null; then
        log "updated flash plugin"
        echo -en "\r$OK Flash plugin updated to the latest version\n"
    else
        log "error: failed to update flash plugin"
        echo -en "\r$FAIL Failed to update flash plugin!\n"
        retval=1
    fi
else
    log "flash plugin is not installed, skipping"
fi

# Do some special stuff if Firefox is installed in replacement of Iceweasel
if [ -x /opt/firefox/firefox ]; then
    # Restore the symlink (aptitude update reset /usr/bin/firefox to start iceweasel)
    echo -en "$UNKNOWN Restoring Firefox as default browser..."
    ln -sf /opt/firefox/firefox /usr/bin/firefox &> /dev/null
    # Hide Iceweasel icon in GNOME Shell
    if ! grep -q "NoDisplay=true" /usr/share/applications/iceweasel.desktop; then
        echo "NoDisplay=true" >> /usr/share/applications/iceweasel.desktop
    fi
    echo -en "\r$OK Firefox is the default browser                \n"
fi

# Return value
exit $retval

