# MyMacPilot

`MyMacPilot` is a headless macOS agent that keeps a Parallels Windows 11 VM's
Light/Dark theme in sync with macOS.

## Install

```sh
./scripts/install.sh
```

Configuration is stored at
`~/Library/Application Support/MyMacPilot/config.json`, and logs are written to
`~/Library/Logs/MyMacPilot/MyMacPilot.log`.

## Update and uninstall

```sh
./scripts/update.sh
./scripts/uninstall.sh
./scripts/uninstall.sh --purge
```

The default uninstall keeps configuration and logs. `--purge` removes them.
