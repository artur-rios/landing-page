#!/bin/sh
# The `build` check: installs the locked dependencies with pnpm and makes the production build with the `build`
# script (next build). The repository has no tests. Nothing is deployed: the point is that the site still builds.
# yggdrasil.yml runs it in the pinned Node image from the repository's root. By hand, from anywhere in the checkout:
#   docker run --rm -v "$PWD:/src" -w /src <image> sh ci/build.sh
set -eu

# The repository's root, wherever this is run from.
cd "$(dirname "$0")/.."

export NEXT_TELEMETRY_DISABLED=1

# pnpm, at the version that wrote pnpm-lock.yaml (lockfile version 9.0; pnpm 8, which read the old 6.0 lock,
# refuses it). The repository pins none (no packageManager field), so the pin is here, and Renovate follows it.
# renovate: datasource=npm depName=pnpm
PNPM_VERSION=12.31.0
pnpm() { npx --yes "pnpm@$PNPM_VERSION" "$@"; }

# The store outside the checkout: on a mounted checkout pnpm would otherwise put it at the mount's root.
pnpm install --frozen-lockfile --store-dir "${TMPDIR:-/tmp}/pnpm-store"
pnpm build
