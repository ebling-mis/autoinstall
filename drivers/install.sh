#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing firmware-linux
package-install firmware-linux
[ $? -eq 0 ] || retval=1

# Installing NTFS driver
package-install ntfs-3g
[ $? -eq 0 ] || retval=1

# Installing FAT drivers
package-install dosfstools mtools
[ $? -eq 0 ] || retval=1

# Installing WiFi drivers if needed
# If lspci doesn't exist there is no PCI and no wireless card (RaspberryPi)
if lspci 2> /dev/null | grep -q -i "wifi\|wireless"; then
    log "a WiFi network adapter has been detected"
    package-install firmware-iwlwifi
    [ $? -eq 0 ] || retval=1
else
    log "no WiFi network adapter detected, skipping iwlwifi installation"
fi

# Return value
exit $retval

