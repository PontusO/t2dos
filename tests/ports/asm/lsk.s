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
	addw	r1, r9, #2344
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL26
	addw	r1, r9, #2348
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
	subw	r0, r7, #8
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL46:
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	beq.w	kL48
	movs	r0, #1
	b.w	kL49
kL48:
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL49:
	cmp	r0, #0
	beq.w	kL47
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
	subw	r0, r7, #8
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	sdiv	r0, r1, r0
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
kL51:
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
	beq.w	kL52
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
	b.w	kL51
kL52:
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #0
	b.w	kL50
kL50:
	mov	sp, r7
	pop	{r7, pc}
	.global	zpad
zpad:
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
kL54:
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
	beq.w	kL55
	movw	r0, #48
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
	b.w	kL54
kL55:
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #0
	b.w	kL53
kL53:
	mov	sp, r7
	pop	{r7, pc}
	.global	stamp
stamp:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #48
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #42496
	movt	r0, #4814
	pop	{r1}
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	beq.w	kL57
	movs	r0, #1
	b.w	kL58
kL57:
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #65535
	movt	r0, #32767
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL58:
	cmp	r0, #0
	beq.w	kL59
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2191
	push	{r0}
	movw	r0, #12
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #12
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL60
	b.w	kL61
kL60:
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
	movw	r0, #0
	b.w	kL56
kL59:
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #20864
	movt	r0, #1
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #64108
	movt	r0, #10
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #16
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL62
	subw	r0, r7, #16
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #15025
	movt	r0, #2
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL63
kL62:
	subw	r0, r7, #16
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #15024
	movt	r0, #2
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #15025
	movt	r0, #2
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL63:
	subw	r0, r7, #20
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #15025
	movt	r0, #2
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #24
	push	{r0}
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1460
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #36524
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #15024
	movt	r0, #2
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #365
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #28
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #400
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #32
	push	{r0}
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #365
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	pop	{r1}
	muls	r0, r1
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #4
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #100
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #36
	push	{r0}
	movw	r0, #5
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	pop	{r1}
	muls	r0, r1
	push	{r0}
	movw	r0, #2
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #153
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #40
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #153
	push	{r0}
	subw	r0, r7, #36
	ldr	r0, [r0]
	pop	{r1}
	muls	r0, r1
	push	{r0}
	movw	r0, #2
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #5
	pop	{r1}
	sdiv	r0, r1, r0
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #44
	push	{r0}
	subw	r0, r7, #36
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL64
	subw	r0, r7, #44
	push	{r0}
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL65
kL64:
	subw	r0, r7, #44
	push	{r0}
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #9
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL65:
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	beq.w	kL66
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
kL66:
	subw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #4
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2204
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #1
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL67
	b.w	kL68
kL67:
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
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2206
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #1
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL69
	b.w	kL68
kL69:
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
	subw	r0, r7, #40
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2208
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #1
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL70
	b.w	kL68
kL70:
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
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3600
	pop	{r1}
	sdiv	r0, r1, r0
	push	{r0}
	movw	r0, #24
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2210
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #1
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL71
	b.w	kL68
kL71:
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
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #60
	pop	{r1}
	sdiv	r0, r1, r0
	push	{r0}
	movw	r0, #60
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2212
	push	{r0}
	movw	r0, #2
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL72
	b.w	kL73
kL72:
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
	movw	r0, #0
	b.w	kL56
kL56:
	mov	sp, r7
	pop	{r7, pc}
kL61:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #12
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
kL68:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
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
kL73:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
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
	.global	file_line
file_line:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	digits
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #8
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL75
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #8
	pop	{r1}
	str	r0, [r1]
kL75:
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #8
	push	{r0}
	bl	pad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2215
	push	{r0}
	movw	r0, #2
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL76
	b.w	kL77
kL76:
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
	subw	r0, r7, #8
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #1023
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #2
	pop	{r1}
	subs	r0, r1, r0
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
	beq.w	kL78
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
kL78:
	movw	r0, #0
	b.w	kL74
kL74:
	mov	sp, r7
	pop	{r7, pc}
kL77:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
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
	.global	dir_line
dir_line:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r1, r9, #2272
	push	{r1}
	addw	r0, r9, #2218
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #10
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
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
	subw	r0, r7, #4
	push	{r0}
	addw	r1, r9, #2284
	push	{r1}
	addw	r0, r9, #2229
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	addw	r1, r9, #2296
	push	{r1}
	addw	r0, r9, #2231
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	bl	rec
	add	sp, #12
	movw	r0, #0
	b.w	kL79
kL79:
	mov	sp, r7
	pop	{r7, pc}
	.global	list
list:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #48
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL81
	b.w	kL82
kL81:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL83:
	cmp	r1, r2
	bhs.w	kL84
	str	r3, [r1]
	add	r1, #4
	b.w	kL83
kL84:
	subw	r1, r7, #8
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #80
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL85
	b.w	kL82
kL85:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL86:
	cmp	r1, r2
	bhs.w	kL87
	str	r3, [r1]
	add	r1, #4
	b.w	kL86
kL87:
	subw	r1, r7, #12
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #272
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL88
	b.w	kL82
kL88:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL89:
	cmp	r1, r2
	bhs.w	kL90
	str	r3, [r1]
	add	r1, #4
	b.w	kL89
kL90:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	subw	r1, r7, #16
	str	r0, [r1]
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	subw	r0, r7, #8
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
	bne.w	kL91
	movs	r0, #0
	b.w	kL92
kL91:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL93
	b.w	kL94
kL93:
	subw	r1, r7, #8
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
kL92:
	cmp	r0, #0
	beq.w	kL95
	movw	r0, #2
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL96
	b.w	kL94
kL96:
	subw	r1, r7, #8
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	push	{r0}
	bl	stamp
	add	sp, #4
	movw	r0, #0
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL97
	b.w	kL94
kL97:
	subw	r1, r7, #8
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	file_line
	add	sp, #8
	movw	r0, #0
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	b.w	kL80
kL95:
	subw	r0, r7, #20
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #42
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL98
	addw	r1, r9, #2308
	push	{r1}
	addw	r0, r9, #2233
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r1, r9, #2320
	push	{r1}
	addw	r0, r9, #2238
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movw	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	b.w	kL80
kL98:
	subw	r0, r7, #24
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #28
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL99:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL100
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #2
	movs	r0, #43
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
	beq.w	kL101
	b.w	kL100
kL101:
	subw	r0, r7, #32
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL102:
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #64
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL104
	movs	r0, #0
	b.w	kL105
kL104:
	subw	r0, r7, #32
	ldr	r0, [r0]
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL106
	b.w	kL107
kL106:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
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
kL105:
	cmp	r0, #0
	beq.w	kL103
	subw	r0, r7, #32
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL102
kL103:
	subw	r0, r7, #16
	ldr	r0, [r0]
	movw	r1, #0
	str	r1, [r0]
	subw	r0, r7, #36
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL108:
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL109
	subw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL112
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL113
	b.w	kL82
kL113:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL110:
	cmp	r1, #0
	beq.w	kL111
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL110
kL111:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL112:
	subw	r0, r7, #36
	ldr	r0, [r0]
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL114
	b.w	kL107
kL114:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	subw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #36
	push	{r0}
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL108
kL109:
	subw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL117
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL118
	b.w	kL82
kL118:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL115:
	cmp	r1, #0
	beq.w	kL116
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL115
kL116:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL117:
	movw	r0, #0
	subw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #40
	push	{r0}
	movw	r0, #68
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL119
	b.w	kL107
kL119:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #69
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL120
	b.w	kL107
kL120:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #256
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #70
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL121
	b.w	kL107
kL121:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	movt	r0, #1
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #71
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL122
	b.w	kL107
kL122:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	movt	r0, #256
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #40
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL123
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	dir_line
	add	sp, #4
	b.w	kL124
kL123:
	subw	r0, r7, #44
	push	{r0}
	movw	r0, #64
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL125
	b.w	kL107
kL125:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #65
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL126
	b.w	kL107
kL126:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #256
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #66
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL127
	b.w	kL107
kL127:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	movt	r0, #1
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #67
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL128
	b.w	kL107
kL128:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	movt	r0, #256
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #48
	push	{r0}
	movw	r0, #72
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL129
	b.w	kL107
kL129:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #73
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL130
	b.w	kL107
kL130:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #256
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #74
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL131
	b.w	kL107
kL131:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	movt	r0, #1
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #75
	movw	r1, #76
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL132
	b.w	kL107
kL132:
	subw	r1, r7, #12
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	movt	r0, #256
	pop	{r1}
	muls	r0, r1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #48
	ldr	r0, [r0]
	push	{r0}
	bl	stamp
	add	sp, #4
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	file_line
	add	sp, #8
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
	subw	r0, r7, #28
	push	{r0}
	subw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL124:
	b.w	kL99
kL100:
	subw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #44
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	subw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2251
	push	{r0}
	movw	r0, #8
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #8
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL133
	b.w	kL134
kL133:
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
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2260
	push	{r0}
	movw	r0, #7
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #7
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL135
	b.w	kL136
kL135:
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
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	movw	r0, #0
	b.w	kL80
kL80:
	mov	sp, r7
	pop	{r7, pc}
kL94:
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
kL107:
	push	{r0}
	addw	r0, r9, #2100
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #76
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
kL134:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #8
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
kL136:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #7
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
kL82:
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
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	addw	r3, r9, #2344
	str	r1, [r3]
	addw	r3, r9, #2348
	str	r2, [r3]
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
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
	bne.w	kL137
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
kL137:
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
	ble.w	kL142
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL144
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	bhs.w	kL141
	b.w	kL144
kL141:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL139:
	cmp	r2, #0
	beq.w	kL140
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL139
kL140:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL143
kL142:
	mov	r0, r2
kL143:
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r9, #2344
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL145
	addw	r0, r9, #1044
	movw	r1, #0
	str	r1, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL148
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL149
	b.w	kL144
kL149:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL146:
	cmp	r1, #0
	beq.w	kL147
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL146
kL147:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL148:
	movw	r0, #46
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
	blo.w	kL152
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL153
	b.w	kL144
kL153:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL150:
	cmp	r1, #0
	beq.w	kL151
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL150
kL151:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL152:
	movw	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r0, r9, #1044
	push	{r0}
	bl	list
	add	sp, #4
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
kL145:
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL154:
	subw	r0, r7, #12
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
	beq.w	kL155
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL156
	subw	r0, r7, #16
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
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	addw	r1, r9, #2332
	push	{r1}
	addw	r0, r9, #2268
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #2
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	rec
	add	sp, #12
kL156:
	addw	r0, r9, #1044
	push	{r0}
	bl	list
	add	sp, #4
	cmp	r0, #0
	beq.w	kL157
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL157:
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL154
kL155:
	subw	r0, r7, #8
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
kL138:
	mov	sp, r7
	pop	{r7, pc}
kL144:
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
	.byte	45, 45, 45, 45, 45, 45, 45, 45, 45, 45, 32, 32, 0
	.byte	45, 0
	.byte	45, 0
	.byte	32, 0
	.byte	58, 0
	.byte	32, 32, 0
	.byte	32, 32, 0
	.byte	32, 32, 32, 60, 100, 105, 114, 62, 32, 32, 0
	.byte	47, 0
	.byte	10, 0
	.byte	108, 115, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	32, 102, 105, 108, 101, 115, 44, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 10, 0
	.byte	58, 10, 0
	.byte	0
	.byte	10, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
