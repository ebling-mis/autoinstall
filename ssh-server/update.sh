#!/bin/sh

# Dependancies
DEPENDENCIES="sshd_config"

# Load environment
. ./env.sh || exit 1

# Reconfiguring openssh-server
if [ -x /usr/sbin/sshd ]; then
    start_doing "Updating openssh-server configuration"
    if ! diff sshd_config /etc/ssh/sshd_config > /dev/null 2>&1; then
        cp sshd_config /etc/ssh/sshd_config
        # Check the config file and restarting daemon
        if /usr/sbin/sshd -t && systemctl restart ssh.service; then
            log "openssh-server configuration updated successfully"
            finished_doing "$OK" "Configuration updated: openssh-server"
        else
            log "error: failed to load openssh-server new configuration file"
            finished_doing "$FAIL" "Failed to load openssh-server configuration file!"
            retval=1
        fi
    else
        log "openssh-server configuration up-to-date, nothing to do"
        finished_doing "$OK" "Nothing to do for: openssh-server"
    fi
fi

# Return value
exit $retval

