# traps25 fixture fall.s: a dead tail that is STILL being fallen into. The
# dead check (4 > 5 never holds) branches to kL20, and the window also holds
# a live raise b.w kL10 (the argv-fit throw shape, corpus: 11 unconditional
# b.w-into-tail sites, emit.c:1928). kL20 has only the dead brancher, but its
# nearest SURVIVING line above is the live tail kL10's body ending in
# `add sp, #4`: kiln's raise body ends in the exit syscall only as a KERNEL
# fact (harmless today), and kL10 falls through into kL20 - the verified
# corpus shape is kL19's body running into kL10's in build/fp24/apps/
# hexdumpk.s.
# Hand-computed, and this file pins ONLY the fallthrough guard now (fix
# round 1: the unpriceable `ldr r0, [r1, r2]` line that used to sit in the
# body masked this status, so the file passed even with the guard deleted;
# the refuse-to-price law moved to its own pin, unpriced.s). kL20's body is
# the standard 17-line raise body, every line covered, so pricing cannot
# refuse: 36 B priced but guard 2 (no fallthrough IN) keeps the body,
# orphanable=0 and tail_bytes=0. Site 2 B cmp + 4 B bhi.w = 6 B; both
# loaders (movw r3, movw r4, singles across the window) free 4 + 4 = 8 B.
# Expect: fns=1 sites=1 dead=1 live=0 unknown=0 site_bytes=6 loader_bytes=8
# tail_blocks=1 tail_orphanable=0 tail_bytes=0 unpriced_blocks=0
# unpriced_lines=0.
	.syntax unified
	.thumb
	.text
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	movw	r3, #4
	movw	r4, #5
	cmp	r3, r4
	bhi.w	kL20
	b.w	kL10
	mov	sp, r7
	pop	{r7, pc}
kL1:
	mov	sp, r7
	pop	{r7, pc}
kL10:
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	blx	r8
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	blx	r8
	add	sp, #4
kL20:
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	blx	r8
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	blx	r8
	add	sp, #4
	.data
	.byte	0
