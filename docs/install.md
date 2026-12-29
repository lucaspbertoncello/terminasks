# Installing terminasks

The installers of the three systems are in [the latest version](https://github.com/lucaspbertoncello/terminasks/releases/latest). None of them is signed with a paid certificate, so Windows and macOS warn the first time.

## Windows

For Windows 10 or 11, on 64-bit Intel or AMD. Open the installer, `terminasks-<version>-windows-x64-setup.exe`. It is not signed, so the first time Windows covers it with a blue screen: click `Mais informações` and then `Executar assim mesmo`. Where Smart App Control is on, Windows 11 blocks an app that is not signed, with no exception for a single app.

## Linux

The package is for Ubuntu 24.04 or newer, on 64-bit Intel or AMD. In the folder where it was saved:

```
sudo apt install ./terminasks-<version>-linux-amd64.deb
```

## macOS

For macOS 13 or newer. Open the image, `terminasks-<version>-macos-universal.dmg`, and drag the app onto `Applications`. It is not signed by a developer that Apple knows, so the first time macOS refuses to open it. Close that warning with `OK`, never with the button that moves the app to the trash. Then, within an hour:

1. Open the Apple menu, `Ajustes do Sistema`, `Privacidade e Segurança`, and go down to `Segurança`.
2. Click `Abrir`, and then `Abrir Mesmo Assim`.
3. Type the password of the computer and click `OK`.

## New versions

The app tells when there is a new version, and its button downloads the installer in the browser. Install it over the one before, in the same way: the data stay.

## Uninstalling

| System | How |
| --- | --- |
| Windows | In the list of apps, in the settings of Windows |
| Linux | `sudo apt remove terminasks` |
| macOS | Move the app to the trash |

[The data](data.md) stay in their folder. For whoever keeps copies in an S3 bucket, the key stays in the password vault of the system: to take it away, press `esquecer` in the panel that `:copia` opens, before uninstalling.

## Builds for tests

Each run of the checks keeps its installers, as `terminasks-installer-windows`, `terminasks-installer-linux` and `terminasks-installer-macos`, at the foot of its page on GitHub, for whoever is signed in. The build for tests is another app: it has a name and [data](data.md) of its own, and stays beside the published one. On Linux its package is `terminasks-teste`.
