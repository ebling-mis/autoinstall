#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Cleaning system
start_doing "Cleaning system"
package-cache-clean
if package-remove $(dpkg --get-selections | grep deinstall | awk '{print $1}') &> /dev/null; then
    log "useless apt packages cleaned"
    finished_doing "$OK" "Apt cache and useless packages cleaned"
else
    log "error: apt-get purge ~c failed"
    finished_doing "$WARN" "Failed to clean apt cache and useless packages!"
    retval=1
fi

# Updating system
package-upgrade || retval=1

# Return value
exit $retval

