# Git Base

Base git repository used to build other repositories.
It contains base templates for items such as Bash, Powershell and other items.
Assume you will run this in devcontainer.

## Init Secrets in Pre-Commit

Pre-commit expects a secrets.baseline to be generated.
Run `detect-secrets scan > .secrets.baseline` to init secrets.
Run `detect-secrets audit .secrets.baseline` to audit found secrets
Finally, run `git add .secrets.baseline`

## Authors

- Anthony Tilelli
