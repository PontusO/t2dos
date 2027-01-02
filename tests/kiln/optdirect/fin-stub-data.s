	.syntax unified
	.thumb
	.text
	.global	f
f:
	pop	{r7, pc}
	.data
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	blx	r8
	mov	sp, r4
	pop	{r4}
	.byte	1
