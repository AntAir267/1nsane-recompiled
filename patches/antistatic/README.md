# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

- 0001-reflections-and-mirrors.patch (on v0.2.71): what is left of the car reflections' fixes (issue #21: the half-size pass's
  depth test without slack, solid panels, rays kept off a car's own panels) and the race HUD's size (issue #34, `ws_hud_scale`).
  Meant for v0.2.72. The compiled shader headers are included (glslang 16.2.0). The mirrors (#29) and the reflections over
  fences came out with v0.2.71.
- 0002-window-kept.patch (on v0.2.71): issue #37, runtime/win32/win.c only, meant for v0.2.72. The window keeps the size the
  player gave it when the game changes its mode and for the next start (options.txt window_size); maximized is remembered too
  (window_maximized). Both also after a start in full screen, and when the window is closed right after the change.

Earlier: 0001-0003 (issues #13, #14, #20, #21) came out with AntiStatic v0.2.66 (2026-12-21); what each did is in
its CHANGELOG and this file's history.
