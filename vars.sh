############################################
#          Variables declarations          #
############################################

# These variables are used by the autoinstall scripts and can be changed by
# the user, however the edition of this file is NOT necessary for a regular
# use. If some values are not given and are required by a target, the
# autoinstall will prompt the user for a value and write it in this file.


# Specify the *absolute* path to the log file
AUTOINSTALL_LOG_FILE="/var/log/autoinstall.log"

# Check current Linux distribution and version
# Set this variable to 0 to disable distribution identification. Note that this
# could lead to unknown errors during installation.
CHECK_LINUX_DISTR=1
# Variables set by pre-install.sh, any previous value would be ovewritten.
LINUX_DISTR=""
LINUX_DISTR_VERSION=""

# Choose a login and password to protect GRUB2.
# Be aware that your keyboard may be in QWERTY before the OS boots and that
# your login and password should not contain Q, A, W, Z, M letters and special
# characters, unless you now *exactly* what you're doing!
GRUB2_LOGIN="grub"
GRUB2_PASSWD=""

# If you do want the autoinstallation to force user passwords expiration, set
# this variable to 1, otherwise set it to 0
RESET_USER_PASSWD=0

# CLIENT-INSTALL ONLY: if you want to install the macchanger package, set this
# variable to 1, otherwise set it to 0
USE_MACCHANGER=0

# CLIENT-INSTALL ONLY: if you want to install and use the latest Firefox
# version instead of the default Firefox ESR, set this variable to 1,
# otherwise set it to 0
USE_LATEST_FIREFOX=0

# Choose whether a desktop notification is send to all connected users when
# the installation/update is finished or not. This configuration variable is
# read only if the 'notify-send' program is installed in /usr/bin/. The
# notification will not display any information about warnings or errors, only
# the fact that the process is finished.
SEND_DESKTOP_NOTIFICATIONS=0

# SERVER-INSTALL & SSH-SERVER-INSTALL ONLY: network interfaces names
# If these variables are empty, the scripts will prompt the user which
# interface to use among the available interfaces at that point.
# The IFACE_WEB is the interface connected to the internet, whereas the
# IFACE_LAN is the local network interface of the server.
IFACE_WEB=""
IFACE_LAN=""

# SERVER-INSTALL & SSH-SERVER-INSTALL ONLY: knock sequence for SSH server.
# Example: "7000:tcp,8000:udp,9000:tcp"
KNOCKD_SEQUENCE=""

# SERVER-INSTALL ONLY: domain name for DHCP & DNS servers
DOMAIN_NAME=""

# SERVER-INSTALL ONLY: email address for root
MAIL_ROOT=""

# SERVER-INSTALL ONLY: SMTP configuration (to send emails)
SMTP_SERVER="smtp.gmail.com:587"
SMTP_LOGIN=""
SMTP_PASSWD=""

