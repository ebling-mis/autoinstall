# Autoinstall makefile

# http://ftp.gnu.org/old-gnu/Manuals/make-3.79.1/html_chapter/make_5.html
# Use "@" before a command to avoid echoing it
# Use "-" before a command to prevent "make" to stop executing the rule on an error on this command
CONFIGURATION ?= autoinstall.conf

.PHONY: default
default:
	@echo "Usage: 'make TARGET' with TARGET being one of the following:"
	@echo "  - pre-install       : to check the parameters before running the installation"
	@echo "  - security-install  : to reconfigure Debian to improve security"
	@echo "  - common-install    : to install basic software"
	@echo "  - client-install    : to install and configure a client with GNOME Desktop"
	@echo "  - ssh-server-install: to install an SSH server"
	@echo "  - server-install    : to install a rooter with DHCP, DNS & SSH servers"
	@echo "  - analyze-install   : to check running daemons and the kernel version"
	@echo "  - update            : to look for and install system and config updates"
	@echo "  - firewall-update   : to update the firewall (interactive)"
	@echo "  - $(CONFIGURATION)  : to generate a default configuration file"

.PHONY: pre-install
pre-install: $(CONFIGURATION)
	@./pre-install.sh # critical

.PHONY: security-install
security-install: pre-install
	@apt/install.sh # critical
	@grub2/install.sh # critical
	-@security/install.sh
	-@pam/install.sh
	-@network-common/install.sh

.PHONY: common-install
common-install: security-install
	-@locales/install.sh
	-@drivers/install.sh
	-@sysutils/install.sh
	-@vim/install.sh
	-@pager/install.sh
	-@ntp-client/install.sh
	-@ssh-client/install.sh
	-@shell/install.sh

.PHONY: client-install
client-install: common-install
	@gnome-desktop/install.sh # critical
	-@java/install.sh
	-@firefox/install.sh
	-@latex/install.sh
	-@spellchecker/install.sh
	-@archives/install.sh
	-@multimedia/install.sh
	-@git/install.sh
	-@network-client/install.sh
	-@firewall-client/install.sh
	-@autolog/install.sh # post-install
	-@./post-install.sh # post-install

.PHONY: ssh-server-install
ssh-server-install: pre-install /etc/init.d/firewall
	-@ssh-server/install.sh
	-@./post-install.sh # post-install

.PHONY: server-install
server-install: common-install
	-@network-server/install.sh
	-@firewall-server/install.sh # must come after network-server
	-@exim4/install.sh
	-@logcheck/install.sh
	-@ssh-server/install.sh # must come after firewall-server & network-server
	-@dhcp-server/install.sh # must come after firewall-server & network-server
	-@dns-server/install.sh # must come after firewall-server
	-@autolog/install.sh # post-install
	-@./post-install.sh # post-install

.PHONY: analyze-install
analyze-install: analyze-install.sh
	-@./analyze-install.sh

.PHONY: update
update: $(CONFIGURATION)
	@./pre-install.sh --update # critical
	-@git/update.sh
	-@drivers/update.sh
	-@shell/update.sh
	-@vim/update.sh
	-@pam/update.sh
	-@apt/update.sh
	-@firefox/update.sh # must come after apt-update to restore symlink
	-@./post-install.sh --update # post-install

.PHONY: firewall-update
firewall-update: /etc/init.d/firewall /usr/bin/vimdiff
	@grep -q "FIREWALL_VERSION=client" /etc/init.d/firewall && firewall-client/update.sh || firewall-server/update.sh

$(CONFIGURATION): generate-conf.sh
	@./generate-conf.sh "$(CONFIGURATION)"

