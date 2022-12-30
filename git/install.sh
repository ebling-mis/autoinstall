#!/bin/sh

# Dependancies
DEPENDENCIES="gitconfig"

# Load environment
. ./env.sh || exit 1

# Installing git
package_install rsync || retval=1
package_install git git-doc || retval=1
package_install git-filter-repo || retval=1

# Configuring git
start_doing "Configuring git"
cp gitconfig /etc/gitconfig || log "error: failed to copy git system wide configuration file"
chown root:root /etc/gitconfig
chmod 644 /etc/gitconfig
log "git configuration completed"
finished_doing "$OK" "Package configuration completed: git"

# Return value
exit $retval

