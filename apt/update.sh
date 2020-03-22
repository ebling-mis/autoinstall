#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Cleaning system
start_doing "Cleaning system"
package_cache_clean
if package_remove $(dpkg --get-selections | grep deinstall | awk '{print $1}') > /dev/null 2>&1; then
    log "useless apt packages cleaned"
    finished_doing "$OK" "Apt cache and useless packages cleaned"
else
    log "error: apt-get purge ~c failed"
    finished_doing "$WARN" "Failed to clean apt cache and useless packages!"
    retval=1
fi

# Updating system
package_upgrade || retval=1

# Return value
exit $retval

