#!/bin/bash

# Dependancies
DEPENDENCIES="sources.list"

# Load environment
. env.sh || exit 1

# Configuring aptitude sources
echo -en "$UNKNOWN Updating apt configuration..."
if ! diff sources.list /etc/apt/sources.list &> /dev/null; then
    cp sources.list /etc/apt/sources.list &> /dev/null
    log "apt configuration updated"
    echo -en "\r$OK Configuration updated: apt   \n"
else
    log "apt confiuration up-to-date, nothing to do"
    echo -en "\r$OK Nothing to do for: apt       \n"
fi

# Cleaning system
echo -en "$UNKNOWN Cleaning system..."
package-cache-clean
aptitude -y -q purge $(dpkg --get-selections | grep deinstall | awk '{print $1}') &> /dev/null
if [ $? -eq 0 ]; then
    log "useless apt packages cleaned"
    echo -en "\r$OK Aptitude cache and useless packages cleaned\n"
else
    log "error: aptitude purge ~c failed"
    echo -en "\r$WARN Failed to clean aptitude cache and useless packages!\n"
    retval=1
fi

# Updating system
echo -en "$UNKNOWN Updating system..."
aptitude -y update &> /dev/null
# Saving and formatting the upgrades list into the log file
TMP_FILE=$(mktemp)
aptitude -s -y -V -Z safe-upgrade | grep '^ ' | sed -e 's?  ?\n?g' > $TMP_FILE
sed -i '/^[ \t]*$/d' $TMP_FILE
nb_update=$(wc -l $TMP_FILE | cut -d ' ' -f 1)
log "system updates available ($nb_update):"
logtmpfile $TMP_FILE
rm $TMP_FILE
echo -en "\r$UNKNOWN Downloading and installing $nb_update system updates..."
# Do the upgrade
aptitude -y safe-upgrade &> /dev/null
if [ $? -eq 0 ]; then
    log "system update successful"
    echo -en "\r$OK System update complete                                    \n"
else
    log "error: aptitude safe-upgrade failed for at least one update"
    echo -en "\r$FAIL System update failed!                                   \n"
    retval=1
fi

# Return value
exit $retval

