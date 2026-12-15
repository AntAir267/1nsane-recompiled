# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

- 0001-ws-projected-view.patch (2026-12-14, issue #14): in widescreen, views whose bounds a widened
  camera projected (1NSANE's in-car mirrors, 0x41cb20) also move their centre outward by the widening.
  The game side is widescreen.c's incar_mirrors hook (ws_projected_view_depth). Sent to the
  AntiStatic chat.
