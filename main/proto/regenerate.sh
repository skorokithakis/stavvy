#!/bin/sh
# Regenerates esphome_api.pb.c and esphome_api.pb.h from esphome_api.proto.
#
# The ESP-IDF Docker image has neither protobuf nor the nanopb generator, so the
# generated files are committed and the normal build never runs this. The
# nanopb PyPI package is pinned to the version the vendored runtime has, which
# keeps the only host prerequisite down to python3.
set -eu

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
proto_directory="$project_root/main/proto"
# A throwaway virtualenv keeps the generator's protobuf dependency out of the
# host Python installation; every invocation starts from a known-good version.
virtualenv_directory="${TMPDIR:-/tmp}/stavvy-nanopb-venv"

# The nanopb PyPI package does not ship a protobuf compiler: its generator looks
# for grpcio-tools' Python one, so that package goes into the same virtualenv.
# The host still needs python3-venv for the virtualenv itself.
python3 -m venv "$virtualenv_directory"
"$virtualenv_directory/bin/pip" install --quiet --upgrade 'nanopb==0.4.9.1' grpcio-tools
"$virtualenv_directory/bin/nanopb_generator" -I "$proto_directory" \
    --output-dir="$proto_directory" "$proto_directory/esphome_api.proto"
