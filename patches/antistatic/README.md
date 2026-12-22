# AntiStatic changes waiting for a toolkit release

Changes this game needs in the pinned AntiStatic (third_party/antistatic) that the toolkit hasn't
released yet. The Makefile applies them to the pinned copy before building its runtime (a patch already
in it is left alone), so local and release builds both carry them; delete each one when the game moves
to a release that has it.

None now: 0001-0003 (issues #13, #14, #20, #21) came out with AntiStatic v0.2.66 (2026-12-21); what each did is in
its CHANGELOG and this file's history.
