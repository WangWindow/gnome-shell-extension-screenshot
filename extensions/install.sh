#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions"
uuid=screenshot@wangwindow
old=/org/gnome/shell/extensions/cosnip/
new=/org/gnome/shell/extensions/screenshot/

glib-compile-schemas --strict --dry-run "$here/$uuid/schemas"
mkdir -p "$root"
stage="$(mktemp -d "$root/.screenshot.XXXXXXXX")"
trap 'rm -rf "$stage"' EXIT
cp -r "$here/$uuid" "$stage/"
glib-compile-schemas --strict "$stage/$uuid/schemas"

# Prefer existing settings on repeated installations.
legacy="$(dconf dump "$old")"
if [[ -n "$legacy" ]]; then
    for key in $(dconf list "$old"); do
        value="$(dconf read "$old$key")"
        if [[ -z "$(dconf read "$new$key")" ]]; then
            dconf write "$new$key" "$value"
            [[ "$(dconf read "$new$key")" == "$value" ]]
        fi
    done
fi

rm -rf "$root/$uuid"
mv "$stage/$uuid" "$root/"
gjs -c '
const {Gio} = imports.gi;
const shell = new Gio.Settings({schema_id: "org.gnome.shell"});
const uuid = "screenshot@wangwindow";
const old = ["cosnip@choco2233", "cosnip@cosnip", "cosnip-pins@cosnip"];
for (const key of ["disabled-extensions", "enabled-extensions"]) {
    const list = shell.get_strv(key).filter(id => !old.includes(id) && id !== uuid);
    if (key === "enabled-extensions")
        list.push(uuid);
    if (!shell.set_strv(key, list))
        throw new Error("Cannot update " + key);
}
Gio.Settings.sync();
'
if [[ -n "$legacy" ]]; then
    dconf reset -f "$old"
fi
rm -rf "$root/cosnip@choco2233" "$root/cosnip@cosnip" "$root/cosnip-pins@cosnip"
echo "Installed $uuid. Log out and back in, then run gnome-extensions info $uuid."
