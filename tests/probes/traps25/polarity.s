# traps25 fixture polarity.s: the bhs-vs-bhi pair, one dead one live, plus
# the run law for adjacent dead tails. Corpus truth: emit_bounds' trio folds
# (peep_br) to bhs.w - the inverted blo - so bhs means >= UNSIGNED (taken
# for 16 >= 16: check A is LIVE); the Buf-len arm folds to bhi.w (strict >),
# dead for 16 > 16 (check B) and for 8 > 9 (check C). Treating bhs as bhi or
# applying signed rules flips A or B.
# The tail run: kL10 and kL11 are consecutive all-dead candidate blocks and
# must merge into ONE run judged by the run's surviving head (the drain pop
# above kL10): both orphan, 36 B + 36 B = 72 B. Judging kL11 by the deleted
# kL10 body's trailing add sp, #4 would orphan only one block (36 B): the
# bytes pin that. Check C re-reads the r5/r6 pair check A read, so C's
# loaders are refused by the single-reader law (loader_bytes prices only
# B's movw r3 4 B + movw/movt r4 8 B).
	.syntax unified
	.thumb
	.text
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	movw	r5, #16
	movw	r6, #16
	movt	r6, #0
	cmp	r5, r6
	bhs.w	kL9
	movw	r3, #16
	movw	r4, #16
	movt	r4, #0
	cmp	r3, r4
	bhi.w	kL10
	movw	r5, #8
	movw	r6, #9
	movt	r6, #0
	cmp	r5, r6
	bhi.w	kL11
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
kL11:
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
kL9:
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
