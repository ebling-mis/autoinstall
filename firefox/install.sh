#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Update Firefox ESR installation
package-install firefox-esr firefox-esr-l10n-fr || retval=1

# Installing Java plugin
package-install icedtea-plugin || retval=1

# Return value
exit $retval

