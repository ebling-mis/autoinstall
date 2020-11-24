#!/bin/sh

# Dependancies
DEPENDENCIES="limits.conf"

# Load environment
. ./env.sh || exit 1

# Reconfigure resource limits to users
start_doing "Reconfiguring system resources limits"
export MAX_USABLE_RAM=$(cat /proc/meminfo | grep MemTotal | awk '{printf "%d\n", $2*0.75}')
envsubst < limits.conf > /etc/security/limits.conf
log "new limits.conf file copied to /etc/security/limits.conf"
finished_doing "$OK" "New resources limits successfully defined in limits.conf"

# Return value
exit $retval

