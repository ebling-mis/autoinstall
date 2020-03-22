#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Checking locales parameters (language, encoding)
start_doing "Reconfiguring locales"
echo "locales locales/locales_to_be_generated multiselect fr_FR.UTF-8 UTF-8" | debconf-set-selections > /dev/null 2>&1
echo "locales locales/default_environment_locale select fr_FR.UTF-8" | debconf-set-selections > /dev/null 2>&1
if dpkg-reconfigure locales -f noninteractive > /dev/null 2>&1; then
    log "successfully reconfigured locales to fr_FR.UTF-8"
    finished_doing "$OK" "Successfully reconfigured locales to fr_FR.UTF-8"
else
    log "error: failed to reconfigure locales, you will need to run 'dpkg-reconfigure locales' manually"
    finished_doing "$FAIL" "Failed to reconfigure locales, see log file for details!"
    retval=1
fi

# Installing the french version of manpages
package_install manpages-fr manpages-fr-dev || retval=1

# Return value
exit $retval

