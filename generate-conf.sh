#!/bin/sh

# Generate and update default configuration file for autoinstall
CONFIG_FILE_NAME="$1"

# Create a backup copy if required
if [ -f "$CONFIG_FILE_NAME" ]; then
    cp -f "$CONFIG_FILE_NAME" "${CONFIG_FILE_NAME}.old"
fi

# Generate the configuration file
cat <<EOT > "$CONFIG_FILE_NAME"
#!/bin/false

# autoinstall.conf
# Configuration file for autoinstall scripts

# This file was generated automatically and corresponds to a default
# configuration.

# Syntax: key=value (shell-like)
# No space or tabs is allowed. Each line shall contain only one entry.

# The absolute path to the log file
logfile=/var/log/autoinstall.log

# Set to 'false' to disable distribution identification. Note that this could
# lead to unknown errors during installation since the autoinstall may not be
# compatible with the target Linux distribution.
# Allowed values: [true|false]
check_compatibility=true

# Send desktop notifications to all connected users when the autoinstall
# terminates. This configuration variable is read only if the program
# /usr/bin/notify-send is installed. The value 'update' specifies to inform
# regular users about 'make update' end only.
# Allowed values: [never|update|always]
send_desktop_notifications=never

# Set to 'true' to force password expiration during installation. All existing
# users will need to change their password after running 'make install'.
# Allowed values: [true|false]
reset_user_passwords=false

# CLIENT-INSTALL ONLY: Set to 'true' if you want to install the macchanger
# package
# Allowed values: [true|false]
install_macchanger=false

# CLIENT-INSTALL ONLY: Set to 'true' if you want to install games.
# Installed games include: Minecraft.
# Allowed values: [true|false]
install_games=false

EOT

# CHeck if the file has changed and warn user
if [ -f "${CONFIG_FILE_NAME}.old" ]; then
    if diff -q "$CONFIG_FILE_NAME" "${CONFIG_FILE_NAME}.old" > /dev/null 2>&1; then
        rm "${CONFIG_FILE_NAME}.old"
    else
        echo "[WARN] A new version of the configuration file has just been installed."
        echo "[WARN] A backup of your previous configuration has been made (*.old)."
    fi
fi

