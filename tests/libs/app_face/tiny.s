# tiny.s - the asm-with-archive fixture: a minimal standalone object. Its
# helper is never called by the app; the file's job is to be a real .o input
# whose suffix sets kiln's archive flag (and, from Task 6 on, a real link
# input). tools/check_libs.py assembles it with build/host/as at test time -
# a text fixture instead of a checked-in binary, so the case stays reviewable
# and reproducible from source.

	.syntax	unified
	.thumb
	.text
	.global	tiny_helper
tiny_helper:
	bx	lr
