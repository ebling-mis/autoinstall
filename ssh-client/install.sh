#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Screen MUST NOT be installed : by letting connections open, it can
# represent a security leak!

# Purging telnet, ftp and portmap (unsecured daemons)
package-remove telnet || retval=1
package-remove ftp || retval=1
package-remove portmap || retval=1

# Installing openssh-client
package-install openssh-client || retval=1

# Return value
exit $retval

