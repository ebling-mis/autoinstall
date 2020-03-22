#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Screen MUST NOT be installed : by letting connections open, it can
# represent a security leak!

# Purging telnet, ftp and portmap (unsecured daemons)
package_remove telnet || retval=1
package_remove ftp || retval=1
package_remove portmap || retval=1

# Installing openssh-client
package_install openssh-client || retval=1

# Return value
exit $retval

