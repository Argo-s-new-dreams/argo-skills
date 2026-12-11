# Runbook controlli di sicurezza — <nome infrastruttura>
Versione 1.0 — <data>. Letto a ogni esecuzione: per cambiare i controlli si modifica questo file.

## Perimetro
| Gruppo | Asset | Note |
|---|---|---|
| Domini e posta | <dominio1>, <dominio2> | provider DNS, provider posta |
| Siti / CMS | <sito> | hosting, connettore disponibile |
| Rete / VPN | <tailnet o VPN> | |
| Dispositivi | <nome> (OS, ruolo, IP LAN, IP VPN) | |
| Fuori perimetro | <...> | perché |

## Scelte note (NON segnalare come anomalie)
- es. DMARC p=none fino al <data>, poi quarantine.

## Stato atteso per dispositivo
- <server>: firewall attivo, deny in; porte ammesse ...; SSH solo chiave; utenti con shell ...
- <PC Windows>: BitLocker On (TPM+recovery), Defender RTP/Tamper on, firewall 3 profili, RDP NLA, SMB1 off ...
- <Mac>: FileVault On, firewall + stealth, Gatekeeper/SIP, condivisioni off ...
- <tablet/IoT>: IP fisso (prenotazione DHCP sul MAC del dispositivo, MAC casuale off), solo LAN ...

## Controlli
Giornaliero (<giorni e ora>): G1-G8, D1-D8. Settimanale (<giorno e ora>): tutti + S1-S12, DS1-DS6.
(Tabelle complete: references/catalogo-controlli.md)

## Formato di ogni rilievo
1. Cosa e perché (1-2 righe, gravità, norma).
2. Come risolverlo a mano: passi numerati, URL/menu esatti, comando esatto, come verificare.
3. Prompt pronto da incollare in una chat con l'assistente (asset, evidenza, data, cosa fare, "chiedimi conferma prima di modificare").

## Mail
- Giornaliera: oggetto `[Sicurezza] Giornaliero <data> — <VERDE|GIALLO|ROSSO>`; se verde max 15 righe.
- Settimanale: oggetto `[Sicurezza] Report settimanale <data> — voto <A-F>`; sintesi + voto con trend, voti per asset, tabella controlli, cosa è cambiato, azioni aperte in priorità, controlli non eseguiti, norme usate.

## Regole
- Solo lettura durante i run automatici. Correzioni solo con l'ok del proprietario.
- Mai segreti nei report. Fonte irraggiungibile = NON ESEGUITO (motivo). Mai inventare.
- Baseline in baseline.json, una riga per run in storico.md.
