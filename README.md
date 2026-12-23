# dev-workstation

Bootstrap for a DevOps workstation (Ubuntu, e.g. AWS WorkSpaces): zsh + oh-my-zsh + Powerlevel10k, MesloLGS Nerd Font, Homebrew on Linux and the DevOps toolset.

## Install

```bash
git clone https://github.com/yoplait/dev-workstation.git
cd dev-workstation && ./install.sh
```

Or tell Kiro: *"Clone https://github.com/yoplait/dev-workstation and run install.sh, then verify the tools."*

## What it does
- apt prerequisites, Homebrew (system install with sudo, else `~/.linuxbrew`)
- every formula in `packages.txt` (edit to add or remove tools; failures don't stop the run)
- OpenTofu (`tofu`) with `~/.local/bin/terraform` symlinked to it
- oh-my-zsh, powerlevel10k, autosuggestions, syntax-highlighting; `dotfiles/` symlinked into `$HOME` (old files saved as `.bak`)
- MesloLGS NF fonts in `~/.local/share/fonts`; set it as your terminal font
- brew zsh as login shell, or `exec zsh` from `~/.bashrc` if `chsh` is not allowed

Machine-specific shell config goes in `~/.zshrc.local`.

## Verify the installation

Open a new terminal so the shell loads the installed configuration. Choose
`MesloLGS NF` in your terminal settings, then run:

```bash
zsh --version
brew --version
tofu version
terraform version
kubectl version --client
```

The `terraform` command should report OpenTofu. If a tool is missing, check
the installer output for a `Failed packages:` line.

## Ubuntu 14.04 caveat
14.04 is end of life and below Homebrew's supported baseline (old glibc, git, curl, zsh 5.0). Expect some formulae to compile from source or fail. The script reports failures at the end. If you can, use a 20.04+ WorkSpaces bundle.

## Releases

See the [changelog](CHANGELOG.md), [GitHub releases](https://github.com/yoplait/dev-workstation/releases), and [release guide](RELEASING.md).
