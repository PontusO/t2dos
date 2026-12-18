# traps25 fixture loader.s: the loader single-reader law across the window.
# The dead check 0 >= 16 dies (site 6 B) and its tail orphans (36 B, drain
# pop above the label). The bound loader pair movw r4, #16 / movt r4, #0 is
# ALSO read by the second compare (`cmp r4, #3` feeding the beq, a plain
# three-way branch, not a site: kL5 is the drain label, not a trap): the
# pair feeds more than the deleted cmp, so it is NOT counted - 0 of its
# 8 B. The lone idx loader `movw r3, #0` reads nothing else and prices free:
# loader_bytes 4. This mirrors the corpus reality that priced loader bytes
# can be zero even at a dead site whenever the register survives the check.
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
	bhs.w	kL9
	cmp	r4, #3
	beq.w	kL5
	mov	sp, r7
	pop	{r7, pc}
kL5:
	mov	sp, r7
	pop	{r7, pc}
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
