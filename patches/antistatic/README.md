# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

None now: 0001-0003 (issues #13, #14, #20, #21) came out with AntiStatic v0.2.66 (2026-12-21); what each did is in
its CHANGELOG and this file's history.

pending/ holds changes sent to the toolkit that this game doesn't build with yet (the Makefile doesn't read it):

- pending/reflections-undrawn-sides.patch (2026-12-22, from issue #21): ray-traced reflections skip hits on the sides a
  draw culls (D3DCULL kept in ShadowGeom.flags bits 4-5). Sources only: draw.frag.refl.spv.h and .refl.motion.spv.h
  are to be compiled again (glslangValidator --target-env vulkan1.3 -DRT_REFLECT [-DMOTION]). Now the toolkit's own
  version (its branch refl-undrawn, 9945c7f), tested here: pictures, NVIDIA with validation, +0.27 ms at worst (890M).
