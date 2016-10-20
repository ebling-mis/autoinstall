#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Reconfiguring the system clock
if [ -f /etc/adjtime ]; then
    echo -en "$UNKNOWN Reconfiguring the system clock..."
    sed -i 's?UTC?LOCAL?g' /etc/adjtime
    log "system time ajusted to local"
    echo -en "\r$OK System time adjusted to LOCAL      \n"
else
    log "warning: no /etc/adjtime file, system default configuration kept"
    echo -en "\r$WARN system clock default configuration kept\n"
    retval=1
fi

# Installing ntp-client
package-install ntp
if [ $? -eq 0 ]; then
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

