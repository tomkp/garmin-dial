#!/bin/sh
# Makes developer_key.der, the key every build is signed with, if there isn't
# one. Keep it safe and out of git: the Connect IQ store only takes updates
# signed with the key the app was first uploaded with.
set -eu
cd "$(dirname "$0")/.."
[ -f developer_key.der ] && exit 0
openssl genrsa -out developer_key.pem 4096 2>/dev/null
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
rm developer_key.pem
echo "Made developer_key.der"
