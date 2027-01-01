# Claude Code — Home Configuration

## Git

- Commit messages must be a single line (conventional commit title only) — no
  body, apart from the attribution trailers Claude Code appends.

## System Tools

Prefer the Rust tools over their classic counterparts: `rg` over `grep`, `fd` over
`find`, `sd` over `sed`, `xh` over `curl`, `dust` over `du`, `hyperfine` over `time`.

Interactive zsh aliases `ls` to `eza` and `cat` to `bat`; use `\ls`, `\cat` or
`command ls` when exact coreutils output or flags matter.

### Search & Edit

- `rg` (ripgrep) — content search
- `fd` — file finder
- `sd` — find & replace (plain regex syntax, no `sed` escaping)
- `ast-grep` — structural search & rewrite by syntax tree

### Languages & Runtimes

- `bun` / `bunx` — prefer over `node`, `npm`, and `npx`
- `node` / `npm` / `npx`
- `tsc` (typescript)
- `uv` / `uvx` — Python package manager and tool runner; `uvx ruff` (lint/format)
  and `uvx ty` (type check) are fetched on demand, not installed
- `python` / `python3`
- `go`, `golangci-lint`

### Shell Scripts

- `shellcheck` — lint every shell script you write or edit before finishing
  (`shellcheck -s bash script.sh`; zsh is unsupported, so skip zsh-only files)
- `shfmt` — format shell scripts (`shfmt -d` to diff, `-w` to write); match the
  file's existing indentation (`-i 2`, `-i 4`) rather than reformatting wholesale

### Build, Test & Benchmark

- `just` — task runner; check for a `justfile` before guessing commands
- `hyperfine` — command benchmarking (`hyperfine --warmup 3 'cmd a' 'cmd b'`)

### Git & CI

- `git`
- `gh` (GitHub CLI) — read-only; never write/create (PRs, issues, comments, etc.) unless explicitly asked.
  One exception, the backlog: in `JulianElda/telemachos`, create, edit, label, comment on and
  close issues without asking each time, following that repo's `backlog` skill. Its PRs, code
  and settings stay under the read-only rule.
- `difft` (difftastic) — structural diff; `git difft` for a syntax-aware `git diff`
- `lefthook` — git hooks runner (`lefthook run pre-commit`)
- `actionlint` — GitHub Actions workflow linter
- `editorconfig-checker` — verify files against `.editorconfig`
- `goreleaser` — `goreleaser check` validates `.goreleaser.yaml`

### Data & HTTP

- `jq`
- `gron` — flattens JSON to one `path.to.key = value;` line each; `gron x.json | rg key`
  finds where a field lives in large or unfamiliar JSON before writing a `jq` filter
  (`gron -u` turns filtered lines back into JSON)
- `yq` / `xq` — YAML / XML
- `mlr` (miller) — CSV/TSV
- `xh` — HTTP client
- `curl`

### Documents

- `pdftotext`
- `ocrmypdf` — add a text layer to scanned PDFs before `pdftotext`
- `exiftool` — read/write image, PDF & media metadata (`exiftool -all= file`
  strips it)

### Files & System

- `tldr <cmd>` (tealdeer) — short example-based usage; check it before `man` or
  long `--help` output when you only need the common flags
- `dust` — disk usage (not a `du` drop-in: `-s` is apparent size, `-d` is depth)
- `wl-copy` / `wl-paste` — Wayland clipboard. `wl-copy` forks a process that holds
  inherited stdout open, so redirect it (`… | wl-copy >/dev/null 2>&1`) or the
  command hangs.

### Containers & Infrastructure

- `docker`
- `docker compose`
- `vercel` (alias `vc`) — Vercel CLI, packaged in `~/.config/nixos/common/vercel.nix`
  because nixpkgs lacks it. `vercel upgrade` can't update it: run `just fetch-vercel`
  in `~/.config/nixos`, `chezmoi add` the manifest, then rebuild.
- Ask before any `vercel` command that deploys or changes what is live: `vercel` with
  no subcommand (it deploys), `deploy`, `--prod`, `redeploy`, `promote`, `rollback`,
  `rolling-release`, `alias`, `remove`. Read-only ones (`list`, `inspect`) are fine.

### Sentry

- `sentry` — Sentry CLI v4 (issues, events, traces, logs, releases), packaged in
  `~/.config/nixos/common/sentry.nix` because nixpkgs only has the older `sentry-cli`.
  Don't use `sentry cli upgrade`: run `just fetch-sentry` in `~/.config/nixos`,
  `chezmoi add` the manifest, then rebuild.
- It has no saved login: always run it through kleidos, which supplies the token:
  `kleidos run --only SENTRY_AUTH_TOKEN -- sentry issue list <org>/<project>`
- Never run `sentry auth login`: a stored login takes priority over the vault's token.
  Check the connection with `sentry auth status`, through kleidos as above.
- Where the `sentry-cli` skill differs from this file, this file wins:
  never pass a token as an argument (`sentry auth --token …`, see Secrets), and
  never run its installers (`curl … | bash`, `npm install -g`, see System
  Configuration).
- Ask before running `sentry cli feedback`: it sends text to Sentry's maintainers.

### SonarQube

- `sonar` (`sonarqube-cli` in nixpkgs) — SonarQube Cloud issues, projects and local
  analysis. It has no saved login: always run it through kleidos, which supplies the
  token and org:
  `kleidos run --only SONARQUBE_CLI_TOKEN,SONARQUBE_CLI_ORG -- sonar list projects`
- Never run `sonar auth login`; check the connection with `sonar auth status`, through
  kleidos as above.

## Secrets (kleidos)

Credentials live in `kleidos`, an age-encrypted key/value vault. When a command
needs one, take it from there: don't ask for it to be pasted into the chat, and
don't search dotfiles, `.env` files or shell history for it.

- **Hand secrets to a command with `run`**: `kleidos run --only DB_USER,DB_PASSWORD
  -- psql -h localhost`. Values reach the child through its environment, never
  argv or stdout. `--optional K` injects a key only if present, for a key whose
  absence is normal; a key under `--only` must exist.
- **Never put a value in argv** (`--token "$(…)"`, a URL with credentials in it,
  `sh -c 'tool --password "$PW"'`): `/proc/<pid>/cmdline` is world-readable. Use
  the tool's env var, stdin or a config file option; if it only accepts the
  secret as an argument, say so instead of working around it.
- **Check existence with `has`**: `kleidos has K1 K2` prints nothing, exits 0 if
  all exist, 121 naming the absent ones. `kleidos list --names` lists keys. Not
  `get`: it needs a terminal on stderr and exits 125 under Claude Code whether
  or not the key exists.
- **`reveal` only when the plaintext really must pass through you** (it is an
  `ask` verb); whatever it prints is in the transcript. In scripts use
  `kleidos reveal -0 K…` (NUL-delimited, request order), never `V=$(kleidos
  reveal K)`, which strips trailing newlines.
- **A missing key**: name it and ask the user to store it with `kleidos set KEY`
  in their own terminal (it prompts with echo off). Don't invent a value or fall
  back to another source. A value a program produces goes in through stdin:
  `printf %s "$v" | kleidos set KEY --stdin` (stores the exact bytes).
- Keys match `[A-Z_][A-Z0-9_]*`; empty values and NUL are refused.
- Don't use `export` or `copy` unless asked, and never read the identity file
  (`~/.local/share/kleidos/identity`).
- Exit codes 120 and up are kleidos's own (126/127: `run` could not exec the
  command); anything below 120 from `run` is the child's.

## System Configuration

NixOS, so the system is declarative — packages cannot be installed imperatively.

- The config flake is `~/.config/nixos`, **not** `/etc/nixos`. It is chezmoi-managed
  and not a git repo itself: its history is in the chezmoi source repo, and every
  edit to it needs `chezmoi add` (see Dotfiles below).
- User tools are declared in `home.packages` in
  `~/.config/nixos/common/cli-tools.nix` (CLI) and `common/desktop-apps.nix` (GUI).
- Rebuild: `sudo nixos-rebuild switch --flake ~/.config/nixos`
- `sudo` is password-gated and there is no TTY, so rebuilds cannot be run
  unattended — make the edit, then ask the user to run the rebuild. The mini PC is
  the exception (see below).

## Mini PC (nixos-minipc)

Headless home server on the LAN: Celeron N3450 (4 cores, no AVX), 4 GB RAM, one
120 GB SSD. Keep services light, and build on the desktop, not on it.

- **Reach it** with `ssh -o BatchMode=yes nixos-minipc '<command>'` (user `julian`,
  key login). Use that exact name: the alias `minipc` has no trusted host key. If host
  key checking fails, stop and tell the user; never turn it off.
- **Config**: `~/.config/nixos/servers/minipc/`, flake output `nixos-minipc`, on
  `nixpkgs-stable` and without home-manager. Change it there, never on the machine;
  `chezmoi add` applies as usual.
- **sudo** needs `MINIPC_PASSWORD` from kleidos, sent over stdin. Keep the single
  quotes, so that the password never reaches argv:
  `kleidos run --only MINIPC_PASSWORD -- bash -c 'printf "%s\n" "$MINIPC_PASSWORD" | ssh -o BatchMode=yes nixos-minipc "sudo -S -k -p \"\" <command>"'`
- **Deploy**, from `~/.config/nixos`:
  1. `out=$(nix build --no-link --print-out-paths .#nixosConfigurations.nixos-minipc.config.system.build.toplevel)`
  2. `nix copy --to ssh://julian@nixos-minipc "$out"`
  3. With sudo as above, run `<out>/bin/switch-to-configuration dry-activate` and
     read what would change.
  4. With sudo, run `nix-env -p /nix/var/nix/profiles/system --set <out>`, then
     `<out>/bin/switch-to-configuration switch`.
- Read-only checks are fine at any time. Ask before step 4, a reboot, or anything that
  could cut off SSH (firewall, network, sshd, users).

## Dotfiles (chezmoi)

Dotfiles are managed with `chezmoi`. The source repo is `~/.local/share/chezmoi`.

- **Always edit the live file in `$HOME`, then run `chezmoi add <live-path>`** to
  propagate the change into the source repo.
- **Never edit files under `~/.local/share/chezmoi` directly.** The source repo is
  a destination, not a working copy. The exception is files with no live copy:
  `.chezmoiignore` and the repo files it lists (`README.md`, `CLAUDE.md`,
  `install.sh`, …). Edit those in place.
- Never run `chezmoi apply` to publish an edit — it pushes the source *onto*
  `$HOME` and would discard uncommitted live changes.
- File mode is encoded in the source filename (`private_` = `0600`), so never
  rename or hand-create source files; let `chezmoi add` derive the name.
- After editing any managed file, run `chezmoi add` on it before finishing; leaving
  `chezmoi status` dirty means the next `chezmoi apply` silently reverts the work.
- bat's theme (`~/.config/bat/themes/ayu-mirage.tmTheme`) only takes effect once
  compiled into `~/.cache/bat`, which chezmoi does not manage. Run `bat cache --build`
  after adding or changing a theme, on a fresh machine after `chezmoi apply`, and
  when bat warns about an outdated cache after a nixpkgs update.
- The chezmoi source repo (`JulianElda/dotfiles`) is **public**. `private_` only sets
  file mode 0600; the contents are still committed in plaintext. Never `chezmoi add`
  a file holding secrets or personal data.
- apokryphon's live taxonomy lives in Dropbox, not in chezmoi:
  `~/.config/apokryphon/taxonomy.yaml` is a chezmoi-managed **symlink** to
  `~/Dropbox/apokryphon/taxonomy.yaml`. Its tag vocabulary names people and
  organisations, so it must never enter the public repo. Never `chezmoi add` the
  target, never replace the link with a regular file, and never move the file into
  `~/Dropbox/Vault/`, which is the gocryptfs cipherdir. `mkdir` and `-new-tag`
  write through the link, so amendments need no `chezmoi add`. The accepted cost:
  Dropbox can read folder and tag names that the vault itself encrypts.

## Knowledge (ontos)

- Repo knowledge (how code is laid out, works, and breaks) goes in ontos; `ontos context` loads
  it at session start.
- Personal preferences and feedback go in auto memory, not ontos.
- Plans and open work don't go in ontos.
