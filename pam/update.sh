#!/bin/bash

# Dependancies
DEPENDENCIES="limits.conf"

# Load environment
. env.sh || exit 1

# Reconfigure resource limits to users
echo -en "$UNKNOWN Reconfiguring system resources limits..."
export MAX_USABLE_RAM=$(cat /proc/meminfo | grep MemTotal | awk '{printf "%d\n", $2*0.75}')
envsubst < limits.conf > /etc/security/limits.conf
log "new limits.conf file copied to /etc/security/limits.conf"
echo -en "\r$OK New resources limits successfully defined in limits.conf\n"

# Return value
exit $retval

