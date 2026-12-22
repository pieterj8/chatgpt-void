# ChatGPT for Void Linux

[Install](#install) · [Update or remove](#manage-the-app) · [How verification works](#verification-and-troubleshooting) · [Report a bug](https://github.com/pieterj8/chatgpt-void/issues/new)

Keep Void and runit. This unofficial Bash tool turns [OpenAI’s Linux desktop preview](https://learn.chatgpt.com/docs/linux/linux-app) into a local XBPS package. It checks OpenAI’s signature and download hashes before unpacking the app.

**Requires Void Linux on x86_64 with glibc.** Run `xbps-uhelper arch` first. The supported output is `x86_64`. The builder excludes musl and ARM. OpenAI does not officially support Void, and available features depend on its Linux build.

## Install

Allow at least 5 GiB of free space for the download, build and installation. Close ChatGPT. Clone this repository, review the script and run it as your regular user.

```sh
sudo xbps-install -S git bash gnupg curl binutils tar xz
git clone https://github.com/pieterj8/chatgpt-void.git
cd chatgpt-void
less chatgpt-void
bash chatgpt-void --check
bash chatgpt-void
```

The builder uses sudo or doas only for the final XBPS transaction. Check the package list before confirming. Launch the app with `chatgpt` or use the desktop menu.

## Manage the app

| Command | Effect |
| --- | --- |
| `chatgpt-update --check` | Compare installed and upstream versions without downloading the app |
| `chatgpt-update` | Build and install a newer version when available |
| `xbps-query chatgpt-void` | Show installed package details |
| `bash chatgpt-void --build` | Keep a local repository under `~/.cache/chatgpt-xbps/` without installing |
| `sudo xbps-remove chatgpt-void` | Remove the package and its updater |

Updates are manual. The builder does not register a permanent repository or schedule a background job. A normal `xbps-install -Su` will not fetch new ChatGPT builds. The installed updater uses the copy of the script packaged with the app. For changes to the builder itself, review the latest source and run it from the checkout. If the app version is unchanged, use `--build` and reinstall with `sudo xbps-install -f -R /path/to/printed/repo chatgpt-void`.

### Upgrading from package revision `_1`

The original updater checks OpenAI releases only. To get the desktop registration and error handling fixes, run these commands once in your existing Git checkout as your regular user.

```sh
git pull --ff-only
bash chatgpt-void --check
bash chatgpt-void
```

With the same upstream app version, XBPS should offer an upgrade from `_1` to `_2`. The update also refreshes the desktop database used for `codex://` links. If another application already handles these links, check your desktop’s preferred applications.

## Moving from the standalone installer

After a successful installation, the builder backs up the earlier standalone launcher when its command matches and no backup exists. It keeps the old files in `~/.local/opt/chatgpt-void`. To switch back, remove the XBPS package, then restore the shortcut if the backup exists.

```sh
cd ~/.local/share/applications
mv -n chatgpt-void.desktop.backup chatgpt-void.desktop
update-desktop-database .
```

## Verification and troubleshooting

The script checks OpenAI’s signed Debian repository metadata with an embedded public key and verifies the SHA-256 hashes of the index and app download. The key fingerprint is `3BFA 0E4A E8B8 CC16 A2D9 BA68 4A3B 4A56 6C46 60E4`. The builder extracts the application, icon and copyright files without running Debian maintainer scripts. XBPS installs a locally built package. This repository distributes no ChatGPT binaries and has no affiliation with OpenAI or Void Linux.

If verification fails, check your clock and retry later. Repository updates can temporarily leave mirrors out of sync. If the error persists, report the exact error and the output of `xbps-uhelper arch`. Redact personal paths, tokens and account details. Leave all signature and sandbox protections enabled.

## Test a change

Run `bash tests/check.sh` as a regular user with the prerequisites installed on Void. It fetches live metadata, exercises upgrade and downgrade decisions, simulates a database failure, and checks rejection of corrupt metadata and downloads. It also checks temporary file cleanup. For a full package test, run `bash chatgpt-void --build` and inspect the printed directory with `xbps-query -R --repository=/path/to/printed/repo -f chatgpt-void`.

## Help test desktop integration

Tried it on Void? [Open an issue](https://github.com/pieterj8/chatgpt-void/issues/new) if the launcher, updates or sign-in links behave unexpectedly. Include your desktop environment, Wayland or X11 session, and the output of `xbps-query -p pkgver chatgpt-void`. Describe what you expected and what happened. Keep sign-in URLs and private logs out of public issues.

## License

The packaging scripts, tests and documentation use the [MIT license](LICENSE). OpenAI’s software, public signing key and trademarks remain subject to their own terms.
