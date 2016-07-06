#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing binutils (to provide the strings command)
package-install binutils || retval=1

# Exit immediately if GRUB is not the default bootloader
# For this test, we use the dangerous dd command, be carefull while editing!
if ! dd bs=512 count=1 if=/dev/sda 2> /dev/null | strings | grep -q GRUB; then
    log "warning: grub is not the default bootloader, skipping grub installation"
    echo -en "$WARN Grub is not the default bootloader, skipping\n"
    exit 1
fi

# Display more detailed informations for each menu entry and hide an
# undesired "GNU/Linux" at the end of each menu entry
echo -en "$UNKNOWN Editing grub2 menu entries..."
sed -i -e 's?^GRUB_DISTRIBUTOR=\(.*\)?GRUB_DISTRIBUTOR=`lsb_release -d -s 2> /dev/null || echo Debian`?g' /etc/default/grub
retval_grub_1=$?
sed -i -e 's? GNU/Linux??g' /etc/grub.d/10_linux
retval_grub_2=$?
if [ $retval_grub_1 -eq 0 ] && [ $retval_grub_2 -eq 0 ]; then
    log "grub menu entries successfully edited"
    echo -en "\r$OK grub2 menu entries successfully edited\n"
else
    log "warning: failed to edit grub2 menu entries"
    echo -en "\r$WARN Failed to edit grub2 menu entries\n"
fi

# Editing menu entries for Debian GNU/Linux to add --unrestricted
echo -en "$UNKNOWN Removing restrictions on Debian GNU/Linux..."
# MENUENTRY is like :
#       echo "menuentry '$(echo "title" | grub_quote)' ${CLASS} ... \$menuentry_id_option"
sed -i -e 's?\(.* ${CLASS}\) \(\\$menuentry_id_option .*\)?\1 --unrestricted \2?g' /etc/grub.d/10_linux
if [ $? -eq 0 ]; then
    log "successfully removed restrictions on Debian GNU/Linux entries"
    echo -en "\r$OK grub2 restrictions on Debian GNU/Linux successfully removed\n"
else
    log "error: failed to remove restrictions on Debian GNU/Linux"
    echo -en "\r$FAIL Failed to remove restrictions on Debian GNU/Linux!\n"
    retval=1
fi

# Editing menu entries to allow all other OS to be booted unrestrictedly
echo -en "$UNKNOWN Removing restrictions on other operating systems..."
sed -i -e 's?\(.* --class os\) \(\\$menuentry_id_option .*\)?\1 --unrestricted \2?g' /etc/grub.d/30_os-prober
if [ $? -eq 0 ]; then
    log "successfully removed restrictions on other OS entries"
    echo -en "\r$OK grub2 restrictions on other operating systems successfully removed\n"
else
    log "error: failed to remove restrictions on other OS"
    echo -en "\r$FAIL Failed to remove restrictions on other operating systems!\n"
    retval=1
fi

# Creating grub2 password
if [ $(grep -ic pbkdf2 /etc/grub.d/00_header) -eq 0 ]; then
    # Asking for a login & a password if not defined
    required-var GRUB2_LOGIN "grub2 login"
    required-var GRUB2_PASSWD "grub2 password" --passwd
    # Creating password
    echo -en "$UNKNOWN Creating grub2 password..."
    echo -e "$GRUB2_PASSWD\n$GRUB2_PASSWD" > .grub2.tmp
    GRUB2_PASSWD_HASH=$(grub-mkpasswd-pbkdf2 < .grub2.tmp | grep pbkdf2 | sed -e 's/.* \(grub\.pbkdf2\.sha.*\)/\1/g')
    if [ -n $GRUB2_PASSWD_HASH ]; then
        echo "cat << EOF
set superusers=\"$GRUB2_LOGIN\"
password_pbkdf2 $GRUB2_LOGIN $GRUB2_PASSWD_HASH
EOF" >> /etc/grub.d/00_header
        log "new grub2 password added in /etc/grub.d/00_header"
        echo -en "\r$OK New grub2 password set         \n"
    else
        log "error: failed to hash password, womething went wrong with grub-mkpasswd-pbkdf2"
        echo -en "\r$FAIL Failed to hash password, grub is not secured!\n"
        retval=1
    fi
    rm -f .grub2.tmp
else
    log "grub2 password already set, skipping"
    echo -en "$OK Password already set for grub2, skipping\n"
fi

# Restarting grub2
# With some kernel versions this will display errors in dmesg ("unable to read
# superbloc", "bogus number of reserved sectors"...) that can be ignored since
# they are caused by the os-prober trying to mount partition containers
# (extended partitions). The bug is reported (#773260), but not fixed yet.
echo -en "$UNKNOWN Applying new grub2 configuration..."
dmesg --console-off # Disable dmesg
if update-grub &> /dev/null; then
    log "udpate-grub successfull"
    echo -en "\r$OK New grub2 configuration successfully applied\n"
    dmesg --console-on # Re-enable dmesg
else
    log "critical error: update-grub failed, something wrong with grub2 configuration files!"
    log "critical error: DO NOT REBOOT until the problem is solved!"
    echo -en "\r$FAIL Error in grub2 configuration, see log and DO NOT REBOOT!\n"
    dmesg --console-on # Re-enable dmesg
    exit 1
fi

# Return value
exit $retval

