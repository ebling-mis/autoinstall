#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Updating Iceweasel installation
package-install iceweasel iceweasel-l10n-fr xul-ext-adblock-plus
[ $? -eq 0 ] || retval=1

# Installing Java plugin
package-install icedtea-plugin
[ $? -eq 0 ] || retval=1

# Installing Flash plugin (we let the user disable it if he wants)
package-install flashplugin-nonfree
if [ $? -eq 0 ]; then
    # Update flash to the latest version available on Adobe's servers
    echo -en "$UNKNOWN Updating flashplugin-nonfree..."
    update-flashplugin-nonfree --install &> /dev/null
    echo -en "\r$OK Update complete: flashplugin-nonfree   \n"
else
    retval=1
fi

## TODO: install firefox instead of iceweasel?

# Return value
exit $retval

