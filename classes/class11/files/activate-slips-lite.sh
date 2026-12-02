#!/usr/bin/env bash

kit_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || return
export PATH="/usr/local/zeek/bin:$PATH"
export PYTHONPATH="$kit_root/deps"
export PYTHONDONTWRITEBYTECODE=1
export XDG_CACHE_HOME="$kit_root/cache"
