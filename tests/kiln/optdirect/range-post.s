	.syntax unified
	.thumb
	.text
	.global	f
f:
	push	{r7, lr}
	mov	r7, sp
	movs	r4, #0
kL1:
	cmp	r4, #2
	bge.w	kL2
	ldr	r0, [r4], #4
	cmp	r4, #2
	bhs.w	kL3
	adds	r4, r4, #1
	b.w	kL1
kL3:
	movs	r0, #9
kL2:
	pop	{r7, pc}
	.data
