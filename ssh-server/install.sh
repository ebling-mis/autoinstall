#!/bin/sh

# Dependancies
DEPENDENCIES="knockd.conf sshd_config"

# Load environment
. ./env.sh || exit 1

required_var IFACE_WEB "WEB network interface name"

# Installing openssh-server
if package_install openssh-server; then
    start_doing "Configuring openssh-server"
    cp sshd_config /etc/ssh/sshd_config
    # Check the config file and restarting daemon
    if /usr/sbin/sshd -t && systemctl restart ssh.service; then
        log "openssh-server configuration completed successfully"
        finished_doing "$OK" "Package configuration completed: openssh-server"
    else
        log "error: failed to load openssh-server new configuration file"
        finished_doing "$FAIL" "Failed to load openssh-server configuration file!"
        retval=1
    fi
else
    retval=1
fi

# Port 22 is already open in firewall (see nftables configuration)

# Installing knockd
package_install knockd || exit 1
# Ask for the knock sequence
required_var KNOCKD_SEQUENCE " knockd port sequence (ex.: 7000:tcp,8000:udp,9000:tcp)"
# Configuring knockd
start_doing "Configuring knockd"
cp knockd.conf /etc/knockd.conf
sed -i 's?_IFACE_WEB_?'"$IFACE_WEB"'?g' /etc/knockd.conf
sed -i 's?^\( *sequence *=\).*?\1 '"$KNOCKD_SEQUENCE"'?g' /etc/knockd.conf
log "new knockd configuration file installed"
# Setup daemon
sed -i 's?^START_KNOCKD=.*$?START_KNOCKD=1?g' /etc/default/knockd
sed -i 's?^#KNOCKD_OPTS=".*"?KNOCKD_OPTS="-i '"$IFACE_WEB"'"?g' /etc/default/knockd
if systemctl restart knockd.service > /dev/null 2>&1; then
    log "knockd configuration completed successfully"
    log "use 'knock <server> `echo $KNOCKD_SEQUENCE | sed 's?,? ?g'`' to connect"
    finished_doing "$OK" "Package configuration completed: knockd"
else
    log "error: failed to reload knockd daemon"
    finished_doing "$FAIL" "Failed to reload knockd daemon"
    retval=1
fi

# Return value
exit $retval

