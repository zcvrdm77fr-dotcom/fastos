# MacTahoe KDE Dark

[Upstream source at cbf6a1f](https://github.com/vinceliuice/MacTahoe-kde/tree/cbf6a1f71b591d143184855d62f6272ce533e7c3) by Vince Liuice. The archive contains the editable Plasma style, panel icons, global theme and layout, color scheme, Aurorae decorations and dark Kvantum style. It includes upstream AUTHORS and LICENSE and the GPLv3 text under `licenses/MacTahoe-KDE`. The component metadata retains its own license declarations.

FastOS packages the dark subset for offline use. The packaging script records the adaptations to the top panel, dock, wallpaper, icon fallback and blur settings. It omits the optional SDDM theme, splash, previews and download dependencies. The build never executes the upstream installer.

To reproduce the archive, run from the FastOS source root with GNU tar, xz, git and Python 3. Supply the path to the plain GPLv3 license text with `GPL3_TEXT` if it is not at `/usr/share/common-licenses/GPL-3`.

```bash
git clone https://github.com/vinceliuice/MacTahoe-kde.git ../MacTahoe-kde
bash vendor/mactahoe/package.sh ../MacTahoe-kde
```

For an update, review the new source including the Plasma layout, pin the revision in the script and update the SHA-256 in the ISO builder. Run `bash tests/check.sh` before building.
