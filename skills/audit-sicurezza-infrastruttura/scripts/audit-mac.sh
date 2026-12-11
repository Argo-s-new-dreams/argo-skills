#!/bin/bash
# Audit sicurezza macOS - SOLA LETTURA. Uso: sudo bash ~/Downloads/audit-mac.sh
# Skill audit-sicurezza-infrastruttura v1.0 - funziona anche senza sudo (adatto a launchd giornaliero)
s(){ echo; echo "=== $1"; }
U=${SUDO_USER:-$USER}
ru(){ if [ "$(id -u)" = 0 ]; then sudo -u "$U" "$@"; else "$@"; fi; }
s "SISTEMA"; sw_vers; sysctl -n hw.model; uptime
s "AGGIORNAMENTI macOS"; softwareupdate -l 2>&1 | tail -n +2 | head -20
s "AGGIORNAMENTI AUTOMATICI"; for k in AutomaticCheckEnabled AutomaticDownload AutomaticallyInstallMacOSUpdates CriticalUpdateInstall ConfigDataInstall; do echo "$k=$(defaults read /Library/Preferences/com.apple.SoftwareUpdate $k 2>/dev/null)"; done
s "FILEVAULT"; fdesetup status
s "FIREWALL"; /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate; /usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode; /usr/libexec/ApplicationFirewall/socketfilterfw --getallowsigned
s "GATEKEEPER / SIP / XPROTECT"; spctl --status; csrutil status; system_profiler SPInstallHistoryDataType 2>/dev/null | grep -A3 -E "XProtect|XProtectPlist" | grep -E "Version|Install Date" | tail -2
s "CONDIVISIONI"; echo "Remote Login: $(systemsetup -getremotelogin 2>/dev/null)"; nc -z -G2 127.0.0.1 22 2>/dev/null && echo "porta 22 APERTA (SSH attivo)" || echo "porta 22 chiusa"; nc -z -G2 127.0.0.1 5900 2>/dev/null && echo "porta 5900 APERTA (Condivisione schermo)" || echo "porta 5900 chiusa"; launchctl print-disabled system 2>/dev/null | grep -E "screensharing|smbd|com.apple.AEServer|ARDAgent" ; sharing -l 2>/dev/null | grep -E "name:|shared over" | head
s "PORTE IN ASCOLTO"; if [ "$(id -u)" = 0 ]; then lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | awk 'NR>1{print $1,$9}' | sort -u; else netstat -anv -p tcp 2>/dev/null | awk '$6=="LISTEN"{print $4}' | sort -u; fi
s "UTENTI ADMIN"; dscl . -read /Groups/admin GroupMembership; dscl . -list /Users UniqueID | awk '$2>=500{print "utente:",$1}'; echo "Ospite: $(defaults read /Library/Preferences/com.apple.loginwindow GuestEnabled 2>/dev/null)"; echo "Login automatico: $(defaults read /Library/Preferences/com.apple.loginwindow autoLoginUser 2>/dev/null || echo no)"
s "BLOCCO SCHERMO"; sysadminctl -screenLock status 2>&1 | tail -1
s "LAUNCHAGENTS / DAEMONS DI TERZE PARTI"; ls /Library/LaunchAgents /Library/LaunchDaemons /Users/$U/Library/LaunchAgents 2>/dev/null | grep -v "^$"
s "LOGIN ITEMS / BACKGROUND"; sfltool dumpbtm 2>/dev/null | grep -E "^\s+Name:|Disposition" | paste - - | grep -i "enabled" | sed 's/ \+/ /g' | sort -u | head -40
s "SOFTWARE DI ACCESSO REMOTO"; ls -d /Applications/{AnyDesk,TeamViewer,"Chrome Remote Desktop Host",RustDesk,Parsec,Splashtop*,"VNC Viewer",Tailscale}.app 2>/dev/null; ls -d /Users/$U/.anydesk 2>/dev/null
s "HOMEBREW (da aggiornare)"; B=$(ls /opt/homebrew/bin/brew /usr/local/bin/brew /Users/$U/.homebrew/bin/brew 2>/dev/null | head -1); [ -n "$B" ] && ru $B outdated 2>/dev/null | head -30 || echo "brew assente"
s "APP DA APP STORE DA AGGIORNARE"; command -v mas >/dev/null && ru mas outdated || echo "mas non installato (controllare App Store a mano)"
s "TAILSCALE"; T=$(ls /Applications/Tailscale.app/Contents/MacOS/Tailscale 2>/dev/null); [ -n "$T" ] && ru "$T" version 2>/dev/null | head -1 && ru "$T" status 2>/dev/null | head -8
s "CHIAVI SSH AUTORIZZATE"; f=/Users/$U/.ssh/authorized_keys; [ -f $f ] && awk '{print $1,$NF}' $f || echo "nessuna"
s "PROFILI MDM"; profiles status -type enrollment 2>/dev/null; profiles list 2>/dev/null | grep -c attribute | sed 's/^/profili installati: /'
echo; echo "=== FINE AUDIT $(date +%FT%T)"
