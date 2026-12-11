#!/usr/bin/env bash
# Audit sicurezza Linux (Ubuntu) - SOLA LETTURA. Uso: sudo bash audit-linux.sh
# Skill audit-sicurezza-infrastruttura v1.0 - usabile anche come raccoglitore per i controlli pianificati (sudo NOPASSWD limitato a questo script)
s(){ echo; echo "=== $1"; }
s "SISTEMA"; hostnamectl 2>/dev/null | egrep "Static|Operating|Kernel|Virtualization"; uptime -p
s "REBOOT"; [ -f /var/run/reboot-required ] && cat /var/run/reboot-required.pkgs 2>/dev/null || echo "nessun reboot richiesto"
s "APT"; apt-get -s -o Debug::NoLocking=1 upgrade 2>/dev/null | grep -c ^Inst; apt list --upgradable 2>/dev/null | grep -v Listing | head -30
s "UNATTENDED-UPGRADES"; dpkg -l unattended-upgrades 2>/dev/null | tail -1 | awk '{print $1,$3}'; cat /etc/apt/apt.conf.d/20auto-upgrades 2>/dev/null; tail -3 /var/log/unattended-upgrades/unattended-upgrades.log 2>/dev/null
s "UBUNTU PRO / ESM"; pro status 2>/dev/null | head -15
s "FIRMWARE"; fwupdmgr get-updates --no-unreported-check --no-metadata-check 2>&1 | grep -E "│|Devices|No updat|New version|•" | head -25
s "SNAP"; snap refresh --list 2>&1 | head
s "PORTE IN ASCOLTO"; ss -tulpnH | awk '{print $1,$5,$7}' | sort -u
s "FIREWALL"; ufw status verbose 2>&1 | head -25; nft list ruleset 2>/dev/null | grep -c . | sed 's/^/righe nftables: /'
s "SSHD (porta 22, client LAN)"; mkdir -p /run/sshd; U=${SUDO_USER:-$USER}; sshd -T -C lport=22,user=$U,host=test,addr=192.0.2.10 2>/dev/null | egrep -i "^(port|permitrootlogin|passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|x11forwarding|maxauthtries|allowusers|listenaddress) "
s "TAILSCALE"; tailscale version 2>/dev/null | head -1; tailscale status 2>/dev/null | head -10; tailscale serve status 2>&1 | head -5; tailscale funnel status 2>&1 | head -5; tailscale debug prefs 2>/dev/null | egrep -i '"(RunSSH|ShieldsUp|CorpDNS|RouteAll|AdvertiseRoutes|ExitNodeID)"'
s "UTENTI CON SHELL"; awk -F: '$7 !~ /(nologin|false|sync)$/ {print $1,$3,$7}' /etc/passwd
s "UID 0 / SUDO"; awk -F: '$3==0{print "uid0:",$1}' /etc/passwd; getent group sudo admin; ls /etc/sudoers.d/; grep -rh NOPASSWD /etc/sudoers /etc/sudoers.d/ 2>/dev/null
s "PASSWORD VUOTE / BLOCCATE"; awk -F: '($2==""){print "VUOTA:",$1}' /etc/shadow; passwd -S -a 2>/dev/null | awk '$2=="P"{print "password attiva:",$1}'
s "CHIAVI SSH AUTORIZZATE"; for h in /root /home/*; do f=$h/.ssh/authorized_keys; [ -f $f ] && echo "$f: $(grep -c . $f) chiavi" && awk '{print "  ",$1,$NF}' $f; done
s "ACCESSI FALLITI (24h)"; journalctl --since -24h -q 2>/dev/null | grep -Ei "failed password|invalid user|authentication failure" | wc -l
s "ACCESSI FALLITI (7gg)"; journalctl --since -7d -q 2>/dev/null | grep -Ei "failed password|invalid user|authentication failure" | wc -l; last -n 10 -a 2>/dev/null | head -10
s "APPARMOR"; aa-status 2>/dev/null | head -4
s "CIFRATURA DISCO"; lsblk -o NAME,TYPE,FSTYPE,MOUNTPOINT | egrep -i "crypt|NAME|/ *$|/home"
s "SERVIZI ATTIVI (non di sistema)"; systemctl list-units --type=service --state=running --no-legend | awk '{print $1}' | egrep -v "^(systemd|dbus|cron|rsyslog|polkit|udisks|upower|accounts|snapd|ModemManager|NetworkManager|wpa_|getty|user@|avahi|bluetooth|colord|cups|gdm|power|rtkit|switcheroo|thermald|kerneloops|fwupd|packagekit|unattended)" 
s "CRON"; for u in $(cut -d: -f1 /etc/passwd); do c=$(crontab -l -u $u 2>/dev/null | grep -v '^#' | grep .); [ -n "$c" ] && echo "[$u]" && echo "$c"; done; ls /etc/cron.d/
s "DOCKER"; command -v docker >/dev/null && docker ps --format '{{.Names}} {{.Image}} {{.Ports}}' 2>/dev/null || echo "docker assente"
s "FILE WORLD-WRITABLE IN /etc /usr"; find /etc /usr -xdev -type f -perm -0002 2>/dev/null | head
s "SUID INSOLITI"; find / -xdev -perm -4000 -type f 2>/dev/null | egrep -v "^/(usr/)?(bin|sbin|lib)/|snap/" | head
s "FILE SUDOERS E SCRIPT"; ls -l /etc/sudoers.d/ /usr/local/sbin/
# Opzionale: porte comuni di un altro host della rete. Uso: TARGET=<ip> sudo -E bash audit-linux.sh
[ -n "${TARGET:-}" ] && { s "PORTE COMUNI SU $TARGET"; for p in 22 80 135 139 443 445 3389 5985 5986 5900; do timeout 2 bash -c "echo >/dev/tcp/$TARGET/$p" 2>/dev/null && echo "$TARGET:$p APERTA"; done; }
echo; echo "=== FINE AUDIT $(date -Is)"
