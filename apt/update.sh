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
echo -en "$UNKNOWN Updating system..."
package-update
# Saving and formatting the upgrades list into the log file
TMP_FILE=$(mktemp)
apt-get -s -y -V upgrade | grep '^ ' | sed -e 's/^ *//g' > $TMP_FILE
nb_update=$(wc -l $TMP_FILE | cut -d ' ' -f 1)
log "system updates available ($nb_update):"
logtmpfile $TMP_FILE
rm $TMP_FILE
echo -en "\r$UNKNOWN Downloading and installing $nb_update system updates..."
# Do the upgrade
package-upgrade
if [ $? -eq 0 ]; then
    log "system update successful"
    echo -en "\r$OK System update complete                                    \n"
else
    log "error: apt-get upgrade failed for at least one update"
    echo -en "\r$FAIL System update failed!                                   \n"
    retval=1
fi

# Return value
exit $retval

