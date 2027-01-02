	.syntax unified
	.thumb
	.text
	.global	f
f:
	ldr	r3, [r9] /* c */, #4
	ldr	r2, [r9, #8]
	movs	r0, r2
	pop	{r7, pc}
	.data
