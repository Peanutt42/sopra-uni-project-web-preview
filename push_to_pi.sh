#!/usr/bin/env bash

set -euo pipefail

echo -e "\n === Building static site in ./dist/ ===\n"
npm run build

echo -e "\n === Copying over ./dist/ to raspberrypi... ===\n"
scp -r ./dist/* root@pi:/var/www/sopra
