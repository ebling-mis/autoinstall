#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Installing curl
package_install curl || retval=1

# Installing htop
package_install htop || retval=1

# Installing mlocate to index the system files and provide the updatedb command
package_install mlocate || retval=1

# Installing moreutils (to provide several usefull commands like isutf8)
package_install moreutils || retval=1

# Installing the 'tree' command
package_install tree || retval=1

# Installing lsb-release (used in games/install.sh)
package_install lsb-release || retval=1

# Installing dos2unix to convert line endings
package_install dos2unix || retval=1

# Installing pandoc
package_install pandoc || retval=1

# Return value
exit $retval

