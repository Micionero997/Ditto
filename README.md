# Ditto

Installa le app Android su Linux con un doppio click sul file `.apk`, con i servizi Google
forniti da microG in un ambiente isolato dal resto del sistema.

**Stato: prima versione di prova. Funziona il doppio click, microG non è ancora incluso.**

## Obiettivo

- Doppio click su un `.apk` e l'app si installa e compare nel menu
- microG già configurato: login Google, notifiche push, posizione
- Android gira in un contenitore separato dai tuoi file
- Pacchetto `.deb` per Linux Mint, Ubuntu e Debian

## Piano

1. Prova di fattibilità: [docs/fattibilita.md](docs/fattibilita.md)
2. Doppio click sui file `.apk` e icone nel menu
3. microG preconfigurato
4. Pacchetto `.deb` e pagina di download

## Installazione (versione di prova)

```bash
sudo apt install -y git
git clone https://github.com/Micionero997/Ditto.git
cd Ditto
sudo bash install.sh
```

L'installatore scarica il motore Android (circa 1 GB) e associa i file `.apk` a Ditto.
Poi basta un doppio click su un file `.apk`. La prima volta Android impiega circa un minuto
ad accendersi. Se qualcosa va storto, i dettagli sono in `~/.local/state/ditto/ditto.log`.

## Controlla se il tuo PC è compatibile

```bash
bash scripts/ditto-check.sh
```

Lo script legge soltanto, non modifica nulla.

## Licenza

GPL-3.0. Ditto usa [Waydroid](https://waydro.id) come motore e [microG](https://microg.org)
per i servizi Google.
