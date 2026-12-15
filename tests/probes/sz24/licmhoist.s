	.syntax
	.thumb
	.text
	.global	readbuf
readbuf:
	push	{r7, lr}
	mov	r7, sp
	movw	r3, #0
kL1:
	cmp	r3, r6
	bge.w	kL2
	addw	r0, r9, #4
	ldr	r1, [r0]
	ldr	r2, [r0, #4]
	adds	r3, #1
	b.w	kL1
kL2:
	mov	r0, r1
	pop	{r7, pc}
