# traps25 fixture shared.s: shared tails, both spec truths pinned. kL10 is
# the shared bound (emit shares one tail per distinct bound per function,
# trap_fit emit.c:2439 - corpus truth: build/fp24/apps/hexdumpk.s kL19 has
# 22 branchers, 16 of them dead const_idx sites): here two DEAD checks
# branch into kL10, so it is ONE candidate block and prices 36 B once, never
# 72 B per site - per-site pricing double-counts and this line pins it.
# kL20 is the other half: one dead check plus one live check (16 >= 16
# taken) branch into it, so the block keeps its body (orphanable=0) while
# the dead site still dies. The bound loader (movw/movt r4) is re-spelled
# before every check (a back-walk stops at the branch above, so each check
# needs a straight-line def) and every spell is read by more than its own
# cmp, so no bound loader prices; the lone per-check movw idx loaders
# (r3, r5, r6, 4 B each, single-reader) do: loader_bytes 12.
	.syntax unified
	.thumb
	.text
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	movw	r3, #0
	movw	r4, #16
	movt	r4, #0
	cmp	r3, r4
	bhs.w	kL10
	movw	r5, #1
	movw	r4, #16
	movt	r4, #0
	cmp	r5, r4
	bhs.w	kL10
	movw	r6, #2
	movw	r4, #16
	movt	r4, #0
	cmp	r6, r4
	bhs.w	kL20
	movs	r7, #16
	movw	r4, #16
	movt	r4, #0
	cmp	r7, r4
	bhs.w	kL20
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
