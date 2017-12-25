#!/bin/bash

# Dependancies
DEPENDENCIES="firewall firewall.service"

# Load environment
. env.sh || exit 1

# Reconfiguring the firewall
echo -en "$UNKNOWN Updating firewall configuration..."
# Check if the right version of the firewall is installed
if grep -q "FIREWALL_VERSION=client" /etc/init.d/firewall; then
    # Determine the version installed
    INSTALLED_REV_NUM=$(grep ^FIREWALL_REV_NUM /etc/init.d/firewall | sed -e 's/FIREWALL_REV_NUM=\([0-9]*\).*/\1/g')
    CANDIDATE_REV_NUM=$(grep ^FIREWALL_REV_NUM firewall | sed -e 's/FIREWALL_REV_NUM=\([0-9]*\).*/\1/g')
    if [ $INSTALLED_REV_NUM -ne $CANDIDATE_REV_NUM ]; then
        log "a new version of the firewall is available, waiting for user intervention"
        echo -en "\r$WARN A new version of the firewall is available\n"
        echo -en "\r$REQ Press Enter to see the new version (vimdiff) "
        read
        # Open the two files, with the newest version in read-only mode and at the left
        vimdiff -c ":set nomodifiable" firewall /etc/init.d/firewall
        # Restart the firewall
        if ! systemctl restart firewall.service &> /dev/null; then
            log "error: failed to restart firewall, probably due to a syntax error"
            echo -en "\r$FAIL Failed to restart firewall, probably a syntax error\n"
            retval=1
        else
            log "new firewall installed and restarted successfully"
            echo -en "\r$OK Reconfiguration completed: firewall\n"
        fi
    else
        log "firewall configuration up-to-date, nothing to do"
        echo -en "\r$OK Nothing to do for: firewall       \n"
    fi
else
    log "error: the firewall installed is not a recognized client version, cannot proceed with update!"
    echo -en "\r$FAIL The firewall installed is not a recognized client version\n"
    retval=1
fi

# Return value
exit $retval

