#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing firmware-linux
package-install firmware-linux || retval=1

# Installing WiFi drivers if needed
# If lspci doesn't exist there is no PCI and no wireless card (RaspberryPi)
if lspci 2> /dev/null | grep -qi "wifi\|wireless"; then
    log "a WiFi network adapter has been detected"
    package-install firmware-iwlwifi || retval=1
else
    log "no WiFi network adapter detected, skipping iwlwifi installation"
fi

# Installing Realtek drivers if needed
# Same remark for lspci as above.
if lspci 2> /dev/null | grep -qi "realtek"; then
    log "one or several Realtek PCI components have been detected"
    package-install firmware-realtek || retval=1
else
    log "no Realtek PCI components detected, skipping firmware-realtek"
fi

# Installing NTFS driver
package-install ntfs-3g || retval=1

# Installing FAT drivers
package-install dosfstools mtools || retval=1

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

