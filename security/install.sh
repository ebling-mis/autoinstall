#!/bin/bash

# Dependancies
DEPENDENCIES="sysctl.conf"

# Load environment
. env.sh || exit 1

# Securing permissions on system files
start_doing "Securing permissions on system files"
chown -f root:root /root
chmod -f 0700 /root
chmod -f 0640 /etc/login.defs
chmod -f 0600 /etc/ssh/ssh*config
chmod -f 1777 /tmp
# Set the immutable bit on some critical files (prevent edition and symlinking), but will cause some apt installations to fail (cannot create user or group for chroot)
#chattr +i /etc/passwd
#chattr +i /etc/shadow
#chattr +i /etc/group
#chattr +i /etc/gshadow
log "new permissions set on system files and directories"
finished_doing "$OK" "New permissions set on system files and directories"

# Securing cron tables
start_doing "Securing cron tables"
chmod -f 0700 /etc/cron.monthly/*
chmod -f 0700 /etc/cron.weekly/*
chmod -f 0700 /etc/cron.daily/*
chmod -f 0700 /etc/cron.hourly/*
chmod -f 0700 /etc/cron.d/*
chmod -f 0400 /etc/cron.allow
chmod -f 0400 /etc/cron.deny
chmod -f 0400 /etc/crontab
chmod -f 0400 /etc/at.allow
chmod -f 0400 /etc/at.deny
chmod -f 0700 /etc/cron.daily
chmod -f 0700 /etc/cron.weekly
chmod -f 0700 /etc/cron.monthly
chmod -f 0700 /etc/cron.hourly
chmod -f 0700 /var/spool/cron
chmod -f 0600 /var/spool/cron/*
chmod -f 0700 /var/spool/at
chmod -f 0600 /var/spool/at/*
chmod -f 0400 /etc/anacrontab
log "new permissions set on cron tables"
finished_doing "$OK" "New permissions set on cron tables"

# Updating kernel's security parameters
start_doing "Updating kernel's security parameters"
cp sysctl.conf /etc/sysctl.conf
if sysctl -p &> /dev/null; then # Restart services using /etc/sysctl.conf
    log "new kernel's parameters file installed in /etc/sysctl.conf"
    finished_doing "$OK" "New kernel's security parameters applied"
else
    log "error: new kernel's security parameters: sysctl restart failed"
    finished_doing "$FAIL" "Error applying new kernel's parameters: sysctl daemon restart failed!"
    retval=1
fi

# Disabling reboot with Ctrl+Alt+Del
start_doing "Disabling reboot with Ctrl+Alt+Del"
if ln -sf /bin/true /etc/systemd/system/ctrl-alt-del.target &> /dev/null; then
    log "disabling Ctrl+Alt+Del sequence : symlink creation successful"
    if systemctl daemon-reload; then # Restart systemd services
        log "systemctl daemon reload successful"
        finished_doing "$OK" "Disable reboot by pressing Ctrl+Alt+Del"
    else
        log "error: systemctl daemon reload failed"
        finished_doing "$WARN" "Disabling Ctrl+Alt+Del sequence: systemctl daemon reload failed!"
        retval=1
    fi
else
    log "error: disabling Ctrl+Alt+Del sequence : unable to create symlink"
    finished_doing "$FAIL" "Disabling Ctrl+Alt+Del sequence: unable to create symlink!"
    retval=1
fi

# Preventing root login from all tty by emptying /etc/securetty
# /etc/securetty contains a list of all tty where root can log in
start_doing "Configuring root login"
if [ $(wc "/etc/securetty" -c | cut -f 1 -d ' ') -ne 0 ]; then
    mv /etc/securetty /etc/securetty.old &> /dev/null
    touch /etc/securetty &> /dev/null
    log "new empty file /etc/securetty to prevent root login in any tty"
else
    log "/etc/securetty is already empty, skipping"
fi
finished_doing "$OK" "Disable direct root login from any tty"

# Adding existing users to adm group
start_doing "Creating adm group"
addgroup adm &> /dev/null
continue_doing "Populating adm group"
rm -Rf /home/lost+found/ &> /dev/null
for user in `ls /home`
do
    if ! adduser $user adm &> /dev/null; then
        log "error: failed to add user \"$user\" to group adm"
    fi
done
adm_users=$(cat /etc/group | grep ^adm: | cut -d ':' -f 4)
if [ -z "$adm_users" ]; then
    adm_users="<none>"
fi
log "group adm contains the following users: $adm_users"
finished_doing "$OK" "Group adm contains the following users: $adm_users"

# Updating default UMASK
start_doing "Updating default UMASK"
if sed -i 's?^UMASK.*?UMASK 027?' /etc/login.defs && sed -i 's?^DIR_MODE=[0-9]*?DIR_MODE=0750?g' /etc/adduser.conf; then
    log "updated default UMASK to 027 for new users"
    finished_doing "$OK" "Default UMASK updated to 027"
else
    log "error: failed to update default UMASK"
    finished_doing "$FAIL" "Failed to update default UMASK to 027!"
    retval=1
fi

# Securing existing files in /home/
start_doing "Applying permission restrictions in /home"
if chmod -R o-rwx,g-w /home/*; then
    log "successfully resetted permissions to system defaults in /home"
    finished_doing "$OK" "Permissions in /home resetted to system defaults"
else
    log "warning: an error occurred during permissions reset in /home"
    finished_doing "$WARN" "Failed to reset permissions to system defaults in /home!"
    retval=1
fi

# Disabling useless daemons
start_doing "Disabling useless daemons"
log "disabling bluetooth"
package-remove bluetooth &> /dev/null
insserv -r bluetooth &> /dev/null
delgroup bluetooth &> /dev/null
finished_doing "$OK" "Disable useless daemons: bluetooth"

# Return value
exit $retval

