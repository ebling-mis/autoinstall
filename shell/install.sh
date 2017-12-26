#!/bin/bash

# Dependancies
DEPENDENCIES="bash.bashrc .bashrc"

# Load environment
. env.sh || exit 1

# Configuring login message
echo -en "$UNKNOWN Configuring login message..."
echo "" > /etc/motd
echo "" > /etc/issue.net
chown -f root:root /etc/motd /etc/issue*
chmod -f 0444 /etc/motd /etc/issue*
log "new empty login message set in /etc/motd"
echo -en "\r$OK Configuration completed: login message\n"

# Configuring bash
echo -en "$UNKNOWN Configuring bash..."
cp bash.bashrc /etc/bash.bashrc &> /dev/null
cp .bashrc /etc/skel/.bashrc &> /dev/null
log "new bash configuration file installed"
echo -en "\r$OK Configuration completed: bash\n"

# Installing ruby & dependancies
libstd=$(apt-cache search libstdc++ | grep libstdc++-.*-dev | sort | tail -n 1 | awk '{print $1}')
package-install ruby ruby-dev ruby-bundler gcc gcc-doc g++ $libstd zlib1g-dev libtag1-dev

# Return value
exit $retval

