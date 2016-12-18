#!/bin/bash

# Dependancies
DEPENDENCIES="sysctl.conf"

# Load environment
. env.sh || exit 1

# Securing permissions on system files
echo -en "$UNKNOWN Securing permissions on system files..."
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
echo -en "\r$OK New permissions set on system files and directories\n"

# Securing cron tables
echo -en "$UNKNOWN Securing cron tables..."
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
echo -en "\r$OK New permissions set on cron tables\n"

# Updating kernel's security parameters
echo -en "$UNKNOWN Updating kernel's security parameters..."
cp sysctl.conf /etc/sysctl.conf
if sysctl -p &> /dev/null; then # Restart services using /etc/sysctl.conf
    log "new kernel's parameters file installed in /etc/sysctl.conf"
    echo -en "\r$OK New kernel's security parameters applied     \n"
else
    log "error: new kernel's security parameters: sysctl restart failed"
    echo -en "\r$FAIL Error applying new kernel's parameters: sysctl daemon restart failed!\n"
    retval=1
fi

# Disabling reboot with Ctrl+Alt+Del
echo -en "$UNKNOWN Disabling reboot with Ctrl+Alt+Del..."
if ln -sf /bin/true /etc/systemd/system/ctrl-alt-del.target &> /dev/null; then
    log "disabling Ctrl+Alt+Del sequence : symlink creation successful"
    if systemctl daemon-reload; then # Restart systemd services
        log "systemctl daemon reload successful"
        echo -en "\r$OK Disable reboot by pressing Ctrl+Alt+Del\n"
    else
        log "error: systemctl daemon reload failed"
        echo -en "\r$WARN Disabling Ctrl+Alt+Del sequence: systemctl daemon reload failed!\n"
        retval=1
    fi
else
    log "error: disabling Ctrl+Alt+Del sequence : unable to create symlink"
    echo -en "\r$FAIL Disabling Ctrl+Alt+Del sequence: unable to create symlink!\n"
    retval=1
fi

# Preventing root login from all tty by emptying /etc/securetty
# /etc/securetty contains a list of all tty where root can log in
echo -en "$UNKNOWN Configuring root login..."
if [ $(wc "/etc/securetty" -c | cut -f 1 -d ' ') -ne 0 ]; then
    mv /etc/securetty /etc/securetty.old &> /dev/null
    touch /etc/securetty &> /dev/null
    log "new empty file /etc/securetty to prevent root login in any tty"
else
    log "/etc/securetty is already empty, skipping"
fi
echo -en "\r$OK Disable direct root login from any tty\n"

# Adding existing users to adm group
echo -en "$UNKNOWN Creating adm group..."
addgroup adm &> /dev/null
echo -en "\r$UNKNOWN Populating adm group..."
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
echo -en "\r$OK Group adm contains the following users: $adm_users\n"

# Updating default UMASK
echo -en "$UNKNOWN Updating default UMASK..."
if sed -i 's?^UMASK.*?UMASK 027?' /etc/login.defs && sed -i 's?^DIR_MODE=[0-9]*?DIR_MODE=0750?g' /etc/adduser.conf; then
    log "updated default UMASK to 027 for new users"
    echo -en "\r$OK Default UMASK updated to 027\n"
else
    log "error: failed to update default UMASK"
    echo -en "\r$FAIL Failed to update default UMASK to 027!\n"
    retval=1
fi

# Securing existing files in /home/
echo -en "$UNKNOWN Reseting permissions to system defaults in /home..."
# We are ignoring hidden files to avoid problems with .ssh files for instance
find /home/* -type d \( ! -regex '.*/\..*' \) -print0 | xargs -0 chmod 750 # Directories
retval_chmod_1=$?
find /home/* -type f \( ! -regex '.*/\..*' \) -print0 -exec chmod 640 {} \; &> /dev/null # Files
retval_chmod_2=$?
find /home/* -type f \( ! -regex '.*/\..*' \) -name '*.sh' -print0 -exec chmod 750 {} \;  &> /dev/null # Scripts
retval_chmod_3=$?
find /home/* -type f \( ! -regex '.*/\..*' \) -name '*.bin' -print0 -exec chmod 750 {} \; &> /dev/null # Binaries
retval_chmod_4=$?
if [ $retval_chmod_1 -eq 0 ] && [ $retval_chmod_2 -eq 0 ] && [ $retval_chmod_3 -eq 0 ] && [ $retval_chmod_4 -eq 0 ]; then
    log "successfully resetted permissions to system defaults in /home"
    echo -en "\r$OK Permissions in /home resetted to system defaults     \n"
else
    log "warning: an error occurred during permissions reset in /home"
    echo -en "\r$WARN Failed to reset permissions to system defaults in /home!\n"
    retval=1
fi

# Disabling useless daemons
echo -en "$UNKNOWN Disabling useless daemons..."
log "disabling bluetooth"
package-remove bluetooth &> /dev/null
insserv -r bluetooth &> /dev/null
delgroup bluetooth &> /dev/null
echo -en "\r$OK Disable useless daemons: bluetooth\n"

# Return value
exit $retval

