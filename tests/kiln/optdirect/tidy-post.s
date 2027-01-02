.global main
main:
	ldr	r5, [r9, #8]
	movs	r4, #0
kL1:
	cmp	r4, r5
	bge.w	kL2
	ldr	r2, [r9, #8]
	cmp	r4, r2
	bhs.w	kL4
	ldr	r0, [r9], #4
	cmp	r1, #0
	adds	r4, r4, #1
	b.w	kL1
kL2:
	mov	r0, r4
	pop	{r7, pc}
kL4:
	bl	kLsys
