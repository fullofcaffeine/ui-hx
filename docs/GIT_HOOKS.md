# Git hooks and secret scan

A secret or a private key that reaches a public repository must be treated as
leaked. Two Git hooks check each change on your machine before it leaves, and CI
repeats the same checks.

| When         | What is checked                                         |
| ------------ | ------------------------------------------------------- |
| `git commit` | The staged content.                                     |
| `git push`   | Every commit that the push sends.                       |
| CI           | Every commit of the history, and the current file tree. |

Each of them runs the same two scripts:

- `tools/hooks/scan-secrets.sh` runs
  [Gitleaks](https://github.com/gitleaks/gitleaks) with the rules in
  `.gitleaks.toml`: all default rules, and one rule that refuses a home folder
  path with a real account name. Use a placeholder such as `/Users/example`. The
  output shows the rule and the file. It never shows the matched value.
- `tools/hooks/check-file-policy.mjs` refuses a file above 2 MiB, a `.env` file
  (example names such as `.env.example` are allowed), a private key file, and a
  `.gitleaksignore` file.

The hooks only check. They do not change a file or what is staged.

## Install

`pnpm install` turns on the hooks for your clone. It sets the Git setting
`core.hooksPath` to the `.githooks` folder. It does nothing in CI, and it does
not replace a `core.hooksPath` that points to another folder.

```sh
pnpm hooks:install   # turn on the hooks for this clone
pnpm hooks:status    # show the state; change nothing
```

Install Gitleaks also. The version that CI uses is in
`config/hooks/gitleaks.version`.

```sh
brew install gitleaks              # macOS
winget install Gitleaks.Gitleaks   # Windows
```

If Gitleaks is not installed, the hooks stop the commit or push and show these
commands. To turn off the hooks, run `git config --unset core.hooksPath`. CI
still runs the same checks.

## CI

The `secret-scan` job in `.github/workflows/ci.yml` downloads the pinned Gitleaks
release and verifies its SHA-256 against `config/hooks/gitleaks.sha256`. It runs
the two scripts over all commits, and then the hook tests (`pnpm test:hooks`).
The job has a read-only token and uses no secrets. This is also true for a pull
request from a fork.

## Limits

- The scan finds known patterns. It does not prove that a change is safe.
- A pull request can change the rules and the scripts. Review changes to
  `.gitleaks.toml`, `config/hooks/`, `tools/hooks/`, and the workflow with care.

## Change a rule

- For a safe example value that the scan reports, add a narrow exception to
  `.gitleaks.toml`. Limit it to the value and the folder.
- For a new Gitleaks version, change `config/hooks/gitleaks.version`. Then copy
  the checksum line of the `linux_x64` archive from the official release into
  `config/hooks/gitleaks.sha256`.

## Origin

The hook scripts, the installer, and their tests come from the
[GameCarry](https://github.com/fullofcaffeine/gamecarry) repository, revision
`47854c17705109d235bf4fd099b0787438fbf05f`. The checks for game files and the
task-tracker integration were removed. Prettier ignores `tools/hooks/`, so that a
comparison with the source stays small.
