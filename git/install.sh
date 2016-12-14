#!/bin/bash

# Dependancies
DEPENDENCIES="gitconfig"

# Load environment
. env.sh || exit 1

# Installing git
package-install rsync
[ $? -eq 0 ] || retval=1
package-install git git-doc
[ $? -eq 0 ] || retval=1

# Configuring git
echo -en "$UNKNOWN Configuring git..."
cp gitconfig /etc/gitconfig || log "error: failed to copy git system wide configuration file"
chown root:root /etc/gitconfig
chmod 644 /etc/gitconfig
log "git configuration completed"
echo -en "\r$OK Package configuration completed: git\n"

# Return value
exit $retval

