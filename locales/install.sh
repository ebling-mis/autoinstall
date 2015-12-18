#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Checking locales parameters (language, encoding)
echo -en "$UNKNOWN Reconfiguring locales..."
echo "locales locales/locales_to_be_generated multiselect fr_FR.UTF-8 UTF-8" | debconf-set-selections &> /dev/null
echo "locales locales/default_environment_locale select fr_FR.UTF-8" | debconf-set-selections &> /dev/null
if dpkg-reconfigure locales -f noninteractive &> /dev/null; then
    log "successfully reconfigured locales to fr_FR.UTF-8"
    echo -en "\r$OK Successfully reconfigured locales to fr_FR.UTF-8\n"
else
    log "error: failed to reconfigure locales, you will need to run 'dpkg-reconfigure locales' manually"
    echo "\r$FAIL Failed to reconfigure locales, see log file for details!\n"
    retval=1
fi

# Installing the french version of manpages
package-install manpages-fr manpages-fr-extra manpages-fr-dev
[ $? -eq 0 ] || retval=1

# Return value
exit $retval

