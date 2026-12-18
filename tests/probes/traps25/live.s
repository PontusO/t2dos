# traps25 fixture live.s: the same shape as dead.s, but the condition CAN
# hold: the literals are 16 and 16 and the branch is bhs (unsigned >=), so
# the branch IS taken for those values - the check fires and must not be
# deleted. Nothing prices: no site bytes, no loader, and the tail keeps its
# only (live) brancher. This is the fail-closed side of the polarity table:
# a wrong bhs reading (bhs-as-bhi, where 16 > 16 fails) would flip this site
# to dead and this fixture would catch it.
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
	mov	sp, r7
	pop	{r7, pc}
kL1:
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
