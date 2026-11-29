# Passo 1: prova di fattibilità

> **Nota:** questo documento descrive il primo approccio, basato su Waydroid, poi abbandonato.
> Ditto ora usa un fork di Android Translation Layer: vedi [engine/UPSTREAM.md](../engine/UPSTREAM.md).

Stato: analisi fatta a tavolino, da confermare con una prova su un vero PC con Linux Mint.

## In breve

Si può fare. Tutti i pezzi tecnici esistono già e sono open source. Quello che manca oggi,
e che Ditto vuole offrire, è un'esperienza semplice: doppio click su un file `.apk` e l'app
compare nel menu di Mint, con microG già configurato, senza usare il terminale.

## Come funziona sotto

| Pezzo | Cosa fa | Scelta per Ditto |
|---|---|---|
| Motore | Fa girare Android dentro un "contenitore" isolato che usa il kernel di Linux, quindi senza la lentezza di una macchina virtuale | Waydroid (GPL-3.0) |
| Sistema Android | L'Android vero e proprio che gira nel contenitore | Immagine LineageOS "vanilla" di Waydroid, senza app Google |
| Servizi Google | Login, notifiche push, posizione | microG, sostituto open source dei Play Services |
| Finestra | Mostra le app sullo schermo | Wayland diretto, oppure compositor annidato (`cage`) su X11 |
| Traduzione ARM | Fa partire su PC Intel/AMD le app scritte solo per telefoni | `libndk` o `libhoudini` |

## Perché non un motore nuovo da zero

Far girare Android su Linux richiede anni di lavoro di un gruppo di specialisti (kernel,
grafica, audio, sicurezza). Waydroid lo fa già bene ed è mantenuto. Ditto lo usa come motore
e mette il suo valore in quello che Waydroid non fa: installazione, doppio click, microG pronto,
integrazione con il menu.

## I punti delicati su Linux Mint

1. **Mint usa X11, Waydroid vuole Wayland.** Cinnamon parte in X11 (la sessione Wayland è
   ancora sperimentale). Soluzione: Ditto apre Android dentro una finestra gestita da `cage`,
   un piccolo compositor Wayland che gira dentro X11. Effetto collaterale: le app Android
   stanno tutte nella stessa finestra invece di avere ognuna la sua. Da verificare quanto è
   comodo e se `weston` va meglio.
2. **Binder.** Android ha bisogno di una funzione del kernel chiamata binder. I kernel di
   Ubuntu, usati da Mint, la includono nel pacchetto `linux-modules-extra`, che di solito è
   già installato. Lo script di verifica lo controlla.
3. **Schede NVIDIA.** Con il driver proprietario NVIDIA l'accelerazione grafica non funziona
   e Android ripiega sul processore: funziona, ma più lento. Con Intel e AMD nessun problema.
4. **microG.** Perché le app credano di parlare con i veri servizi Google, il sistema deve
   permettere a microG di "presentarsi" al loro posto (signature spoofing). Va verificato che
   l'immagine LineageOS attuale di Waydroid lo consenta senza modifiche; in caso contrario
   Ditto dovrà distribuire un'immagine propria già sistemata.
5. **Permessi di amministratore.** Il motore richiede un servizio di sistema. L'installazione
   del pacchetto `.deb` chiederà la password una volta sola; il doppio click sugli `.apk` no.

## Cosa non funzionerà

- App bancarie, Google Wallet e alcuni giochi che controllano l'integrità del dispositivo
  (Play Integrity). Nessun progetto di questo tipo riesce a superarla in modo affidabile.
- App a pagamento comprate sul Play Store, perché microG non gestisce le licenze.
- Su alcune app, funzioni che richiedono hardware da telefono (NFC, sensori, SIM).

## Cosa resta da provare su un vero Mint

Queste prove non si possono fare nel cloud, perché serve un kernel con binder e uno schermo:

- [ ] `bash scripts/ditto-check.sh` non segnala problemi
- [ ] Waydroid si installa e si avvia su Mint 22 dentro `cage`
- [ ] Un `.apk` semplice (per esempio F-Droid) si installa e si apre
- [ ] microG si installa, il "self-check" è tutto verde, il login Google funziona
- [ ] Un'app con notifiche push le riceve
- [ ] Un'app solo ARM parte grazie alla traduzione

## Prossimo passo

Passo 2: il doppio click. Un programma `ditto` che si registra come gestore dei file `.apk`,
avvia il motore se serve, installa l'app e crea la voce nel menu.
