#!/bin/bash

set -eux

script_dir=$(dirname $(realpath $0))
host_etc=${script_dir}/../hosts/$(hostname)/etc

# Per-machine system files (e.g. lightdm.conf.d) in hosts/$(hostname)/etc
[[ -d ${host_etc} ]] || exit 0
cd ${host_etc}
find . -type f -printf '%P\n' | while read -r f; do
    sudo install -D -m 644 "${f}" "/etc/${f}"
done
