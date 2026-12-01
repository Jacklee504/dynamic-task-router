#!/bin/sh
# Assembles the MkDocs source in site-src/ from the repository's Markdown, so the site and the
# GitHub view share one copy of every page. The README becomes the home page; its links into
# docs/ and to LICENSE are rewritten to their place in the site.
set -eu
cd "$(dirname "$0")/../.."
mkdir -p site-src
cp -R docs/. site-src/
cp -R core site-src/core
sed -e 's#](docs/#](#g' -e 's#](LICENSE)#](license.md)#g' README.md > site-src/index.md
cp LICENSE site-src/license.md
