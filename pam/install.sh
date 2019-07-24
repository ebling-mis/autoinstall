#!/bin/bash

# Dependancies
DEPENDENCIES="limits.conf"

# Load environment
. env.sh || exit 1

# Restricting su command to group adm if it is not empty
echo -en "$UNKNOWN Restricting su command to members of group adm..."
if [ -z "$(cat /etc/group | grep ^adm: | cut -d ':' -f 4)" ]; then
    log "critical error: adm group is empty, cannot proceed with su restriction"
    echo -en "\r$FAIL adm group is empty, cannot proceed with su restrictions!\n"
    retval=1
else
    sed -i 's?^# *\(.*pam_wheel.so\)$?\1 group=adm?1' /etc/pam.d/su
    log "command su restricted to adm members"
    echo -en "\r$OK Command su restricted to members of group 'adm'    \n"
fi

# Installing libpam-cracklib to provide password constraints (length,
# complexity, ...) alongside with the french & american dictionnaries
if package-install libpam-cracklib wfrench wamerican; then
    update-cracklib &> /dev/null
    # During installation, cracklib automatically changes the right
    # entry in /etc/pam.d/common-password: we check this
    if [ $(cat /etc/pam.d/common-password | grep -E '^password.*pam_cracklib.so.*$' | wc -l) -eq 1 ]; then
        log "libpam-cracklib configuration successful"
        log "passwords can be checked with <echo \"pass\" | cracklib-check>"
        echo -en "$OK Package configuration completed: libpam-cracklib\n"
    else
        log "error: libpam-cracklib has not been activated in /etc/pam.d/common-password"
        echo -en "$FAIL libpam-cracklib installed, but not activated in /etc/pam.d/common-password!\n"
        retval=1
    fi
else
    retval=1
fi

# Force user passwords expiration
echo -en "$UNKNOWN Forcing user passwords expiration..."
if [ "$reset_user_passwords" = "true" ]; then
    rm -Rf /home/lost+found/ &> /dev/null
    for user in `ls /home`
    do
        passwd -e $user &> /dev/null
        log "User '$user' has been requested to change password"
    done
    echo -en "\r$OK All user passwords have expired        \n"
else
    log "warning: user password expiration has been disabled in configuration file"
    echo -en "\r$WARN User password expiration has been disabled in configuration file\n"
fi

# Installing libpam-tmpdir to secure permissions for temporary files
if package-install libpam-tmpdir; then
    # During installation, tmpdir automatically changes the right entry in
    # /etc/pam.d/common-session: we check this
    if [ $(cat /etc/pam.d/common-session | grep -E '^session.*pam_tmpdir.so.*$' | wc -l) -eq 1 ]; then
        log "libpam-tmpdir configuration successful"
        echo -en "$OK Package configuration completed: libpam-tmpdir                  \n"
    else
        log "error: libpam-tmpdir has not been activated in /etc/pam.d/common-session"
        echo -en "$FAIL libpam-tmpdir installed, but not activated in /etc/pam.d/common-session!\n"
        retval=1
    fi
else
    retval=1
fi

# Securing some system logs
echo -en "$UNKNOWN Securing some system logs..."
chmod 660 /var/log/lastlog &> /dev/null
chmod 660 /var/log/faillog &> /dev/null
if sed -i -e 's?.*Umask.*?$Umask 0027?' /etc/rsyslog.conf; then
    log "default umask changed to 0027 in /etc/rsyslog.conf"
    echo -en "\r$OK Secured some system logs from being read\n"
else
    log "error: default umask change failed in /etc/rsyslog.conf"
    echo -en "\r$FAIL Failed to change default umask for system logs!\n"
    retval=1
fi

# Setting resource limits to users
# This is mainly useful to avoid "Fork Bombs"
# Ex: execute as a normal user the bash command `:(){ :|:&};:`
# If no limit in the number of processes is set, the system freezes!
echo -en "$UNKNOWN Defining some resource limits to users..."
export MAX_USABLE_RAM=$(cat /proc/meminfo | grep MemTotal | awk '{printf "%d\n", $2*0.75}')
envsubst < limits.conf > /etc/security/limits.conf
log "new limits.conf file copied to /etc/security/limits.conf"
if sed -i 's?^# \(.*pam_limits.so\)$?\1?1' /etc/pam.d/login; then
    log "limits.conf file activated in /etc/pam.d/login"
    echo -en "\r$OK Resource limits successfully defined in limits.conf\n"
else
    log "error: failed to activate limits.conf in /etc/pam.d/login"
    echo -en "\r$FAIL Failed to activate resource limits in PAM!\n"
    retval=1
fi

# Return value
exit $retval

