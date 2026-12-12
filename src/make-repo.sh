#!/bin/sh
# make-repo.sh <file.deb> <repo-dir> [gpg-key-id]: builds a flat apt repository.
# The package is Architecture: all, so one index serves amd64 and arm64.
set -e
DEB=$1; OUT=$2; KEY=$3
mkdir -p "$OUT"
cp "$DEB" "$OUT/"
cd "$OUT"
apt-ftparchive packages . > Packages
gzip -9kf Packages
rm -f Release InRelease Release.gpg
apt-ftparchive -o APT::FTPArchive::Release::Origin=Felucca -o APT::FTPArchive::Release::Label=Felucca \
  -o APT::FTPArchive::Release::Architectures="all amd64 arm64" release . > ../Release.tmp
mv ../Release.tmp Release
if [ -n "$KEY" ]; then
  gpg --batch --yes -u "$KEY" --clearsign -o InRelease Release
  gpg --batch --yes -u "$KEY" -abs -o Release.gpg Release
  gpg --export "$KEY" > felucca-archive-keyring.gpg
fi
echo "REPO $OUT"
