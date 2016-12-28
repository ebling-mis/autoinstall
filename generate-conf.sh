#!/bin/bash

# Generate and update default configuration file for autoinstall
CONFIG_FILE_NAME="$1"

# Create a backup copy if required
if [ -f "$CONFIG_FILE_NAME" ]; then
    cp -f "$CONFIG_FILE_NAME" "${CONFIG_FILE_NAME}.old"
fi

# Generate the configuration file
echo -en "# autoinstall.conf\n# Configuration file for autoinstall scripts\n\n" > "$CONFIG_FILE_NAME"
echo -en "# This file was generated automatically and corresponds to a default\n# configuration.\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# Syntax: key=value (shell-like)\n# No space or tabs is allowed. Each line shall contain only one entry.\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# The absolute path to the log file\nlogfile=/var/log/autoinstall.log\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# Set to 'false' to disable distribution identification. Note that this could\n# lead to unknown errors during installation since the autoinstall may not be\n# compatible with the target Linux distribution.\n# Allowed values: [true|false]\ncheck_compatibility=true\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# Send desktop notifications to all connected users when the autoinstall\n# terminates. This configuration variable is read only if the program\n# /usr/bin/notify-send is installed. The value 'update' specifies to inform\n# regular users about 'make update' end only.\n# Allowed values: [never|update|always]\nsend_desktop_notifications=never\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# Set to 'true' to force password expiration during installation. All existing\n# users will need to change their password after running 'make install'.\n# Allowed values: [true|false]\nreset_user_passwords=false\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# CLIENT-INSTALL ONLY: Set to 'true' if you want to install the macchanger\n# package\n# Allowed values: [true|false]\ninstall_macchanger=false\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# CLIENT-INSTALL ONLY: Set to 'true' if you want to install and use the latest\n# Firefox version instead of the default Firefox ESR.\n# Allowed values: [true|false]\ninstall_latest_firefox=false\n\n" >> "$CONFIG_FILE_NAME"
echo -en "# CLIENT-INSTALL ONLY: Set to 'true' if you want to install games.\n# Installed games include: Minecraft.\n# Allowed values: [true|false]\ninstall_games=false\n\n" >> "$CONFIG_FILE_NAME"

# CHeck if the file has changed and warn user
if [ -f "${CONFIG_FILE_NAME}.old" ]; then
    if diff "$CONFIG_FILE_NAME" "${CONFIG_FILE_NAME}.old" &> /dev/null; then
        rm "${CONFIG_FILE_NAME}.old"
    else
        WARN="[\033[0;33mWARN\033[0m]"
        echo -en "$WARN A new version of the configuration file has just been installed.\n"
        echo -en "$WARN A backup of your previous configuration has been made (*.old).\n"
    fi
fi

