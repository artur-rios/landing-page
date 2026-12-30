#!/bin/sh
# The `lint` check: installs the locked dependencies with pnpm, then runs the repository's own linters: the
# `lint` script (next lint, configured by .eslintrc.json) and prettier --check over the tree (prettier.config.js,
# with .gitignore and .prettierignore). Static checks only, nothing is built.
# yggdrasil.yml runs it in the pinned Node image from the repository's root. By hand, from anywhere in the checkout:
#   docker run --rm -v "$PWD:/src" -w /src <image> sh ci/lint.sh
set -eu

# The repository's root, wherever this is run from.
cd "$(dirname "$0")/.."

# pnpm, at the version that wrote pnpm-lock.yaml (lockfile version 9.0; pnpm 8, which read the old 6.0 lock,
# refuses it). The repository pins none (no packageManager field), so the pin is here, and Renovate follows it.
# renovate: datasource=npm depName=pnpm
PNPM_VERSION=12.31.0
pnpm() { npx --yes "pnpm@$PNPM_VERSION" "$@"; }

export NEXT_TELEMETRY_DISABLED=1

# The store outside the checkout: on a mounted checkout pnpm would otherwise put it at the mount's root.
pnpm install --frozen-lockfile --store-dir "${TMPDIR:-/tmp}/pnpm-store"
pnpm lint
pnpm exec prettier --check .
