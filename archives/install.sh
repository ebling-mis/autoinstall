#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing zip
package-install zip || retval=1

# Installing 7zip
package-install p7zip-full || retval=1

# Installing rar and unrar
package-install rar unrar || retval=1

# Return value
exit $retval

