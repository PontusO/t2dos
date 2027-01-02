	.syntax unified
	.thumb
	.text
	.global	f
f:
	push	{r7, lr}
	mov	r7, sp
	movs	r2, #0
kL1:
	cmp	r2, #2
	bge.w	kL2
	ldr	r1, [r9, #8]
	ldr	r0, [r9], #4
	adds	r3, r1, #1
	adds	r2, r2, #1
	b.w	kL1
kL2:
	pop	{r7, pc}
	.data
