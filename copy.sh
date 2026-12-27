#!/bin/sh
# Copies Prism Launcher's catalog of game versions, and the files on Prism's server that it links to.
# It never deletes anything, so versions stay available if Prism removes them.
set -e

rm -rf /tmp/catalog
git clone -q --depth 1 https://github.com/PrismLauncher/meta-launcher /tmp/catalog
rm -rf /tmp/catalog/.git /tmp/catalog/.github
python3 check.py /tmp/catalog
mkdir -p site/v1
cp -r /tmp/catalog/. site/v1

prism=https://files.prismlauncher.org
{
    grep -rhoE "$prism/[^\"]+" site/v1 || true
    # Forge for Minecraft 1.5.2 and older needs these. No catalog lists them.
    sed "s,^,$prism/fmllibs/," fmllibs.txt
} | sort -u | while read -r url; do
    file=site/files/${url#"$prism"/}
    [ -f "$file" ] || curl -sSfL --retry 3 --create-dirs -o "$file" "$url"
done
