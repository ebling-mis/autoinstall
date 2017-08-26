#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Configuring apt sources
echo -en "$UNKNOWN Configuring package manager..."
if [ -f "$LINUX_DISTR/$LINUX_DISTR_VERSION/sources.list" ]; then
    cp "$LINUX_DISTR/$LINUX_DISTR_VERSION/sources.list" /etc/apt/sources.list &> /dev/null
    log "new apt sources.list file installed for $LINUX_DISTR/$LINUX_DISTR_VERSION"
else
    log "no suitable sources.list found for $LINUX_DISTR/$LINUX_DISTR_VERSION, ignoring"
fi
echo -en "\r$OK Configuration completed: package manager\n"

# Cleaning system
echo -en "$UNKNOWN Cleaning system..."
package-cache-clean
if package-remove $(dpkg --get-selections | grep deinstall | awk '{print $1}') &> /dev/null; then
    log "useless apt packages cleaned"
    echo -en "\r$OK Apt cache and useless packages cleaned\n"
else
    log "error: apt-get purge ~c failed"
    echo -en "\r$WARN Failed to clean apt cache and useless packages!\n"
    retval=1
fi

# Updating system
package-upgrade || retval=1

# Install package for APT over HTTPS (required for some package repositories)
package-install apt-transport-https || retval=1

# Installing debconf to configure the Debian system
package-install debconf debconf-utils || retval=1

# Installing aptitude package manager
package-install aptitude || retval=1

# Return value
exit $retval

