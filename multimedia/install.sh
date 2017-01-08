#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Replacing the default video reader
package-remove totem || retval=1
package-install vlc || retval=1

# Replacing the default music reader
package-remove banshee || retval=1
package-remove rhythmbox || retval=1
package-remove goobox || retval=1 # default minimal CD reader
package-install gmusicbrowser gstreamer0.10-plugins-bad gstreamer0.10-plugins-base gstreamer0.10-plugins-base-apps gstreamer0.10-plugins-good gstreamer0.10-plugins-ugly || retval=1

# Install a minimal video converter for Firefox add-on Video Download Helper
package-install libav-tools || retval=1

# Installing puddletag (MP3 tags edition)
package-install puddletag || retval=1

# Installing soundconverter
package-install soundconverter || retval=1

# Replace the default picture reader
package-remove shotwell shotwell-common || retval=1
package-install gimp || retval=1
package-install feh || retval=1

# Return value
exit $retval

