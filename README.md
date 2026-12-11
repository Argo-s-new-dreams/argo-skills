# argo-skills

Skill riusabili della famiglia **Argo**, pensate per funzionare sia in **Claude** sia in **Microsoft 365 Copilot**: lo stesso `SKILL.md`, due ecosistemi.

Nascono da lavori veri, fatti a quattro mani da Luca Borio e Phil Larson (il suo alter ego digitale), poi ripuliti da ogni dato personale e resi generici. La storia sta sul blog: [argosnewdreams.blog](https://argosnewdreams.blog/progetti/).

## Le skill

| Skill | Cosa fa | Agente Copilot |
|---|---|---|
| [`audit-sicurezza-infrastruttura`](skills/audit-sicurezza-infrastruttura/) | Analizza la sicurezza di una piccola infrastruttura (domini, posta, siti, VPN, PC, server, tablet), consiglia i fix in ordine di priorità e imposta controlli giornalieri e settimanali via mail | [Guardiano IT](copilot/guardiano-it/) |

## Scaricare

I pacchetti pronti stanno nell'[ultima release](../../releases/latest):

| File | Per cosa |
|---|---|
| `audit-sicurezza-infrastruttura-skill.zip` | **Claude**: la skill completa in una cartella, da caricare così com'è |
| `audit-sicurezza-infrastruttura-copilot-studio.zip` | **Copilot Studio**: la stessa skill con `SKILL.md` alla radice e lo script Windows solo come `.ps1.txt` |
| `guardiano-it-copilot.zip` | **Agente dichiarativo** per Microsoft 365 Copilot: manifest v1.9, istruzioni, skill e guida |

## Usarle

**In Claude.** Carica lo zip della skill tra le tue skill, poi scrivi per esempio «fammi un audit di sicurezza della mia rete». Claude la attiva da solo quando la richiesta è in tema.

**In Microsoft 365 Copilot.** Tre strade, descritte in [`copilot/guardiano-it/LEGGIMI.md`](copilot/guardiano-it/LEGGIMI.md): Copilot Studio, agente dichiarativo con Microsoft 365 Agents Toolkit, oppure agente più mini server per i controlli pianificati. Riferimenti Microsoft:

- [Declarative agent schema 1.9](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/declarative-agent-manifest-1.9) (proprietà `agent_skills`)
- [Add skills to a declarative agent created with Microsoft 365 Agents Toolkit](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/build-declarative-agents-add-custom-skills)
- [Add and manage an uploaded skill in Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/skills-add-existing)

## Prima di lanciare uno script

Gli script di audit sono **in sola lettura** e non stampano segreti. Leggili comunque prima di eseguirli: è una buona abitudine con qualsiasi script scaricato da Internet, compresi questi. Le correzioni le propone l'assistente, le decidi tu.

Indirizzi e nomi negli esempi sono segnaposto (`192.0.2.x`, `esempio.it`, `<dominio>`): vanno sostituiti con i tuoi. **Runbook, baseline e storico compilati con i tuoi dati non vanno mai pubblicati.**

## Struttura della repo

```
skills/<nome-skill>/        SKILL.md, scripts/, references/   (fonte unica)
copilot/<nome-agente>/      manifest e istruzioni dell'agente Copilot
tools/build.sh              genera i pacchetti in dist/
VERSION                     numero di versione: quando cambia, parte la release
.github/workflows/          verifica la build e pubblica la release
```

Per costruire i pacchetti in locale: `bash tools/build.sh` (servono `zip` e `bash`).

## Licenza e responsabilità

[MIT](LICENSE). Il materiale è fornito così com'è, senza garanzie: è un aiuto al controllo, non sostituisce una valutazione professionale della sicurezza. Segnalazioni: vedi [SECURITY.md](SECURITY.md).
