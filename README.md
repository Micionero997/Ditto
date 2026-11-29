# Ditto

Installa le app Android su Linux con un doppio click sul file `.apk`, con i servizi Google
forniti da microG in un ambiente isolato dal resto del sistema.

**Stato: progetto appena iniziato, non ancora utilizzabile.**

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

## Controlla se il tuo PC è compatibile

```bash
bash scripts/ditto-check.sh
```

Lo script legge soltanto, non modifica nulla.

## Licenza

GPL-3.0. Ditto usa [Waydroid](https://waydro.id) come motore e [microG](https://microg.org)
per i servizi Google.
