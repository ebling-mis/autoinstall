#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Configuring apt sources
start_doing "Configuring package manager"
if [ -f "$LINUX_DISTR/$LINUX_DISTR_VERSION/sources.list" ]; then
    cp -f "$LINUX_DISTR/$LINUX_DISTR_VERSION/sources.list" /etc/apt/sources.list
    log "new apt sources.list file installed for $LINUX_DISTR/$LINUX_DISTR_VERSION"
else
    log "no suitable sources.list found for $LINUX_DISTR/$LINUX_DISTR_VERSION, ignoring"
fi
finished_doing "$OK" "Configuration completed: package manager"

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

# Install package for APT over HTTPS (required for some package repositories)
package_install apt-transport-https || retval=1

# Installing debconf to configure the Debian system
package_install debconf debconf-utils || retval=1

# Installing aptitude package manager
package_install aptitude || retval=1

# Installing snap package manager
package_install snapd || retval=1

# Return value
exit $retval

