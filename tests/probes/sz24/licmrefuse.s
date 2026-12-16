	.syntax
	.thumb
	.text
	.global	writebuf
writebuf:
	push	{r7, lr}
	mov	r7, sp
	movw	r3, #0
kL1:
	cmp	r3, r6
	bge.w	kL2
	bl	write
	addw	r0, r9, #4
	ldr	r1, [r0]
	movw	r1, #8447
	adds	r0, r9, r1
	push	{r0}
	pop	{r1}
	adds	r2, r0, r9
	movw	r2, #2
	adds	r3, #1
	b.w	kL1
kL2:
	mov	r0, r1
	pop	{r7, pc}
