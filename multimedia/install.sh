#!/bin/bash

# Dependancies
DEPENDENCIES=""

# Load environment
. env.sh || exit 1

# Replacing the default music/video reader
package-remove banshee
[ $? -eq 0 ] || retval=1
package-install gmusicbrowser gstreamer0.10-plugins-bad gstreamer0.10-plugins-base gstreamer0.10-plugins-base-apps gstreamer0.10-plugins-good gstreamer0.10-plugins-ugly
[ $? -eq 0 ] || retval=1

# Installing vlc
package-install vlc
[ $? -eq 0 ] || retval=1

# Installing easytag (MP3 tags edition)
package-install easytag
[ $? -eq 0 ] || retval=1

# Installing soundconverter
package-install soundconverter
[ $? -eq 0 ] || retval=1

# Replace the default picture reader
package-remove shotwell shotwell-common
[ $? -eq 0 ] || retval=1
package-install gimp
[ $? -eq 0 ] || retval=1
package-install feh
[ $? -eq 0 ] || retval=1

# Return value
exit $retval

