#!/bin/sh
# Simple wrapper to set environment for Kapowarr when run from a desktop entry
export XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}

# Ensure Python user site-packages are visible (if needed)
export PYTHONUSERBASE=${PYTHONUSERBASE:-$HOME/.local}

exec "${1}" "${@:2}"
