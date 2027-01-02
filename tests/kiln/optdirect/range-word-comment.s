	.syntax unified
	.thumb
	.text
	.global	f
f:
	ldr	r5, [r9, #8]
	movs	r4, #0
kL0:
	cmp	r4, r5
	bge.w	kL1
	ldr	r3, [r9] /* c */, #4
	mov	r0, r4
	ldr	r2, [r9, #8]
	cmp	r0, r2
	bhs.w	kL2
kL3:
	adds	r4, r4, #1
	b.w	kL0
kL1:
	movs	r0, #0
	pop	{r7, pc}
kL2:
	movs	r0, #1
	pop	{r7, pc}
	.data
