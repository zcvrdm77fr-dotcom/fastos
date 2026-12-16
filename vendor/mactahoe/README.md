# MacTahoe Dark for GNOME Shell

Source: [vinceliuice/MacTahoe-gtk-theme at 1e45e19](https://github.com/vinceliuice/MacTahoe-gtk-theme/tree/1e45e19f510edb8cde18fa84d6cd5319f60b086b).
[License](../../overlay/usr/share/licenses/MacTahoe-Dark/COPYING) is shipped with both desktops.

The archive contains just the unmodified `MacTahoe-Dark/gnome-shell` subtree of the upstream dark release. Build offline without running the vendor installer. To reproduce using GNU tar from that source checkout in an empty working directory:

```bash
echo '08e816e5352247955d1cfa64b44af0aeee77cfbc52b52b4f4d4becf650cf5e15  release/MacTahoe-Dark.tar.xz' | sha256sum -c -
tar xf release/MacTahoe-Dark.tar.xz MacTahoe-Dark/gnome-shell
tar --sort=name --mtime=@0 --owner=0 --group=0 -cJf MacTahoe-Dark-shell.tar.xz MacTahoe-Dark
sha256sum MacTahoe-Dark-shell.tar.xz
```

When updating, review the extracted tree and refresh the digest in `build-fastos-iso.sh`. Upstream labels this release GNOME Shell 48. Check panel, overview, notifications and quick settings on the current Arch GNOME release before publishing.
