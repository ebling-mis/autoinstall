#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing Aspell (default GNU spell checker)
package-install aspell-fr
[ $? -eq 0 ] || retval=1
package-install aspell-en
[ $? -eq 0 ] || retval=1

# Installing MySpell, used by Firefox/Thunderbird
package-install myspell-fr
[ $? -eq 0 ] || retval=1
package-install myspell-en-us
[ $? -eq 0 ] || retval=1
package-install myspell-en-gb
[ $? -eq 0 ] || retval=1

## TODO: LanguageTool

# Return value
exit $retval

