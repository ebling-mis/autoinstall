#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Updating Flash plugin if installed
if [ -x /usr/sbin/update-flashplugin-nonfree ]; then
    echo -en "$UNKNOWN Updating Flash plugin..."
    update-flashplugin-nonfree --install &> /dev/null
    log "updated flash plugin"
    echo -en "\r$OK Flash plugin updated to the latest version\n"
else
    log "flash plugin is not installed, skipping"
fi

# Restore the symlink /usr/bin/firefox if firefox is installed instead of
# iceweasel (aptitude update reset this symlink to iceweasel when an
# iceweasel update is available)
if [ -x /opt/firefox/firefox ]; then
    echo -en "$UNKNOWN Restoring firefox symbolic link..."
    ln -sf /opt/firefox/firefox /usr/bin/firefox &> /dev/null
    echo -en "\r$OK Firefox is the default browser         \n"
fi

# Return value
exit $retval

