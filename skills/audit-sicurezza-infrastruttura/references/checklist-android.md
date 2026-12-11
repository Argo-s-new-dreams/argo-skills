# Checklist tablet/telefono Android (a mano, un passo alla volta)
| # | Dove | Atteso | Norma |
|---|---|---|---|
| T1 | Impostazioni > Info > Versione Android + livello patch | ancora supportato; patch < 60 gg (se fermo: rilievo noto, mitigare con accesso minimo) | CIS 7.3 |
| T2 | Aggiornamento software + aggiornamento sistema Google Play | nessun update in attesa | CIS 7.4 |
| T3 | Play Store > Play Protect | attivo, nessuna app dannosa | CIS 10.1 |
| T4 | Blocco schermo | PIN ≥ 6 cifre, blocco ≤ 2 min (kiosk: eccezione documentata) | CIS 4.3, 4.10 |
| T5 | Crittografia | attiva (sempre da Android 10) | CIS 3.6 |
| T6 | Installa app sconosciute | nessuna app autorizzata | CIS 2.5 |
| T7 | App di amministrazione dispositivo + Accessibilità | solo app note | MITRE ATT&CK Mobile T1626 |
| T8 | Opzioni sviluppatore | off (niente debug USB/wireless) | CIS 4.1 |
| T9 | Wi-Fi | MAC casuale OFF solo se serve prenotazione DHCP; rete WPA2-AES/WPA3, niente TKIP; meglio rete diretta che ripetitore | CIS 12.6 |
| T10 | VPN/overlay | su un kiosk solo LAN di solito non serve: toglierlo riduce la superficie | NIST SP 800-207 |
