#!/bin/bash

# Dependancies
DEPENDENCIES="knockd.conf sshd_config"

# Load environment
. env.sh || exit 1

required-var IFACE_WEB "WEB network interface name"

# Installing openssh-server
package-install openssh-server
if [ $? -eq 0 ]; then
    cp sshd_config /etc/ssh/sshd_config
    # Check the config file and restarting daemon
    if /usr/sbin/sshd -t && systemctl restart ssh.service; then
        log "openssh-server configuration completed successfully"
        echo -en "$OK Package configuration completed: openssh-server\n"
    else
        log "error: failed to load openssh-server new configuration file"
        echo -en "$FAIL Failed to load openssh-server configuration file!\n"
        retval=1
    fi
else
    retval=1
fi

# Open ports in firewall
# This is target-independant, since the ssh lines are present both
# in firewall-server and firewall-client (no need to install a rooter
# to have an SSH-server)
echo -en "$UNKNOWN Reconfiguring firewall..."
if [ -f /etc/init.d/firewall ]; then
    # Uncomment the lines related to ssh in /etc/init.d/firewall
    sed -i -e 's/\(.*\)#\(.* --dport ssh .*\)/\1\2/g' /etc/init.d/firewall
    if systemctl restart firewall.service &> /dev/null; then
        log "firewall configuration successfully updated"
        echo -en "\r$OK Successfully reconfigured firewall\n"
    else
        log "error: failed to reload firewall"
        echo -en "\r$FAIL Failed to reload firewall!\n"
        retval=1
    fi
else
    log "error: firewall is not configured, you must run this script *after* firewall-server or firewall-client!"
    echo -en "\r$FAIL Error: firewall is not configured!\n"
    retval=1
fi

# Installing knockd
package-install knockd || exit 1
# Ask for the knock sequence
required-var KNOCKD_SEQUENCE " knockd port sequence (ex.: 7000:tcp,8000:udp,9000:tcp)"
# Configuring knockd
echo -en "$UNKNOWN Configuring knockd..."
cp knockd.conf /etc/knockd.conf
sed -i 's?_IFACE_WEB_?'"$IFACE_WEB"'?g' /etc/knockd.conf
sed -i 's?^\( *sequence *=\).*?\1 '"$KNOCKD_SEQUENCE"'?g' /etc/knockd.conf
log "new knockd configuration file installed"
# Setup daemon
sed -i 's?^START_KNOCKD=.*$?START_KNOCKD=1?g' /etc/default/knockd
sed -i 's?^#KNOCKD_OPTS=".*"?KNOCKD_OPTS="-i '"$IFACE_WEB"'"?g' /etc/default/knockd
if systemctl restart knockd.service &> /dev/null; then
    log "knockd configuration completed successfully"
    log "use 'knock <server> `echo $KNOCKD_SEQUENCE | sed 's?,? ?g'`' to connect"
    echo -en "\r$OK Package configuration completed: knockd\n"
else
    log "error: failed to reload knockd daemon"
    echo -en "\r$FAIL Failed to reload knockd daemon\n"
    retval=1
fi

# Return value
exit $retval

