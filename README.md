# Felucca

A glass desktop session for Ubuntu 24.04 (KDE Plasma 5.27), on amd64 and arm64.
It has its own layout, window buttons on the left, a Control Centre, lock screen,
login screen theme, wallpapers and a welcome app.

## Install

```sh
sudo wget -qO /usr/share/keyrings/felucca-archive-keyring.gpg https://xorexyt.github.io/felucca/felucca-archive-keyring.gpg
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/felucca-archive-keyring.gpg] https://xorexyt.github.io/felucca ./" | sudo tee /etc/apt/sources.list.d/felucca.list
sudo apt update
sudo apt install felucca
```

Log out, choose **Felucca** on the login screen, and log in.

The Felucca login screen is optional and needs SDDM: `sudo felucca-login-screen on`
(`off` to undo).

## Notes

* Tested on amd64. On arm64 it has not been installed yet.
* Plasma 6 is not supported.
* Felucca removes the system tray, so app indicator icons do not appear.

## Install one file, without adding the repository

Ubuntu 24.04. You will not get updates this way.

```sh
wget https://github.com/XorexYT/felucca/releases/download/v0.9.2/felucca_0.9.2_all.deb
sudo apt install ./felucca_0.9.2_all.deb
```

## Build

On Ubuntu 24.04 with Plasma 5.27: `sh src/build-deb.sh`, then
`sh src/make-repo.sh felucca_*_all.deb repo <gpg-key-id>`.

## Licence

GPL-2.0-or-later. Wallpapers are CC BY-SA 4.0. The package includes files from KDE
Plasma (GPL); see `src/copyright`.
