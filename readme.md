# dotfiles

:information_desk_person:

```bash
# install everything
$ make
```

`make` runs three phases in order.

1. `bootstrap` installs Homebrew, then `gnupg`, `gh` and `proton-pass-cli`, then
   pulls the GPG signing keys and the GitHub SSH key out of Proton Pass
1. `apps` installs the full Brewfile and the mise runtimes
1. `configure` symlinks the dotfiles and applies the macOS settings

The order is load bearing. Nothing runs without Homebrew, `proton-pass-cli` has
to exist before the keys can be read, and the signing keys have to reach the
keyring before `generate_git_config.sh` writes the git identities. Bootstrap
installs only the three formulae it needs, so importing a key does not wait on
casks and App Store downloads.

## on a new machine

`make` stops and prints the command when it needs one of these.

1. `pass-cli login`, before `make`, so bootstrap can read the vault
1. `gh auth login`, for pull requests and repo clones
1. `exec zsh -l` afterwards, to pick up the new shell config

## manual steps

1. Import Raycast settings
1. Install Zed CLI into PATH
1. Turn off all menu bar items in Settings -> Menu Bar -> Allow in the Menu Bar

## agent setup

`make configure` runs `./configure_agents.sh`, which installs Ponytail for
Claude Code and Codex. Ponytail starts in `full` mode by default. On a new
Codex install, review and trust the Ponytail hooks in `/hooks`. Check that the
session-start and prompt-submit hooks are also enabled there, because a trusted
hook can still be disabled. Then start a new session.

Codex stores hook state in `~/.codex/config.toml`, which this repository does
not manage, so repeat this check on each machine.

The script also links the [Clarity writing skill](https://github.com/addyosmani/clarity/tree/e27ceeff60368cf6966b4ea00a5b9b36418ee9a0)
into Claude Code and Codex. The linked revision is stored in
`configuration/agents/skills/clarity`.
