#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing LibreOffice
package-install libreoffice libreoffice-gnome libreoffice-l10n-fr libreoffice-help-fr
[ $? -eq 0 ] || retval=1

# Return value
exit $retval

