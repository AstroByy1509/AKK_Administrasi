#!/bin/sh
set -eu
cd "$(dirname "$0")"
npm install --package-lock-only --ignore-scripts --no-audit
npm ci
npm ls mysql2 ws undici dompurify --all
npm audit
