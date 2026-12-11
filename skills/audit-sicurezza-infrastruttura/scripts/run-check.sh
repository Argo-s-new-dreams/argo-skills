#!/usr/bin/env bash
# Controlli di sicurezza ricorrenti headless con Claude Code (claude -p) - skill audit-sicurezza-infrastruttura v1.0
# Uso: run-check.sh giornaliero|settimanale     (da cron, sul server di controllo)
# Prerequisiti: Claude Code installato e loggato con login interattivo (non setup-token se servono i connettori claude.ai),
# connettore mail (es. Microsoft 365 / Gmail) e connettori degli asset (es. WordPress.com) visibili in /mcp.
set -uo pipefail
TIPO="${1:?giornaliero|settimanale}"
BASE="${BASE:-$HOME/security-checks}"          # cartella con runbook.md, baseline.json, storico.md
RCPT="${RCPT:?imposta RCPT=indirizzo@destinatario nel crontab}"
MAIL_TOOL="${MAIL_TOOL:-outlook_send_mail}"      # nome dello strumento di invio del tuo connettore mail
cd "$BASE" || exit 1
mkdir -p reports logs dispositivi
DATA="$(date +%F)"; OUT="reports/${DATA}-${TIPO}.html"; LOG="logs/${DATA}-${TIPO}.log"
export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
# Strumenti ammessi: solo lettura di rete + lettura/scrittura file nella cartella + connettori. Adatta i nomi dei connettori MCP.
TOOLS=("Read" "Write" "Edit" "Bash(dig:*)" "Bash(openssl:*)" "Bash(curl:*)" "Bash(testssl.sh:*)" "Bash(jq:*)" "Bash(date:*)" "Bash(whois:*)" ${MCP_TOOLS:-})

# 1) Raccolta dati dei dispositivi PRIMA di Claude (Claude legge solo i file, non lancia comandi sui dispositivi)
#    Server locale: sudo NOPASSWD limitato a UN solo script root:root 755
[ -x /usr/local/sbin/raccogli-audit ] && { sudo -n /usr/local/sbin/raccogli-audit || echo "RACCOLTA LOCALE NON ESEGUITA (exit $?)"; } >dispositivi/server.txt 2>&1
#    PC Windows remoto: chiave SSH dedicata con from="<ip del server>",command="C:\ProgramData\audit\audit-windows.ps1" in administrators_authorized_keys
if [ -n "${WIN_HOST:-}" ]; then
  { timeout 600 ssh -i "$HOME/.ssh/audit_win" -o BatchMode=yes -o ConnectTimeout=20 -o StrictHostKeyChecking=accept-new "$WIN_HOST" || echo "HOST WINDOWS NON RAGGIUNGIBILE (exit $?) - probabilmente spento"; } >dispositivi/windows.txt 2>&1
fi
#    Mac: launchd sul Mac scrive il report e Syncthing lo porta qui; registriamo l'età del file
F=dispositivi/mac/mac.txt
if [ -f "$F" ]; then echo "mac.txt aggiornato $(( ($(date +%s) - $(stat -c %Y "$F")) / 3600 )) ore fa" >dispositivi/mac-eta.txt; else echo "mac.txt ASSENTE" >dispositivi/mac-eta.txt; fi
#    Dispositivi IoT/kiosk solo LAN: un cron fa ping ogni 5 minuti in dispositivi/<nome>-ping.log; qui il riassunto 24h
for L in dispositivi/*-ping.log; do
  [ -f "$L" ] || continue; N=$(basename "$L" -ping.log)
  tail -n 2016 "$L" >"$L.tmp" && mv "$L.tmp" "$L"
  { echo "$N - ping ogni 5 minuti"; echo "Ultimo: $(tail -n1 "$L")"
    echo "24h: $(tail -n 288 "$L" | grep -c ' OK$') OK, $(tail -n 288 "$L" | grep -c ' KO$') KO"
    echo "Buco più lungo 24h: $(tail -n 288 "$L" | awk '$3=="KO"{c++; if(c>m)m=c; next}{c=0} END{print (m+0)*5}') minuti"; } >"dispositivi/$N.txt"
done

# 2) Avviso se il login di Claude sta per scadere (altrimenti le mail smettono di arrivare in silenzio)
AUTHWARN="$(ls -t logs/*.log 2>/dev/null | head -n1 | xargs -r grep -h -m1 -i 'sign-in ends\|login expires' || true)"
AVVISO=""; [ -n "$AUTHWARN" ] && AVVISO="IMPORTANTE: in cima al report metti un avviso in rosso: il login di Claude su questo server sta per scadere ('${AUTHWARN}'): rinnovarlo con 'claude auth login'."

if [ "$TIPO" = "giornaliero" ]; then SEZ="la sezione CONTROLLO GIORNALIERO"; else SEZ="tutti i controlli giornalieri e settimanali"; fi
PROMPT="${AVVISO}
Leggi runbook.md in questa cartella ed esegui ${SEZ}, in SOLA LETTURA.
Rete: DNS con dig (+dnssec), TLS con openssl s_client/testssl.sh, header con curl -sI, CT con https://crt.sh/?q=<dominio>&output=json, siti e posta con i connettori MCP disponibili.
Dispositivi: usa solo i file già raccolti in dispositivi/. Non lanciare comandi sui dispositivi.
Confronta con baseline.json (creala se manca) e aggiornala; aggiungi una riga a storico.md.
Scrivi il report HTML in ${OUT} nel formato del runbook (ogni rilievo: cosa e perché + norma, passi a mano, prompt pronto da incollare).
Non scrivere mai segreti nel report (password, token, chiavi di ripristino, chiavi private).
Invia il report a ${RCPT} con lo strumento ${MAIL_TOOL}; se l'invio riesce, scrivi come ultima riga: MAIL_INVIATA
Se una fonte non risponde: NON ESEGUITO con il motivo. Non inventare risultati. Non modificare configurazioni. Non scrivere ad altri indirizzi."
claude -p "$PROMPT" --permission-mode acceptEdits --allowedTools "${TOOLS[@]}" >"$LOG" 2>&1
echo "exit claude: $?" >>"$LOG"

# 3) Se la mail non è partita, prova a mandare almeno un avviso di errore
if ! grep -q "MAIL_INVIATA" "$LOG"; then
  claude -p "Il controllo ${TIPO} del ${DATA} non è andato a buon fine. Leggi ${LOG} (e ${OUT} se esiste) e invia con ${MAIL_TOOL} a ${RCPT} una mail con oggetto '[Sicurezza] ${TIPO} ${DATA} - ERRORE ESECUZIONE' che spiega in breve cosa è fallito. Nessun altro destinatario." \
    --allowedTools "Read" ${MCP_TOOLS:-} >>"$LOG" 2>&1 || echo "invio mail di errore fallito" >>"$LOG"
fi
