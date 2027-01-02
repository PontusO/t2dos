	.syntax unified
	.thumb
	.text
	.global	f
f:
	push	{r7, lr}
	mov	r7, sp
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r2, #2
	movs	r0, #64
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	movs	r0, #0
	pop	{r7, pc}
	.data
