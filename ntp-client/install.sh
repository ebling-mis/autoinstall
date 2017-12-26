#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing ntp-client
if package-install ntp; then
    # NTP default configuration is only a client one
    echo -en "$UNKNOWN Synchronizing the system clock..."
    systemctl stop ntp.service
    if ntpd -g &> /dev/null; then
        log "ntp time synchronization successful"
        echo -en "\r$OK System clock synchronized via NTP\n"
    else
        log "error: failed to synchronize the system clock"
        echo -en "\r$WARN Failed to synchronize the system clock!\n"
        retval=1
    fi
    systemctl start ntp.service
else
    retval=1
fi

# Return value
exit $retval

