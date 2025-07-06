#!/usr/bin/env bash

set -xe
export UPSTREAM_SHA=$(git rev-parse --short upstream/main)
sed -i -E "0,/version/ s/version = \"([0-9]+)\.([0-9]+)\.([0-9]+)\"/version = \"\1\.\2\.\3+$UPSTREAM_SHA\"/g" Cargo.toml
