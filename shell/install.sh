#!/bin/bash

# Dependancies
DEPENDENCIES="bash.bashrc"

# Load environment
. env.sh || exit 1

# Configuring login message
echo -en "$UNKNOWN Configuring login message..."
if [ $(wc "/etc/motd" -c | cut -f 1 -d ' ') -ne 0 ]; then
    mv /etc/motd /etc/motd.old &> /dev/null
    touch /etc/motd &> /dev/null
    log "new empty login message set in /etc/motd"
else
    log "login message in /etc/motd is already empty, skipping"
fi
echo -en "\r$OK Configuration complete: login message\n"

# Configuring bash
echo -en "$UNKNOWN Configuring bash..."
cp bash.bashrc /etc/bash.bashrc &> /dev/null
log "new bash configuration file installed"
echo -en "\r$OK Configuration complete: bash\n"

# Return value
exit $retval

