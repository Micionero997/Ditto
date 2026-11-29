# Motore di Ditto: fork di Android Translation Layer

Ditto usa come motore un fork interno di [Android Translation Layer](https://gitlab.com/android_translation_layer/android_translation_layer)
(ATL), licenza GPL-3.0. ATL fa girare le app Android come normali programmi Linux, senza
contenitore e senza un sistema Android acceso.

| Cartella | Progetto originale | Commit di partenza | Data |
|---|---|---|---|
| `engine/atl` | android_translation_layer | `b87f0455fda749b8138eba52dee45e0105861656` | 2026-11-24 |
| `engine/bionic` | bionic_translation | `6253dec7f24a57a94039a088cb436d880e92e3be` | 2026-09-27 |
| scaricato da `build.sh` | art_standalone | `381138f574985b593eaaa64ad5660cfc4040d4b4` | 2026-11-25 |

`art_standalone` (la macchina virtuale che esegue il codice delle app) è molto grande e per ora
non lo modifichiamo, quindi non è copiato qui: `build.sh` lo scarica a quel commit preciso.
Se servirà cambiarlo, lo porteremo dentro il repository.

Le modifiche di Ditto rispetto all'originale vanno elencate qui sotto, così resta possibile
riallinearsi agli aggiornamenti di ATL.

## Modifiche di Ditto

- `patches/art/0001-liblog-build-with-gcc-13.patch`: corregge `fake_log_device.c` di art_standalone, che usa sintassi C troppo recente per gcc 13 (il compilatore di Mint 22 / Ubuntu 24.04).
- `build.sh` compila libunwind 1.8.1, perché Mint 22 fornisce la 1.6 e bionic_translation richiede almeno la 1.8.
- Il codice in `engine/atl` e `engine/bionic` non è stato ancora modificato.
