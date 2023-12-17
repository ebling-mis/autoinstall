#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Install Firefox ESR
package_install firefox-esr firefox-esr-l10n-fr || retval=1

# Install Bitwarden password manager
package_install_from_snap bitwarden || retval=1

# Return value
exit $retval

