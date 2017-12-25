#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing iptables (for the firewall)
package-install iptables
[ $? -eq 0 ] || retval=1

# Installing knockd (port-knocking both for server and client)
package-install knockd
[ $? -eq 0 ] || retval=1

# Return value
exit $retval

