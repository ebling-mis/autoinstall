#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Update Firefox ESR installation
package-install firefox-esr firefox-esr-l10n-fr || retval=1

# Installing Java plugin
package-install icedtea-plugin || retval=1

# Installing Flash plugin (we let the user disable it if he wants)
if package-install flashplugin-nonfree; then
    # Update flash to the latest version available on Adobe's servers
    echo -en "$UNKNOWN Updating flashplugin-nonfree..."
    if update-flashplugin-nonfree --install &> /dev/null; then
        log "updated flash plugin"
        echo -en "\r$OK Update completed: flashplugin-nonfree\n"
    else
        log "error: failed to update flash plugin"
        echo -en "\r$WARN Failed to update flash plugin!\n"
    fi
else
    retval=1
fi

# Return value
exit $retval

