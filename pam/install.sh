#!/bin/bash

# Dependancies
DEPENDENCIES="limits.conf"

# Load environment
. env.sh || exit 1

# Restricting su command to group adm if it is not empty
start_doing "Restricting su command to members of group adm"
if [ -z "$(cat /etc/group | grep ^adm: | cut -d ':' -f 4)" ]; then
    log "critical error: adm group is empty, cannot proceed with su restriction"
    finished_doing "$FAIL" "adm group is empty, cannot proceed with su restrictions!"
    retval=1
else
    sed -i 's?^# *\(.*pam_wheel.so\)$?\1 group=adm?1' /etc/pam.d/su
    log "command su restricted to adm members"
    finished_doing "$OK" "Command su restricted to members of group 'adm'"
fi

# Installing libpam-cracklib to provide password constraints (length,
# complexity, ...) alongside with the french & american dictionnaries
if package-install libpam-cracklib wfrench wamerican; then
    start_doing "Configuring libpam-cracklib"
    update-cracklib &> /dev/null
    # During installation, cracklib automatically changes the right
    # entry in /etc/pam.d/common-password: we check this
    if [ $(cat /etc/pam.d/common-password | grep -E '^password.*pam_cracklib.so.*$' | wc -l) -eq 1 ]; then
        log "libpam-cracklib configuration successful"
        log "passwords can be checked with <echo \"pass\" | cracklib-check>"
        finished_doing "$OK" "Package configuration completed: libpam-cracklib"
    else
        log "error: libpam-cracklib has not been activated in /etc/pam.d/common-password"
        finished_doing "$FAIL" "libpam-cracklib installed, but not activated in /etc/pam.d/common-password!"
        retval=1
    fi
else
    retval=1
fi

# Force user passwords expiration
start_doing "Forcing user passwords expiration"
if [ "$reset_user_passwords" = "true" ]; then
    rm -Rf /home/lost+found/ &> /dev/null
    for user in `ls /home`
    do
        passwd -e $user &> /dev/null
        log "User '$user' has been requested to change password"
    done
    finished_doing "$OK" "All user passwords have expired"
else
    log "warning: user password expiration has been disabled in configuration file"
    finished_doing "$WARN" "User password expiration has been disabled in configuration file"
fi

# Installing libpam-tmpdir to secure permissions for temporary files
if package-install libpam-tmpdir; then
    start_doing "Configuring libpam-tmpdir"
    # During installation, tmpdir automatically changes the right entry in
    # /etc/pam.d/common-session: we check this
    if [ $(cat /etc/pam.d/common-session | grep -E '^session.*pam_tmpdir.so.*$' | wc -l) -eq 1 ]; then
        log "libpam-tmpdir configuration successful"
        finished_doing "$OK" "Package configuration completed: libpam-tmpdir"
    else
        log "error: libpam-tmpdir has not been activated in /etc/pam.d/common-session"
        finished_doing "$FAIL" "libpam-tmpdir installed, but not activated in /etc/pam.d/common-session!"
        retval=1
    fi
else
    retval=1
fi

# Securing some system logs
start_doing "Securing some system logs"
chmod 660 /var/log/lastlog &> /dev/null
chmod 660 /var/log/faillog &> /dev/null
if sed -i -e 's?.*Umask.*?$Umask 0027?' /etc/rsyslog.conf; then
    log "default umask changed to 0027 in /etc/rsyslog.conf"
    finished_doing "$OK" "Secured some system logs from being read"
else
    log "error: default umask change failed in /etc/rsyslog.conf"
    finished_doing "$FAIL" "Failed to change default umask for system logs!"
    retval=1
fi

# Setting resource limits to users
# This is mainly useful to avoid "Fork Bombs"
# Ex: execute as a normal user the bash command `:(){ :|:&};:`
# If no limit in the number of processes is set, the system freezes!
start_doing "Defining some resource limits to users"
export MAX_USABLE_RAM=$(cat /proc/meminfo | grep MemTotal | awk '{printf "%d\n", $2*0.75}')
envsubst < limits.conf > /etc/security/limits.conf
log "new limits.conf file copied to /etc/security/limits.conf"
if sed -i 's?^# \(.*pam_limits.so\)$?\1?1' /etc/pam.d/login; then
    log "limits.conf file activated in /etc/pam.d/login"
    finished_doing "$OK" "Resource limits successfully defined in limits.conf"
else
    log "error: failed to activate limits.conf in /etc/pam.d/login"
    finished_doing "$FAIL" "Failed to activate resource limits in PAM!"
    retval=1
fi

# Return value
exit $retval

