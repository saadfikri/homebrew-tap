# Homebrew Tap for rattle-mac

Run [Rattle](https://github.com/anthropics/rattle) on macOS Apple Silicon.

## Requirements

- macOS on Apple Silicon (M1 and later)
- [Homebrew](https://brew.sh)
- Xcode Command Line Tools (`xcode-select --install`)

## Install

```bash
brew install saadfikri/tap/rattle-mac
```

## Verify

```bash
rattle-mac doctor
```

## Usage

```bash
rattle-mac build hello.rt -o hello
rattle-mac run hello.rt
```

## Update

```bash
brew upgrade saadfikri/tap/rattle-mac
```

## Uninstall

```bash
brew uninstall rattle-mac
brew untap saadfikri/tap
```

## Troubleshooting

If `brew install` fails:

```bash
brew update
brew install saadfikri/tap/rattle-mac --verbose --debug
```

If you have an existing rattle-mac installation via `install.sh` at `~/.rattle-mac/`, it will not conflict. The Homebrew version installs to a separate prefix and sets `RATTLE_MAC_HOME` automatically.

## More info

- [rattle-mac](https://github.com/saadfikri/rattle-mac)
- [VS Code extension](https://marketplace.visualstudio.com/items?itemName=saadfikri.rattle-mac)

## License

Apache-2.0
