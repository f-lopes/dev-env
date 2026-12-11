# dev-env — Agent Instructions

Machine bootstrap repository managed with [mise](https://mise.jdx.dev/).

## Scope: `dev-env` vs `dotfiles`

- **`dev-env`** (this repo): system-level machine bootstrap — Homebrew/apt packages (`[bootstrap.packages]`), login shell (`[bootstrap.user]`), system hooks (`[bootstrap.hooks.*]`), and macOS system configuration (e.g., Spotlight exclusions in `scripts/configure-spotlight.sh`).
- **`dotfiles`**: user-level configuration under `$HOME` managed by `chezmoi` (`~/.zshrc`, `~/.config/mise/config.toml`, `~/.ssh/config`, agent skills). Do not put `sudo`-requiring system changes in `dotfiles`.

## Mise Tasks

Run from the repository root (after `mise trust .`):

| Task | Command | Purpose |
|------|---------|---------|
| `lint` | `mise run lint` | Run `shellcheck scripts/*.sh .githooks/pre-commit` and `mise bootstrap --dry-run --skip tools` (mirrors CI). |
| `spotlight-exclusions` | `mise run spotlight-exclusions` | Idempotently apply Spotlight folder exclusions on macOS (`scripts/configure-spotlight.sh`). |
| `test-vm` | `mise run test-vm` | Run the full bootstrap & idempotency E2E test in an ephemeral macOS Tart VM (`scripts/test-mise-tart.sh`). |

## Testing & CI

- **Local validation (fast)**: always run `mise run lint` after editing `.mise.toml` or any script under `scripts/` or `.githooks/`.
- **CI (`.github/workflows/ci.yml`)**: runs `shellcheck scripts/*.sh .githooks/pre-commit`, `mise bootstrap --dry-run --skip tools`, and `gitleaks` on pushes to `main` and pull requests.
- **Pre-commit hook (`.githooks/pre-commit`)**: runs `gitleaks` on staged changes (enable with `git config core.hooksPath .githooks`).
- **E2E macOS VM test (`scripts/test-mise-tart.sh`)**: requires `tart` and `sshpass`. Clones the remote repo (`origin` or `MISE_TEST_REPO`) inside an ephemeral macOS VM, runs `mise bootstrap --yes` twice, and asserts dotfiles, global tools, `crit`, login shell, and Spotlight exclusions. Push changes to `origin` before running `mise run test-vm`.
