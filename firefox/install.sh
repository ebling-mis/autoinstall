#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Update Firefox ESR installation
package_install firefox-esr firefox-esr-l10n-fr || retval=1

# Install KeePassXC password manager (configuration will be done through gnomeconfig.sh)
package_install keepassxc || retval=1

# Return value
exit $retval

