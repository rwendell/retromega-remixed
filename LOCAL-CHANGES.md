# Local changes (not upstream)

Fork: https://github.com/rwendell/retromega-remixed, branch `homelab`. Upstream is
`hazem-abdelghani/retromega-neo`; this tree is merged onto upstream v2.0.0.

- Kissa colour schemes: Latte and Macchiato, from rwendell/kissa's base16
  palettes. Selectable as **Latte** and **Macchiato** under Theme.
- Auto Light/Dark uses two user-selected themes (Daytime Theme and Night Theme)
  from the full theme list instead of hard-coding Light/Dark.
- Settings > Controls > **Remap Buttons**: remaps X/Y, LB/RB and LT/RT. A/B,
  the d-pad and analog sticks are fixed. Pick an action, press Accept, then
  press the controller button to assign; it swaps with the button that had it.
  The digital trigger press is used, not an analog axis value. Stored in
  `api.memory.buttonMap`.
- Search (RT) has a controller-friendly virtual keyboard: D-pad selects a key,
  A types, B cancels, the left face button searches and the top one clears
  (printed X/Y, swapped on Switch layouts like the other screens); physical
  keyboards still type directly and the system input method is hidden.
- The full description ("MORE") scrolls with the mouse wheel, Page Up/Page
  Down, pointer movement, and by holding the pointer in the top/bottom 12%
  edge. Plasma Bigscreen maps the right stick to the pointer, so the stick
  scrolls it; the stick itself is not a theme-visible axis.
- Native badge: games with `x-native: true` in their Pegasus metadata show a
  `NATIVE` badge in the Details metadata column. `theme.isNative(game)` reads
  `game.extra.native`, which Pegasus exposes from the `x-native` field.
- The visible "Attract" labels are renamed to "Demo" in the footer and the
  settings row. Internal keys and the `attract` view id are unchanged.
- Demo mode is still manual (LT/L2). It is not an idle screensaver.
- Analogue trigger releases are debounced (300 ms) in the theme, so one pull
  cannot open and immediately close Search/Details when the axis bounces across
  Pegasus' digital threshold. State is shared, so it holds across the screen
  change the first release caused.
- Patch backup: /srv/games/_backups/20261129/retromega-neo-local.patch (older
  local changes); the fork's `homelab` branch is the current source of truth.
- PC Games collection: the collection logo and sidebar icon use the PC box
  wordmark (white "PC", transparent); `devices/pcports.png` is the transparent
  Redragon keyboard/mouse image from PNGItem.
- PlayStation 4 art: `devices/ps4.png` and `icons/ps4.png` are the DualShock 4
  from Pineapple Graphics' Photoreal Controller Vectors, the same set as the
  other device art, so they have a transparent background and match the rest.
  `collections/ps4.png` is the official PS4 wordmark (white).
  `CollectionData.qml` lists `ps4` in `logoImages` and gives it
  Sony/2013-2020 metadata.
