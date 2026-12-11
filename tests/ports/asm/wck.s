	.syntax unified
	.thumb
	.text
	.global	append_int
append_int:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL1
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL4
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL5
	b.w	kL6
kL5:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL2:
	cmp	r1, #0
	beq.w	kL3
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL2
kL3:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL4:
	movw	r0, #45
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
kL1:
	subw	r0, r7, #8
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL7
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #0
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL7:
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL8
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL11
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL12
	b.w	kL6
kL12:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL9:
	cmp	r1, #0
	beq.w	kL10
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL9
kL10:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL11:
	movw	r0, #48
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	b.w	kL13
kL8:
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	str	r0, [r1]
kL14:
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL15
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	str	r0, [r1]
	b.w	kL14
kL15:
kL16:
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL17
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL20
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL21
	b.w	kL6
kL21:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL18:
	cmp	r1, #0
	beq.w	kL19
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL18
kL19:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL20:
	movw	r0, #48
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	adds	r0, r1, r0
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #8
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL16
kL17:
kL13:
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	b.w	kL0
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL6:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	.global	put_int
put_int:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r9, #8
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #8
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	append_int
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	addw	r0, r9, #8
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bls.w	kL23
	b.w	kL24
kL23:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	b.w	kL22
kL22:
	mov	sp, r7
	pop	{r7, pc}
kL24:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	.global	argz
argz:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	addw	r1, r9, #2424
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL26
	addw	r1, r9, #2428
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL27:
	cmp	r0, r5
	blo.w	kL28
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL29
	add	r0, #1
	mov	r2, r5
	b.w	kL33
kL28:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL29
	add	r0, #1
	b.w	kL27
kL29:
	mov	r1, r0
	movw	r0, #0
kL30:
	cmp	r0, r1
	bhs.w	kL31
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL30
kL31:
	addw	r2, r7, #8
	ldr	r2, [r2]
	str	r0, [r2]
	b.w	kL32
kL26:
	movw	r0, #65535
	movt	r0, #65535
kL32:
	pop	{r1}
	str	r0, [r1]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL36
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL37
	b.w	kL38
kL37:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL34:
	cmp	r1, #0
	beq.w	kL35
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL34
kL35:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL36:
	movw	r0, #0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #4
	ldr	r0, [r0]
	b.w	kL25
kL25:
	mov	sp, r7
	pop	{r7, pc}
kL33:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL38:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	.global	rec
rec:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL40
	addw	r0, r7, #12
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL40:
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL41
	movw	r0, #1
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bls.w	kL42
	b.w	kL43
kL42:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
kL41:
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	b.w	kL39
kL39:
	mov	sp, r7
	pop	{r7, pc}
kL43:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	.global	msg
msg:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	bl	rec
	add	sp, #12
	movw	r0, #0
	b.w	kL44
kL44:
	mov	sp, r7
	pop	{r7, pc}
	.global	digits
digits:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL46:
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL47
	addw	r0, r7, #8
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL46
kL47:
	subw	r0, r7, #4
	ldr	r0, [r0]
	b.w	kL45
kL45:
	mov	sp, r7
	pop	{r7, pc}
	.global	pad
pad:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	digits
	add	sp, #4
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL49:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL50
	movw	r0, #32
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	subw	r0, r7, #4
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL49
kL50:
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #0
	b.w	kL48
kL48:
	mov	sp, r7
	pop	{r7, pc}
	.global	show_line
show_line:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	addw	r0, r7, #16
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL52
	subw	r0, r7, #4
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL53
	movw	r0, #32
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL53:
	addw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	bl	pad
	add	sp, #8
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL52:
	addw	r0, r7, #12
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL54
	subw	r0, r7, #4
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL55
	movw	r0, #32
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL55:
	addw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	bl	pad
	add	sp, #8
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL54:
	addw	r0, r7, #8
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL56
	subw	r0, r7, #4
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL57
	movw	r0, #32
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL57:
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	bl	pad
	add	sp, #8
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL56:
	movw	r0, #32
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	subw	r0, r7, #8
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r0, r9, #1044
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #1022
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL58
	movw	r0, #10
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL58:
	movw	r0, #0
	b.w	kL51
kL51:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	addw	r3, r9, #2424
	str	r1, [r3]
	addw	r3, r9, #2428
	str	r2, [r3]
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #120
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	movt	r0, #16
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #64
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	adds	r0, r0, #7
	bic.w	r0, r0, #7
	cmp	r0, #0
	bne.w	kL59
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL59:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	addw	r1, r9, #8
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #20
	str	r0, [r1, #8]
	addw	r1, r9, #1044
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #1056
	str	r0, [r1, #8]
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL64
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL66
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	bhs.w	kL63
	b.w	kL66
kL63:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL61:
	cmp	r2, #0
	beq.w	kL62
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL61
kL62:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL65
kL64:
	mov	r0, r2
kL65:
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r9, #2424
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #16
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #24
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL67:
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL68
	subw	r0, r7, #24
	ldr	r0, [r0]
	addw	r1, r9, #2424
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL69
	addw	r1, r9, #2428
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #1044
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL70:
	cmp	r0, r5
	blo.w	kL71
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL72
	add	r0, #1
	mov	r2, r5
	b.w	kL76
kL71:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL72
	add	r0, #1
	b.w	kL70
kL72:
	mov	r1, r0
	movw	r0, #0
kL73:
	cmp	r0, r1
	bhs.w	kL74
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL73
kL74:
	addw	r2, r9, #1044
	str	r0, [r2]
	b.w	kL75
kL69:
	movw	r0, #65535
	movt	r0, #65535
kL75:
	addw	r0, r9, #1044
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL77
	b.w	kL68
kL77:
	movw	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL78
	b.w	kL79
kL78:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #45
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL80
	b.w	kL68
kL80:
	subw	r0, r7, #28
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL81:
	subw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #1044
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL82
	subw	r0, r7, #28
	ldr	r0, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL83
	b.w	kL79
kL83:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #108
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL84
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL85
kL84:
	subw	r0, r7, #28
	ldr	r0, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL86
	b.w	kL79
kL86:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #119
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL87
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL88
kL87:
	subw	r0, r7, #28
	ldr	r0, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL89
	b.w	kL79
kL89:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #99
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL90
	subw	r0, r7, #16
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL91
kL90:
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2191
	push	{r0}
	movw	r0, #20
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #20
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL92
	b.w	kL93
kL92:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	subw	r0, r7, #28
	ldr	r0, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL94
	b.w	kL79
kL94:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	movw	r0, #10
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL91:
kL88:
kL85:
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #28
	push	{r0}
	subw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL81
kL82:
	subw	r0, r7, #24
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL67
kL68:
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL95
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2212
	push	{r0}
	movw	r0, #33
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #33
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL96
	b.w	kL97
kL96:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL95:
	subw	r0, r7, #20
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL98
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #16
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL98:
	subw	r0, r7, #32
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #36
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #40
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL99
	b.w	kL66
kL99:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL100:
	cmp	r1, r2
	bhs.w	kL101
	str	r3, [r1]
	add	r1, #4
	b.w	kL100
kL101:
	subw	r1, r7, #44
	str	r0, [r1]
	subw	r0, r7, #48
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #52
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL102:
	subw	r0, r7, #52
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL103
	subw	r0, r7, #52
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #2
	movs	r0, #37
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #8
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL104
	movs	r0, #0
	b.w	kL105
kL104:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL106
	b.w	kL107
kL106:
	subw	r1, r7, #44
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL105:
	cmp	r0, #0
	beq.w	kL108
	subw	r0, r7, #48
	push	{r0}
	subw	r0, r7, #48
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL109
	b.w	kL107
kL109:
	subw	r1, r7, #44
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL108:
	subw	r0, r7, #52
	push	{r0}
	subw	r0, r7, #52
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL102
kL103:
	subw	r0, r7, #56
	push	{r0}
	subw	r0, r7, #48
	ldr	r0, [r0]
	push	{r0}
	bl	digits
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL110
	movs	r0, #0
	b.w	kL111
kL110:
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL111:
	cmp	r0, #0
	beq.w	kL112
	subw	r0, r7, #56
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL112:
	subw	r0, r7, #60
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #64
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #68
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #72
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL113
	b.w	kL66
kL113:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL114:
	cmp	r1, r2
	bhs.w	kL115
	str	r3, [r1]
	add	r1, #4
	b.w	kL114
kL115:
	subw	r1, r7, #76
	str	r0, [r1]
	subw	r0, r7, #80
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL116:
	subw	r0, r7, #80
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL117
	subw	r0, r7, #80
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	subw	r0, r7, #84
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #2
	movs	r0, #37
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #8
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL118
	addw	r1, r9, #2328
	push	{r1}
	addw	r0, r9, #2246
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #2340
	push	{r1}
	addw	r0, r9, #2251
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #84
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL118:
	subw	r0, r7, #84
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL119
	movs	r0, #0
	b.w	kL120
kL119:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL121
	b.w	kL107
kL121:
	subw	r1, r7, #44
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL120:
	cmp	r0, #0
	beq.w	kL122
	addw	r1, r9, #2352
	push	{r1}
	addw	r0, r9, #2264
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #2364
	push	{r1}
	addw	r0, r9, #2269
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #84
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL122:
	subw	r0, r7, #88
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #84
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL123
	subw	r0, r7, #88
	push	{r0}
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #2
	movs	r0, #32
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #88
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL124
	addw	r1, r9, #2376
	push	{r1}
	addw	r0, r9, #2287
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #2388
	push	{r1}
	addw	r0, r9, #2292
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #84
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL124:
kL123:
	subw	r0, r7, #92
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #96
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #100
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #104
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #108
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #84
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL125
	subw	r0, r7, #112
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL126:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL127
	subw	r0, r7, #112
	push	{r0}
	subw	r0, r7, #88
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #76
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL128
	b.w	kL129
kL128:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #34
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #112
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL130
	subw	r0, r7, #108
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL127
kL130:
	subw	r0, r7, #112
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL131
	b.w	kL127
kL131:
	subw	r0, r7, #100
	push	{r0}
	subw	r0, r7, #100
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #112
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #116
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL132:
	subw	r0, r7, #116
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #112
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL133
	subw	r0, r7, #120
	push	{r0}
	subw	r0, r7, #116
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL134
	b.w	kL135
kL134:
	subw	r1, r7, #76
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL136
	subw	r0, r7, #92
	push	{r0}
	subw	r0, r7, #92
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL136:
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #32
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL145
	movs	r0, #1
	b.w	kL146
kL145:
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL146:
	cmp	r0, #0
	beq.w	kL143
	movs	r0, #1
	b.w	kL144
kL143:
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #9
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL144:
	cmp	r0, #0
	beq.w	kL141
	movs	r0, #1
	b.w	kL142
kL141:
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #13
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL142:
	cmp	r0, #0
	beq.w	kL139
	movs	r0, #1
	b.w	kL140
kL139:
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #11
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL140:
	cmp	r0, #0
	beq.w	kL137
	movs	r0, #1
	b.w	kL138
kL137:
	subw	r0, r7, #120
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #12
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL138:
	cmp	r0, #0
	beq.w	kL147
	subw	r0, r7, #104
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	b.w	kL148
kL147:
	subw	r0, r7, #104
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL149
	subw	r0, r7, #104
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #96
	push	{r0}
	subw	r0, r7, #96
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL149:
kL148:
	subw	r0, r7, #116
	push	{r0}
	subw	r0, r7, #116
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL132
kL133:
	b.w	kL126
kL127:
	subw	r0, r7, #88
	ldr	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #33
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL125:
	subw	r0, r7, #84
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL150
	subw	r0, r7, #72
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL151
kL150:
	subw	r0, r7, #108
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL152
	addw	r1, r9, #2400
	push	{r1}
	addw	r0, r9, #2307
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #2412
	push	{r1}
	addw	r0, r9, #2312
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #72
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL153
kL152:
	subw	r0, r7, #60
	push	{r0}
	subw	r0, r7, #60
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #92
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #64
	push	{r0}
	subw	r0, r7, #64
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #96
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #68
	push	{r0}
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #100
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #80
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	subw	r0, r7, #92
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #96
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #100
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	show_line
	add	sp, #28
kL153:
kL151:
	subw	r0, r7, #80
	push	{r0}
	subw	r0, r7, #80
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL116
kL117:
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL154
	addw	r0, r9, #1044
	movw	r1, #0
	str	r1, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL157
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL158
	b.w	kL66
kL158:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL155:
	cmp	r1, #0
	beq.w	kL156
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL155
kL156:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL157:
	movw	r0, #116
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL161
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL162
	b.w	kL66
kL162:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL159:
	cmp	r1, #0
	beq.w	kL160
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL159
kL160:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL161:
	movw	r0, #111
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL165
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL166
	b.w	kL66
kL166:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL163:
	cmp	r1, #0
	beq.w	kL164
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL163
kL164:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL165:
	movw	r0, #116
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL169
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL170
	b.w	kL66
kL170:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL167:
	cmp	r1, #0
	beq.w	kL168
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL167
kL168:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL169:
	movw	r0, #97
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL173
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL174
	b.w	kL66
kL174:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL171:
	cmp	r1, #0
	beq.w	kL172
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL171
kL172:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL173:
	movw	r0, #108
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL177
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL178
	b.w	kL66
kL178:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL175:
	cmp	r1, #0
	beq.w	kL176
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL175
kL176:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL177:
	movw	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #60
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #64
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	show_line
	add	sp, #28
kL154:
	subw	r0, r7, #72
	ldr	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	subw	r1, r7, #40
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	movw	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL60:
	mov	sp, r7
	pop	{r7, pc}
kL107:
	push	{r0}
	addw	r0, r9, #2100
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3
	movt	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL135:
	push	{r0}
	addw	r0, r9, #2100
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	movt	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL79:
	push	{r0}
	addw	r0, r9, #2100
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL93:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #20
	movt	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL97:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #33
	movt	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL129:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	movt	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL76:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #72
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r0}
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL66:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	.data
.Ldata:
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
	.byte	119, 99, 58, 32, 117, 110, 107, 110, 111, 119, 110, 32, 111, 112, 116, 105
	.byte	111, 110, 32, 45, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 119, 99, 32, 91, 45, 108, 93, 32, 91
	.byte	45, 119, 93, 32, 91, 45, 99, 93, 32, 102, 105, 108, 101, 46, 46, 46
	.byte	10, 0
	.byte	119, 99, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	119, 99, 58, 32, 0
	.byte	58, 32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121
	.byte	10, 0
	.byte	119, 99, 58, 32, 0
	.byte	58, 32, 99, 97, 110, 110, 111, 116, 32, 111, 112, 101, 110, 10, 0
	.byte	119, 99, 58, 32, 0
	.byte	58, 32, 114, 101, 97, 100, 32, 101, 114, 114, 111, 114, 10, 0
	.byte	0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
