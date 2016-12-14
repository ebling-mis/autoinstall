#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Installing LaTeX suite (minimal, then full)
package-install texlive texlive-lang-french texlive-latex-extra || retval=1
package-install texlive-full texlive-extra-utils || retval=1

# Installing Gummi
package-install gummi || retval=1

# Installing Dia
package-install dia || retval=1

# Installing PDF Split & Merge
package-install pdfsam || retval=1

# Installing Poppler utils
package-install poppler-utils || retval=1

# Installing LaTeX plugins
package-install gedit-latex-plugin || retval=1
package-install vim-latexsuite || retval=1

# Return value
exit $retval

