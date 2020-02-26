#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Display a message about a deprecated feature
echo -en "$WARN IMPORTANT NOTICE:\n"
echo -en "$WARN   Support for $1 is deprecated\n"
echo -en "$WARN   and will be removed in the near future\n"
log "warning: support for $1 is deprecated and will be removed in the next major release"

