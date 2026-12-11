# Catalogo dei controlli (giornalieri G, settimanali S, dispositivi D/DS)

Usa solo le righe che si applicano al perimetro. Ogni rilievo cita la norma. Gravità: ROSSO (agire oggi), GIALLO (entro la settimana), INFO.

## Giornaliero — esterno (domini, siti, posta)
| # | Controllo | KO | Norma |
|---|---|---|---|
| G1 | Certificato HTTPS: validità, catena, giorni alla scadenza | < 21 gg GIALLO, < 7 gg o errore ROSSO | CA/B Forum BR (SC-081: max 200 gg dal 15/3/2026, 100 gg dal 15/3/2027); NIST CSF 2.0 PR.DS-02 |
| G2 | Sito raggiungibile, redirect HTTP→HTTPS, HSTS | down ROSSO, HSTS assente GIALLO | RFC 6797; OWASP ASVS 5.0 V12 |
| G3 | Deriva DNS: NS, MX, SPF, DMARC, DKIM, _smtp._tls, CAA, DNSSEC (flag AD) | cambio non spiegato su NS/MX/SPF ROSSO, altri GIALLO | RFC 7208, 6376, 7489, 8460, 8659, 9364; CIS v8.1 §1, §4 |
| G4 | CMS (es. WordPress): aggiornamenti core/plugin/tema in sospeso | update di sicurezza > 24 h GIALLO | CIS v8.1 §7; OWASP Top 10:2025 A03 |
| G5 | Scanner malware del CMS/hosting | ≥ 1 minaccia ROSSO | NIST CSF 2.0 DE.CM-09; CIS §10 |
| G6 | Utenti del CMS: nuovi utenti, cambi ruolo, nuovi admin | nuovo admin ROSSO | CIS §5, §6; OWASP A01 |
| G7 | Activity log 24 h: login anomali, plugin installati, impostazioni cambiate | modifiche non attese GIALLO/ROSSO | NIST CSF 2.0 DE.CM-01/03; CIS §8 |
| G8 | Uptime monitor: downtime 24 h | segnalare | NIST CSF 2.0 DE.CM-01 |

## Settimanale — esterno
| # | Controllo | Norma |
|---|---|---|
| S1 | Posta: SPF ≤ 10 lookup e -all/~all, DMARC (policy, rua, allineamento), DKIM ≥ 2048 bit, MTA-STS | RFC 7208, 6376+8301, 7489, 8461; M3AAWG; requisiti mittenti Google/Yahoo 2024 e Microsoft 2025 |
| S2 | Report DMARC aggregati e TLS-RPT: sorgenti non autorizzate, % allineamento, pronti per p=quarantine? | RFC 7489 §7; RFC 8460 |
| S3 | TLS: solo 1.2/1.3, cipher, catena/OCSP | Mozilla Server Side TLS (Intermediate); NIST SP 800-52r2 |
| S4 | Header: CSP (frame-ancestors), X-Content-Type-Options, Referrer-Policy, Permissions-Policy, cookie Secure/HttpOnly/SameSite | OWASP Secure Headers; ASVS 5.0 V3; OWASP A02 |
| S5 | Certificate Transparency (crt.sh): certificati nuovi 7 gg, emittenti coerenti con CAA | RFC 9162, 8659 |
| S6 | security.txt | RFC 9116 |
| S7 | Esposizione CMS: enumerazione utenti REST, xmlrpc, readme, directory listing, registrazione e pingback | OWASP A01/A02; ASVS 5.0 V8 |
| S8 | Plugin vs vulnerabilità note (Wordfence/WPScan/CISA KEV), plugin inattivi, PHP supportato, staging privato | CIS §2, §7; CISA KEV; NIST CSF ID.AM-02, ID.RA-01 |
| S9 | Backup: ultimo riuscito < 24 h, restore provato | NIST CSF PR.DS-11, RC.RP; CIS §11 |
| S10 | Identità: MFA sugli account admin, app connesse/server MCP, sessioni, application password | CIS §5, §6; NIST CSF PR.AA-01/03; ASVS V6 |
| S11 | Domini: scadenza > 60 gg, transfer lock, privacy WHOIS | NIST CSF ID.AM; ICANN Transfer Policy |
| S12 | Rete overlay/VPN (Tailscale, WireGuard, ZeroTier): dispositivi sconosciuti, key expiry disabilitata, ACL, auth key, Funnel | CIS §1, §12; NIST SP 800-207 |

## Dispositivi — giornaliero (dai file raccolti)
| # | Controllo | KO | Norma |
|---|---|---|---|
| D1 | Aggiornamenti OS e reboot pendente | > 3 gg GIALLO; KEV/critico > 7 gg ROSSO | CIS v8.1 7.3, 7.4; NIST CSF PR.PS-02 |
| D2 | Firewall come da stato atteso | spento ROSSO; regola nuova GIALLO | CIS 4.4, 4.5, 12.2 |
| D3 | Porte in ascolto vs stato atteso; tunnel pubblici (Funnel, ngrok…) | porta nuova su 0.0.0.0 o tunnel pubblico ROSSO | CIS 4.8, 12; NIST SP 800-207 |
| D4 | Autenticazione remota: SSH solo chiave, no root; RDP con NLA | password SSH riattivata ROSSO | CIS 5.2, 6.3, 6.4 |
| D5 | Antimalware: protezione in tempo reale, tamper, firme < 48 h, minacce | minaccia o RTP off ROSSO | CIS 10.1, 10.2; NIST DE.CM-09 |
| D6 | Cifratura disco (BitLocker/FileVault/LUKS) | off o sospesa ROSSO | CIS 3.6, 3.11 |
| D7 | Accessi: login falliti 24 h, utenti/admin/chiavi SSH nuovi, dispositivi nuovi in VPN | > 20 falliti o nuovo utente GIALLO; nuovo admin ROSSO | CIS 5.1, 5.3, 8.2, 1.1 |
| D8 | Dispositivi IoT/kiosk: raggiungibilità (ping) | buco > 30 min GIALLO; tutto KO o log fermo ROSSO | CIS 1.1, 12.2; NIST DE.CM-01 |

## Dispositivi — settimanale
| # | Controllo | Norma |
|---|---|---|
| DS1 | Firmware (fwupd), Secure Boot, TPM | CIS 7.3; NIST SP 800-147/193 |
| DS2 | Patch estese (Ubuntu Pro/ESM, Livepatch) | CIS 7.4 |
| DS3 | Software di terze parti (winget, brew, snap): versioni a rischio | CIS 2.2, 7.4; CISA KEV |
| DS4 | Persistenza: cron, servizi, sudoers, SUID, avvio automatico, attività pianificate: diff con la settimana prima | CIS 2.5, 4.1; MITRE ATT&CK TA0003 |
| DS5 | Hardening Windows: LSA RunAsPPL, UAC, password policy, SMB signing/SMB1, PowerShell logging | CIS Windows 11 Benchmark |
| DS6 | Promemoria mensile: CI runner self-hosted (niente repo pubblici), checklist tablet/IoT | CIS 16.1, 4.10 |

## Semaforo e voto
- ROSSO / D-F: malware, certificato scaduto o < 7 gg, nuovo admin non atteso, cambio DNS non spiegato su MX/NS/SPF, sito giù, firewall o cifratura spenti.
- GIALLO / B-C: update pendenti, header mancanti, DMARC p=none oltre la data concordata, backup > 24 h.
- VERDE / A: nessuna anomalia.
