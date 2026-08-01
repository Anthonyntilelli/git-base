# FIXME: TITLE HERE - FIXME: Short Description

## Table of Contents

1. [Description](#description)
2. [Parameters](#parameters)
3. [Examples](#examples)
4. [Exit status](#exit-status)
5. [Installation](#installation)
6. [Configuration files](#configuration-files)
7. [Secrets](#secrets)
8. [Directory](#directory)
9. [Pre-commit](#pre-commit)
10. [Code Standards](#code-standards)
11. [Authors](#authors)
12. [Thank you](#thank-you)

## Description

FIXME: LONG DESCRIPTION

## Parameters

FIXME: Parameters

## Examples

FIXME: Examples

## Exit status

FIXME: Exit status

## Installation

FIXME: Installation

## Configuration files

FIXME: Configuration files

## Secrets

Store sensitive values/secrets in the `secrets` folder, a `.env` file, file
names that contain `*.no-git.*`, or end a file with `.passwd`.

__NOTE__: detect-secrets with pre-commit is used to reduce the risk of
committing sensitive values to git.

## Directory

- `.devcontainer` - config for the dev container.
- `.vscode` - config and hints for the vscode editor.
- `.github` - GitHub related files.
- `secrets/` - holds most secrets for the project; most files in this directory
  will be ignored by git.

## Pre-commit

Pre-commit hooks are used to enforce code quality and standards.
Pre-commit is active by default in the devcontainer.

1) Install pre-commit.
2) Auto update pre-commit hooks:

    ```bash
    pre-commit autoupdate
    ```

3) Run the below commands to install the git hooks.

    ```bash
    pre-commit install
    ```

## Code Standards

- LF line endings enforced via .gitattributes
- pre-commit hooks are used to enforce style and check for errors
  - Markdown linting with markdownlint-cli2
  - Secrets are detected with detect-secrets

## Authors

- Anthony Tilelli

## Thank you

  FIXME: Add thank you/credits if needed.

