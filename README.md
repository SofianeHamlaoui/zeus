<p align="center"><img src="logo.svg" width="140" alt="ZeuSecrets"></p>
<h1 align="center">zeus</h1>
<p align="center">Your <code>.env</code> holds names. Your iPhone holds the key.</p>

The command of ZeuSecrets, for machines that get their secrets from a ZeuSecrets vault. It needs a vault that already runs.

## Install or update

```sh
curl -fsSL https://raw.githubusercontent.com/SofianeHamlaoui/zeus/main/install.sh | sh
```

Linux (Intel/AMD, ARM) and macOS. On Windows, use it in WSL. It goes to `~/.local/bin`, or to `/usr/local/bin` for root.
Each [release](https://github.com/SofianeHamlaoui/zeus/releases) has the same files with their checksums.

## Use

```sh
zeus pair https://your-vault.example.com --name laptop    # once, then scan the code
zeus set project/NAME                                     # type a value, hidden
zeus import -p project --write .env API_KEY DB_PASSWORD   # or move them out of a .env
zeus scan ~/projects                                      # find every .env and move its secrets (preview; --write applies)
zeus run -f .env -- npm start                             # your phone asks, the app starts
```

`import --write` leaves `API_KEY=zeus:project/API_KEY` in the file. No command shows a value again, so keep a copy elsewhere
until the app has started once.

The machine's own key is encrypted: by your keyring on a PC (macOS Keychain, GNOME, KDE), or by the TPM on a Linux server. `zeus status`
shows which, and `zeus protect keyring|tpm|file` changes it.
