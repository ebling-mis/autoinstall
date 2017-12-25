#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing Aspell (default GNU spell checker)
package-install aspell-fr || retval=1
package-install aspell-en || retval=1

# Installing MySpell, used by Firefox/Thunderbird
package-install myspell-fr || retval=1
package-install myspell-en-us || retval=1
package-install myspell-en-gb || retval=1

## TODO: LanguageTool

# Return value
exit $retval

