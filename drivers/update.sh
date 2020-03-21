#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Remove /media/usbX from /etc/fstab
if grep -qi "/media/usb" /etc/fstab; then
    log "disabling /media/usbX in /etc/fstab"
    sed -i -e 's$\(.*/media/usb.*\)$#\1$g' -e 's$##$#$g' /etc/fstab
    finished_doing "$OK" "Disabled /media/usbX in /etc/fstab"
else
    log "/media/usbX disabled in /etc/fstab, nothing to do"
fi

# Return value
exit $retval

