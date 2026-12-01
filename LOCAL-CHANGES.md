# Local changes (not upstream)

- Native badge: games with `x-native: true` in their Pegasus metadata show a
  `NATIVE` badge in the Details metadata column. `theme.isNative(game)` reads
  `game.extra.native`, which Pegasus exposes from the `x-native` field.
- The visible "Attract" labels are renamed to "Demo" in the footer and the
  settings row. Internal keys and the `attract` view id are unchanged.
- Demo mode is still manual (LT/L2). It is not an idle screensaver.
- Patch backup: /srv/games/_backups/20261129/retromega-neo-local.patch
- PlayStation 4 collection art: `devices/ps4.png` is the official
  DualShock 4 product image from PlayStation, `icons/ps4.png` is the same
  image squared, and `collections/ps4.png` is the official PS4 wordmark
  (white). `CollectionData.qml` lists `ps4` in `logoImages` and gives it
  Sony/2013-2020 metadata.
