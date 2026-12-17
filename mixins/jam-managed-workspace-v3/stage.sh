#!/bin/sh
set -eu

source=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -ne 1 ]; then
  echo 'Usage: stage.sh NEW_BUILD_DIRECTORY' >&2
  exit 2
fi
mkdir "$1"
cp "$source/jam-managed-workspace.yaml" "$source/jam-managed-workspace.dockerfile" "$1/"
cp -R "$source/../jam-managed-workspace/files" "$1/files"
