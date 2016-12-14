#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Cleaning system
echo -en "$UNKNOWN Cleaning system..."
package-cache-clean
package-remove $(dpkg --get-selections | grep deinstall | awk '{print $1}') &> /dev/null
if [ $? -eq 0 ]; then
    log "useless apt packages cleaned"
    echo -en "\r$OK Apt cache and useless packages cleaned\n"
else
    log "error: apt-get purge ~c failed"
    echo -en "\r$WARN Failed to clean apt cache and useless packages!\n"
    retval=1
fi

# Updating system
package-upgrade || retval=1

# Return value
exit $retval

