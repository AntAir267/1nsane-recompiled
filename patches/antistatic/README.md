# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

- 0001-ws-projected-view.patch (2026-12-14, issue #14): in widescreen, views whose bounds a widened
  camera projected (1NSANE's in-car mirrors, 0x41cb20) also move their centre outward by the widening.
  The game side is widescreen.c's incar_mirrors hook (ws_projected_view_depth). Sent to the
  AntiStatic chat.
- 0002-model-shine-bias.patch (2026-12-15, issue #13): the game's shiny second pass over a model (SRCALPHA/ONE,
  ZBIAS 1, no depth writes, LEQUAL) got -256 depth units of bias on D24/D32, enough from a distant replay
  camera for the shine of hidden parts (the car's far side, its inside, the car behind) to land on the
  paint: cars looked see-through. That pass now keeps one native unit (it repeats the same mesh, so its
  depth already matches). Diagnosed and drafted by GPT-6.3 Astra, checked by Claude on a fan car's
  replay. Sent to the AntiStatic chat.
