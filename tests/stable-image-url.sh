#!/bin/bash

# Usage: stable-image-url.sh IMAGE_URL
# Print the URL of the newest X.Y.Z tag of IMAGE_URL's repository on ghcr.io:
# the release users upgrade from. The module is not in an NS8 repository,
# so add-module cannot pick it by name.

set -euo pipefail

repo=${1#ghcr.io/}
repo=${repo%%[:@]*}
token=$(curl -fsS "https://ghcr.io/token?service=ghcr.io&scope=repository:$repo:pull" \
    | grep -oE '"token":"[^"]+"' | cut -d'"' -f4)
version=$(curl -fsS -H "Authorization: Bearer $token" "https://ghcr.io/v2/$repo/tags/list?n=1000" \
    | grep -oE '"[0-9]+\.[0-9]+\.[0-9]+"' | tr -d '"' | sort -V | tail -n 1)
[[ -n "$version" ]]
echo "ghcr.io/$repo:$version"
