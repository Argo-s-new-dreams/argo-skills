# Guardiano IT su Microsoft Copilot — tre modi d'uso

Questa guida accompagna il pacchetto `guardiano-it-copilot.zip` della release: lì dentro `appPackage/` contiene già la cartella `skills/`. Nella repo la skill sta in `skills/audit-sicurezza-infrastruttura/` e viene copiata nel pacchetto da `tools/build.sh`.

## A. Copilot Studio (il più rapido, senza codice)
1. copilotstudio.microsoft.com > Crea > Nuovo agente > salta la conversazione e vai su **Configura**.
2. Nome "Guardiano IT", descrizione da `appPackage/declarativeAgent.json`.
3. **Istruzioni**: incolla tutto `appPackage/instructions.md` (6,5 KB, sotto il limite di 8.000 caratteri).
4. **Conoscenze**: carica `skills/audit-sicurezza-infrastruttura/SKILL.md`, i file di `references/` e gli script (`audit-windows.ps1.txt`, `audit-linux.sh`, `audit-mac.sh`, `run-check.sh`). Così l'agente può citarli e restituirli.
5. Attiva **Ricerca Web** (per verificare versioni di norme e CVE) e, se disponibile, l'interprete di codice.
6. Prompt iniziali: copia i 6 `conversation_starters` del JSON.
7. **Controlli ricorrenti** (facoltativo): aggiungi un trigger "Recurrence" (es. ogni giorno 6:47 e il lunedì 7:37) e uno strumento "Office 365 Outlook – Invia un messaggio di posta elettronica" con destinatario fisso. Nota: un agente cloud non entra nella LAN: per i dispositivi serve comunque il raccoglitore locale (vedi B/C) che deposita i file su OneDrive/SharePoint, da aggiungere come conoscenza.
8. Pubblica su Teams e Microsoft 365 Copilot.

## B. Declarative agent con Microsoft 365 Agents Toolkit (VS Code)
1. Agents Toolkit > Create a New Agent/App > Declarative Agent > No plugin.
2. Sostituisci in `appPackage/` il `declarativeAgent.json` generato con quello di questa cartella, aggiungi `instructions.md` e la cartella `skills/` (lo schema v1.9 supporta `agent_skills`, che puntano a cartelle con `SKILL.md`: la stessa skill usata in Claude).
3. Lascia il `manifest.json` generato dal toolkit (versione dello schema corretta per il tuo tenant); controlla che `copilotAgents.declarativeAgents[0].file` punti a `declarativeAgent.json`.
4. Provision > prova in Microsoft 365 Copilot. Serve una licenza Microsoft 365 Copilot o il pay-as-you-go attivo per le capability usate.

## C. Controlli ricorrenti "da server" (consigliato per i dispositivi in casa)
Il metodo collaudato è un mini server Linux sempre acceso con `cron` + `run-check.sh` (cartella `skills/.../scripts/`): raccoglie i dati dei dispositivi in sola lettura, li fa analizzare all'AI da riga di comando e manda la mail. Con Copilot puoi tenere l'agente per la parte conversazionale (analisi, fix guidati) e il server per la parte pianificata.

## Differenze rispetto alla skill Claude
- Copilot non lancia comandi: dà il comando, l'utente lo esegue e incolla l'output (stessa regola "un passo alla volta").
- La mail in Copilot Studio parte dal connettore Outlook del tenant; in Claude da un connettore di posta o dal server.
