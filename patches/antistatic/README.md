# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

- 0001-reflections-and-mirrors.patch (2026-12-23, on v0.2.69): three fixes, all on AntiStatic's main for v0.2.71; delete it
  when the game moves there. Issue #21: ray-traced reflections skip hits on the sides a draw culls, and stay behind
  see-through parts (lattices, fences, bushes). Issue #29: the scene goes in front of the in-car mirrors where it is, with
  FSR 2, TAA, DLSS or a 16-bit scene. The compiled shader headers are included (glslang 16.2.0).

Earlier: 0001-0003 (issues #13, #14, #20, #21) came out with AntiStatic v0.2.66 (2026-12-21); what each did is in
its CHANGELOG and this file's history.
