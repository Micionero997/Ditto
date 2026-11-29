# Ditto

Apre le app Android su Linux con un doppio click sul file `.apk`, come normali programmi:
ogni app ha la sua finestra, senza emulatore, senza contenitore e senza un sistema Android acceso.

**Stato: prima versione di prova.** Funzionano soprattutto app e giochi semplici. I servizi
Google (microG) non sono ancora supportati.

## Come funziona

Ditto usa come motore un fork interno di [Android Translation Layer](https://gitlab.com/android_translation_layer/android_translation_layer),
che è per Android quello che Wine è per Windows: traduce al volo le richieste dell'app in
richieste per Linux. Il codice del motore è in [`engine/`](engine/UPSTREAM.md).

## Installazione

Scarica il file `ditto_X.Y.Z_amd64.deb` e fai doppio click per installarlo, oppure da terminale:

```bash
sudo apt install ./ditto_0.1.0_amd64.deb
```

Funziona su Linux Mint 22 e Ubuntu 24.04 (processori Intel/AMD a 64 bit).
Poi basta un doppio click su un file `.apk`: l'app si apre e viene aggiunta al menu.

Da terminale:

```bash
ditto open app.apk       # installa e avvia
ditto list               # elenca le app installate
ditto run PACCHETTO      # avvia un'app installata
ditto remove PACCHETTO   # disinstalla
```

Se un'app non parte, i dettagli tecnici sono in `~/.local/state/ditto/`.

## Limiti attuali

- Molte app comuni non partono ancora: il motore non implementa tutte le funzioni di Android.
- Le app che contengono codice solo per processori ARM non funzionano su PC Intel/AMD.
- Niente servizi Google per ora (login, notifiche push, mappe).

## Compilare da zero

```bash
sudo bash engine/build.sh      # circa un'ora
sudo bash engine/package.sh    # crea dist/ditto_X.Y.Z_amd64.deb
```

## Licenza

GPL-3.0. Il motore deriva da Android Translation Layer (GPL-3.0).
