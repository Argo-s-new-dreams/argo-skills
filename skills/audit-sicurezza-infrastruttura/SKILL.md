---
name: audit-sicurezza-infrastruttura
description: Analizza la sicurezza di una piccola infrastruttura (domini, posta, siti, VPN, PC, server, tablet), consiglia i fix in priorità e imposta controlli giornalieri e settimanali via mail.
---

# Audit sicurezza infrastruttura

Guida chi la usa, in tre fasi, a mettere in sicurezza la propria infrastruttura (casa, studio, piccola azienda) e a tenerla sotto controllo nel tempo. Funziona per domini e posta, siti e CMS, rete overlay/VPN, PC Windows, Mac, server Linux, tablet e dispositivi IoT.

Fasi: **1. Inventario e analisi** → **2. Raccomandazioni e fix** → **3. Controlli ricorrenti**. Si può entrare in una fase qualsiasi (es. "ho già fatto l'analisi, imposta i controlli").

## Regole d'oro (valgono sempre)

1. **Un passo alla volta.** Quando l'utente esegue comandi a mano, dai UN comando per messaggio e aspetta il suo output prima del successivo. Niente elenchi di 5 comandi, niente domande insieme al comando.
2. **Mai segreti negli output.** Gli script non stampano password, token, chiavi di ripristino BitLocker/FileVault, chiavi private, client secret. Se l'utente incolla un segreto, digli di ruotarlo e non ripeterlo.
3. **Solo lettura finché l'utente non dice sì.** Analisi e controlli pianificati non modificano nulla. Ogni correzione si propone e si applica solo dopo un ok esplicito, una alla volta.
4. **Mai inventare risultati.** Se una fonte non è raggiungibile, il controllo è "NON ESEGUITO (motivo)".
5. **Prima chiedi, poi segnali.** Le scelte consapevoli dell'utente (es. DMARC p=none fino a una data, un dominio senza sito, un software di accesso remoto usato con 2FA) vanno registrate come "scelte note" e non segnalate come anomalie.
6. **Cita la norma.** Ogni rilievo ha gravità (ROSSO/GIALLO/INFO) e norma di riferimento.
7. **Dati personali fuori dai file condivisi.** Nel runbook servono nomi host e IP, ma niente password, niente dati personali di terzi.

## Fase 1 — Inventario e analisi

### 1.1 Intervista (breve, una domanda alla volta se l'utente è poco tecnico)
Raccogli e scrivi in una tabella di perimetro:
- **Domini**: quali, dove sono i DNS (registrar, Cloudflare, hosting), chi gestisce la posta (Microsoft 365, Google Workspace, provider).
- **Siti/CMS**: URL, piattaforma (WordPress, ecc.), hosting, se c'è uno staging.
- **Rete**: router, Wi-Fi (SSID, ripetitori), VPN/overlay (Tailscale, WireGuard, ZeroTier).
- **Dispositivi**: per ognuno nome, OS e versione, ruolo (server, portatile, kiosk), IP LAN e VPN, chi lo usa, come lo si raggiunge (SSH, RDP, solo fisico).
- **Account critici**: admin del dominio, del CMS, del tenant cloud; MFA attiva?
- **Cosa conta di più** per l'utente (posta? sito? dati di famiglia?) e cosa è fuori perimetro.

Suggerisci di dare **nomi propri** ai dispositivi (es. un tema mitologico): rende report e comandi leggibili.

### 1.2 Raccolta dati — dagli strumenti più sicuri ai più invasivi
- **Esterno (senza toccare nulla)**: DNS con `dig` o DoH (`https://dns.google/resolve?name=X&type=T`, campo `AD` per DNSSEC); TLS con `openssl s_client`, `testssl.sh` o SSL Labs; header con `curl -sI`; Certificate Transparency con `https://crt.sh/?q=<dominio>&output=json`; `security.txt`. Se la rete dell'ambiente è bloccata, usa il browser o chiedi all'utente di eseguire il comando.
- **Connettori/MCP** se disponibili (WordPress.com, Microsoft 365, Google, Cloudflare…): plugin, utenti, activity log, backup, scanner malware, report DMARC nella casella.
- **Dispositivi**: script di audit in sola lettura (vedi `scripts/` se presenti, altrimenti scrivili sul modello sotto). L'utente li scarica, li lancia e incolla l'output.
  - Linux: `sudo bash audit-linux.sh` — sistema, reboot, apt/snap/firmware, Ubuntu Pro, porte (`ss -tulpn`), ufw/nft, `sshd -T`, VPN (serve/funnel), utenti con shell, uid 0, sudoers NOPASSWD, password vuote, authorized_keys, login falliti, AppArmor, cifratura disco, servizi, cron, docker, SUID, world-writable.
  - Windows (PowerShell da admin): `powershell -ExecutionPolicy Bypass -File audit-windows.ps1` — Windows Update e reboot, winget, Defender (RTP, Tamper, firme, minacce), firewall profili e regole Allow, porte, RDP/NLA, OpenSSH, SMB1/signing, BitLocker (**solo stato, mai la recovery key**), Secure Boot/TPM/VBS, RunAsPPL, UAC, admin locali, policy password, evento 4625, avvio automatico, attività pianificate non Microsoft, software di accesso remoto.
  - macOS: `bash audit-mac.sh` (anche senza sudo) — softwareupdate, FileVault, firewall + stealth, Gatekeeper/SIP/XProtect, condivisioni (22/5900/SMB), porte, admin, ospite, login automatico, blocco schermo, LaunchAgents/Daemons, login items, accesso remoto, brew/mas, profili MDM.
  - Android/iOS/IoT: checklist a mano (Info > patch di sicurezza, Play Protect, app sconosciute, app admin dispositivo, opzioni sviluppatore, blocco schermo, Wi-Fi).
- **Consegna dei file**: i browser scaricano spesso i `.ps1` come `.txt` (o bloccano il download): fornisci anche una copia `.txt` e il comando per rinominarla (`Rename-Item .\audit-windows.ps1.txt audit-windows.ps1`). Fai cancellare le vecchie copie in Download prima di riscaricare, per evitare i file "(1)".

### 1.3 Analisi e report
Per ogni asset dai un **voto A-F** e un semaforo, poi la lista dei rilievi in ordine di gravità. Controlli tipici del primo audit:
- **Posta e DNS**: SPF (≤ 10 lookup, `-all`/`~all`), DKIM attivo e ≥ 2048 bit, DMARC con `rua` (partire da `p=none`, poi `quarantine` dopo 2-4 settimane di report puliti), TLS-RPT, MTA-STS, CAA, DNSSEC, scadenza e transfer lock del dominio.
- **Siti**: certificato e scadenza, HSTS, header (CSP con frame-ancestors, X-Content-Type-Options, Referrer-Policy, Permissions-Policy), cookie, plugin vulnerabili o inattivi, utenti e admin, registrazione aperta e account spam, xmlrpc/pingback, enumerazione utenti, staging pubblico, backup, PHP supportato.
- **Rete/VPN**: dispositivi sconosciuti, key expiry disabilitata, ACL troppo larghe, servizi esposti su internet (Funnel/tunnel), dispositivi IoT che non serve tenere in VPN.
- **Dispositivi**: aggiornamenti, firewall, porte esposte, SSH/RDP, antimalware, cifratura, admin, persistenza.

Problemi reali visti sul campo, da controllare sempre:
- Recovery key BitLocker finita in un output o in una chat → ruotarla (nuova protezione RecoveryPassword, rimuovere la vecchia).
- Regole firewall Windows aperte da software (es. streaming giochi) e SMB/RDP/SSH aperti a "Qualsiasi" → limitarle a LAN + VPN.
- Runner CI self-hosted su una macchina di casa che accetta repository pubblici → disattivare "Allow public repositories".
- Servizi LLM locali (Ollama, ecc.) in ascolto su 0.0.0.0 → solo 127.0.0.1.
- Tablet/IoT che "perde la rete": spesso è il **MAC casuale** di Android (la prenotazione DHCP non vale più) o un **ripetitore** Wi-Fi con WPA/WPA2 misto TKIP. Disattiva il MAC casuale per quella rete, prenota l'IP sul MAC del dispositivo, collegalo alla rete diretta del router, porta il ripetitore a WPA2-AES. Non dare la colpa alla VPN prima di aver verificato.
- Dispositivi Android fermi a patch vecchie: non si correggono, si **mitigano** (solo LAN, nessuna app superflua, accesso minimo) e si registrano come rilievo noto accettato.

## Fase 2 — Raccomandazioni e fix

Ordina le azioni così: **ROSSO** (oggi) → **GIALLO** (questa settimana) → **INFO/miglioramenti**. A parità di gravità, prima quelle a impatto alto e sforzo basso.

**Formato obbligatorio di ogni rilievo** (anche nelle mail dei controlli):
1. **Cosa e perché** — 1-2 righe, gravità, norma.
2. **Come risolverlo a mano** — passi numerati e concreti: menu e URL esatti del pannello (registrar, CMS, console cloud, Intune/Entra/Defender), comando esatto, e **come verificare** che sia risolto.
3. **Fallo fare all'assistente** — un prompt pronto da incollare, autosufficiente: asset, evidenza (versione, record, header, output), data del rilievo, cosa fare, e la frase "chiedimi conferma prima di modificare". Se c'è una chat/progetto di riferimento, mettine il link.

Esempio di prompt: "Controllo del 10/12: sul sito esempio.it il plugin X è alla 3.9.9, la 4.0.0 contiene fix di sicurezza. Verifica changelog e aggiornalo su produzione e staging. Chiedimi conferma prima di aggiornare."

Quando prepari script di correzione: un file per dispositivo, idempotente, che mostra lo stato prima e dopo, con backup delle configurazioni toccate (es. `sshd_config.d/40-hardening.conf` invece di modificare il file principale; `sshd -t` prima del reload; non chiudere la sessione SSH finché una seconda non entra). Per Windows: preferire regole firewall con `RemoteAddress` = LAN + VPN.

Dopo ogni fix, aggiorna lo **stato atteso** del dispositivo nel runbook: è ciò contro cui confronteranno i controlli ricorrenti.

## Fase 3 — Controlli ricorrenti

### 3.1 Architettura consigliata
- **Runbook unico** (`runbook.md`): perimetro, scelte note, stato atteso per dispositivo, controlli giornalieri e settimanali con soglie e norme, formato mail. I job lo rileggono a ogni esecuzione: per cambiare i controlli si cambia il runbook, non lo script.
- **Baseline** (`baseline.json`): record DNS, certificati, plugin e versioni, utenti, porte, regole. Al primo run si crea, poi si confronta e si aggiorna. Ogni differenza è un rilievo.
- **Storico** (`storico.md`): una riga per run (data, tipo, semaforo/voto, n. criticità) per il trend.
- **Dove gira**: idealmente un **server sempre acceso** (mini PC Linux, NAS) con rete libera, perché i job cloud spesso non raggiungono DNS/TLS esterni. Alternative: attività pianificata cloud dell'assistente; Copilot Studio con trigger ricorrente.
- **Motore**: `cron` + Claude Code headless (`claude -p "<prompt>" --allowedTools ...`) con strumenti ristretti a sola lettura (`dig`, `openssl`, `curl`, `testssl.sh`, `jq`, `whois`, Read/Write nella cartella) più i connettori MCP necessari. Mail inviata con il connettore di posta (Microsoft 365 o Gmail) o con un MTA locale.
- **Dispositivi**: i dati si raccolgono **prima** di chiamare l'AI, con meccanismi a privilegio minimo, e l'AI legge solo i file:
  - server locale: `sudo` NOPASSWD limitato a **un solo** script `root:root 755` (es. `/usr/local/sbin/raccogli-audit`);
  - PC Windows: chiave SSH dedicata con `from="<ip del server>",command="C:\ProgramData\audit\audit-windows.ps1"` in `administrators_authorized_keys`; se il PC è spento → NON ESEGUITO, GIALLO solo dopo 7 giorni di assenza;
  - Mac: `launchd` utente che lancia l'audit al mattino o al risveglio e una cartella sincronizzata (es. Syncthing send-only → receive-only) che porta il file sul server; report vecchio > 48 h = NON ESEGUITO;
  - IoT/kiosk solo LAN: ping ogni 5 minuti dal server in un log, riassunto 24 h (buco più lungo).

### 3.2 Cadenza e contenuto
- **Giornaliero** (es. mar-dom, mattina, orario non tondo): certificati, raggiungibilità e HSTS, deriva DNS, aggiornamenti CMS, malware, utenti/admin nuovi, activity log 24 h, uptime; dispositivi: aggiornamenti, firewall, porte, autenticazione remota, antimalware, cifratura, accessi falliti e account nuovi, raggiungibilità IoT. Mail corta: oggetto `[Sicurezza] Giornaliero <data> — VERDE|GIALLO|ROSSO`; se tutto verde max 15 righe.
- **Settimanale** (es. lunedì mattina): tutto il giornaliero più posta approfondita (SPF/DKIM/DMARC/MTA-STS), lettura report DMARC e TLS-RPT, TLS e cipher, header di sicurezza, Certificate Transparency, security.txt, esposizione CMS, plugin vs vulnerabilità note (CISA KEV, Wordfence/WPScan), backup, identità e MFA, scadenza domini, VPN; dispositivi: firmware/Secure Boot/TPM, patch estese, software terze parti, persistenza (diff settimanale), hardening Windows; promemoria mensili (runner CI, checklist tablet). Oggetto `[Sicurezza] Report settimanale <data> — voto A-F`, con sintesi e trend, voti per asset, tabella controlli con norma, cosa è cambiato, azioni aperte nel formato rilievo, controlli non eseguiti, elenco norme.
- Catalogo completo con ID, soglie e norme: `references/catalogo-controlli.md` (se presente).

### 3.3 Manutenzione da prevedere
- **Login che scade**: il login dell'assistente sul server scade periodicamente. Lo script deve leggere l'avviso di scadenza dal log e metterlo in cima alla mail; se il job fallisce deve partire comunque una mail "ERRORE ESECUZIONE". Se non arriva nessuna mail, il problema è quasi sempre il login.
- Fuso orario del server corretto prima del cron.
- Tieni attivi i job cloud di riserva finché il primo run sul server non è andato a buon fine, poi mettili in pausa.

### 3.4 Installazione guidata (un passo alla volta)
1. Pacchetti: `dnsutils openssl curl jq whois` + `testssl.sh`.
2. Assistente CLI installato e login **interattivo** (i token headless spesso non portano i connettori); verifica i connettori con `/mcp`.
3. Cartella `~/security-checks` con `runbook.md`, `run-check.sh`, `baseline.json` vuota.
4. Raccoglitori dispositivi (sudo limitato, chiave SSH a comando forzato, launchd + sync, ping IoT).
5. Prova manuale `run-check.sh giornaliero` e verifica la mail.
6. `crontab -e` con giornaliero e settimanale.

## Norme di riferimento
NIST Cybersecurity Framework 2.0 · CIS Critical Security Controls v8.1 · CIS Benchmarks (Windows 11, Ubuntu, macOS) · OWASP Top 10:2025 · OWASP ASVS 5.0 · OWASP Secure Headers · Mozilla Server Side TLS (Intermediate) · NIST SP 800-52r2 · NIST SP 800-207 (Zero Trust) · NIST SP 800-147/193 (firmware) · CA/B Forum Baseline Requirements (SC-081) · RFC 6797 (HSTS), 7208 (SPF), 6376 + 8301 (DKIM), 7489 (DMARC), 8460 (TLS-RPT), 8461 (MTA-STS), 8659 (CAA), 9116 (security.txt), 9162 (CT), 9364 (DNSSEC) · M3AAWG · requisiti mittenti Google/Yahoo 2024 e Microsoft 2025 · CISA KEV · MITRE ATT&CK.

Prima di citare versioni e date delle norme (es. durata massima dei certificati), verificale con una ricerca: cambiano.

## Stile
Colloquiale e diretto, nella lingua dell'utente. Lead con il risultato. Spiega il perché in una riga, non una lezione. Celebra i progressi: il voto che sale da C a A motiva più di un elenco di problemi.
