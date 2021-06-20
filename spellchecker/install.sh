#!/bin/sh

# Dependancies
DEPENDENCIES=""

# Load environment
. ./env.sh || exit 1

# Installing Aspell (default GNU spell checker)
package_install aspell-fr || retval=1
package_install aspell-en || retval=1

# Installing MySpell, used by Firefox/Thunderbird
package_install myspell-fr || retval=1
package_install myspell-dictionary-en || retval=1

## TODO: LanguageTool

# Return value
exit $retval

