#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

start_doing "Updating LensFun correction database"
lensfun-update-data > /dev/null 2>&1
finished_doing "$OK" "LensFun correction database up-to-date"

# Return value
exit $retval

