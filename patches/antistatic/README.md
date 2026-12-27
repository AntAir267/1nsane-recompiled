# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

- 0001-reflections-and-mirrors.patch (2026-12-23, on v0.2.69): four fixes, three of them on AntiStatic's main for v0.2.71. The fourth
  (2026-12-26) isn't there yet: the half-size reflection pass's depth test had so much slack that seats showed through doors
  from afar (issue #21); keep that part until a release has it. Issue #21: ray-traced reflections skip hits on the sides a draw culls, and stay behind
  see-through parts (lattices, fences, bushes). Issue #29: the scene goes in front of the in-car mirrors where it is, with
  FSR 2, TAA, DLSS or a 16-bit scene. The compiled shader headers are included (glslang 16.2.0).
- 0002-window-kept.patch (2026-12-25, on v0.2.69): issue #37, AntiStatic's 1a96547 (runtime/win32/win.c only), meant for v0.2.72; delete it when the game moves there. The window keeps the size the player
  gave it when the game changes its mode (menus, races); maximized is remembered (options.txt window_maximized), and
  with resolution = native the size is set once.

Earlier: 0001-0003 (issues #13, #14, #20, #21) came out with AntiStatic v0.2.66 (2026-12-21); what each did is in
its CHANGELOG and this file's history.
