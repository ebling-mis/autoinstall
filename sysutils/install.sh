#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing htop
package-install htop || retval=1

# Installing mlocate to index the system files and provide the updatedb command
package-install mlocate || retval=1

# Installing binutils (to provide the strings command for grub2/)
package-install binutils || retval=1

# Installing moreutils (to provide several usefull commands like isutf8)
package-install moreutils || retval=1

# Installing the 'tree' command
package-install tree || retval=1

# Return value
exit $retval

