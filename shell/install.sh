#!/bin/sh

# Dependancies
DEPENDENCIES="bash.bashrc .bashrc"

# Load environment
. ./env.sh || exit 1

# Configuring login message
start_doing "Configuring login message"
echo "" > /etc/motd
echo "" > /etc/issue.net
chown -f root:root /etc/motd /etc/issue*
chmod -f 0444 /etc/motd /etc/issue*
log "new empty login message set in /etc/motd"
finished_doing "$OK" "Configuration completed: login message"

# Configuring bash
start_doing "Configuring bash"
cp -f bash.bashrc /etc/bash.bashrc
cp -f .bashrc /etc/skel/.bashrc
for user in `ls /home`; do
    if [ -f "/home/$user/.bashrc" ]; then
        cp .bashrc /home/$user/.bashrc
    fi
done
cp .bashrc /root/.bashrc
log "new bash configuration file installed"
finished_doing "$OK" "Configuration completed: bash"

# Installing python & dependancies
package_install python3 pylint || retval=1

# Installing ruby & dependancies
libstd=$(apt-cache search -n ^libstdc\\+\\+-..-dev$ | sort -V | tail -n 1 | awk '{print $1}')
package_install ruby ruby-dev ruby-bundler gcc g++ $libstd zlib1g-dev || retval=1

# Return value
exit $retval

