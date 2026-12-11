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
	movw	r1, #4152
	adds	r0, r9, r1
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
	movw	r1, #4215
	adds	r0, r9, r1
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
	.global	rec
	.global	msg
	.global	low
low:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #65
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	bne.w	kL26
	movs	r0, #0
	b.w	kL27
kL26:
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #90
	pop	{r1}
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL27:
	cmp	r0, #0
	beq.w	kL28
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #32
	pop	{r1}
	adds	r0, r1, r0
	b.w	kL25
kL28:
	addw	r0, r7, #8
	ldr	r0, [r0]
	b.w	kL25
kL25:
	mov	sp, r7
	pop	{r7, pc}
	.global	same
same:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #46
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL30
	movw	r0, #1
	b.w	kL29
kL30:
	addw	r0, r7, #8
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL31
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	low
	add	sp, #4
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	low
	add	sp, #4
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL32
	movw	r0, #1
	b.w	kL29
kL32:
	movw	r0, #0
	b.w	kL29
kL31:
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL33
	movw	r0, #1
	b.w	kL29
kL33:
	movw	r0, #0
	b.w	kL29
kL29:
	mov	sp, r7
	pop	{r7, pc}
	.global	mh
mh:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #28
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL35
	movw	r0, #1
	b.w	kL34
kL35:
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	addw	r0, r7, #28
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL36
	movs	r0, #0
	b.w	kL37
kL36:
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL38
	b.w	kL39
kL38:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #42
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL37:
	cmp	r0, #0
	beq.w	kL40
	addw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #24
	ldr	r0, [r0]
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL41
	b.w	kL39
kL41:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	ms
	add	sp, #28
	b.w	kL34
kL40:
	addw	r0, r7, #24
	ldr	r0, [r0]
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL44
	b.w	kL39
kL44:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #36
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL42
	movs	r0, #0
	b.w	kL43
kL42:
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	addw	r0, r7, #28
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL43:
	cmp	r0, #0
	beq.w	kL45
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL46
	movw	r0, #1
	b.w	kL34
kL46:
	movw	r0, #0
	b.w	kL34
kL45:
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL47
	movs	r0, #0
	b.w	kL48
kL47:
	addw	r0, r7, #24
	ldr	r0, [r0]
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL49
	b.w	kL39
kL49:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	addw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL50
	b.w	kL39
kL50:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	same
	add	sp, #12
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL48:
	cmp	r0, #0
	beq.w	kL51
	addw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	mh
	add	sp, #24
	b.w	kL34
kL51:
	movw	r0, #0
	b.w	kL34
kL34:
	mov	sp, r7
	pop	{r7, pc}
kL39:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
	.global	ms
ms:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #20
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL53:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL54
	addw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #24
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	mh
	add	sp, #24
	cmp	r0, #0
	beq.w	kL55
	movw	r0, #1
	b.w	kL52
kL55:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL56
	movw	r0, #0
	b.w	kL52
kL56:
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL57
	b.w	kL58
kL57:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	same
	add	sp, #12
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL59
	movw	r0, #0
	b.w	kL52
kL59:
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
	b.w	kL53
kL54:
	movw	r0, #0
	b.w	kL52
kL52:
	mov	sp, r7
	pop	{r7, pc}
kL58:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
	.global	mch
mch:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #20
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	bne.w	kL61
	movs	r0, #0
	b.w	kL62
kL61:
	movw	r0, #0
	addw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL63
	b.w	kL64
kL63:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #94
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL62:
	cmp	r0, #0
	beq.w	kL65
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	mh
	add	sp, #24
	b.w	kL60
kL65:
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL66:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL67
	addw	r0, r7, #20
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	push	{r0}
	addw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	mh
	add	sp, #24
	cmp	r0, #0
	beq.w	kL68
	movw	r0, #1
	b.w	kL60
kL68:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL69
	movw	r0, #0
	b.w	kL60
kL69:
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
	b.w	kL66
kL67:
	movw	r0, #0
	b.w	kL60
kL60:
	mov	sp, r7
	pop	{r7, pc}
kL64:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	movw	r3, #4520
	adds	r3, r9, r3
	str	r1, [r3]
	movw	r3, #4524
	adds	r3, r9, r3
	str	r2, [r3]
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #112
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
	bne.w	kL70
	movw	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
kL70:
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
	addw	r1, r9, #2080
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #2092
	str	r0, [r1, #8]
	addw	r1, r9, #3116
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #3128
	str	r0, [r1, #8]
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL75
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL77
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	bhs.w	kL74
	b.w	kL77
kL74:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL72:
	cmp	r2, #0
	beq.w	kL73
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL72
kL73:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL76
kL75:
	mov	r0, r2
kL76:
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #2080
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL81
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL77
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	bhs.w	kL80
	b.w	kL77
kL80:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL78:
	cmp	r2, #0
	beq.w	kL79
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL78
kL79:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL82
kL81:
	mov	r0, r2
kL82:
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #4520
	adds	r0, r9, r0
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
kL83:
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
	beq.w	kL84
	subw	r0, r7, #24
	ldr	r0, [r0]
	movw	r1, #4520
	adds	r1, r9, r1
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL85
	movw	r1, #4524
	adds	r1, r9, r1
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #1044
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL86:
	cmp	r0, r5
	blo.w	kL87
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL88
	add	r0, #1
	mov	r2, r5
	b.w	kL92
kL87:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL88
	add	r0, #1
	b.w	kL86
kL88:
	mov	r1, r0
	movw	r0, #0
kL89:
	cmp	r0, r1
	bhs.w	kL90
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL89
kL90:
	addw	r2, r9, #1044
	str	r0, [r2]
	b.w	kL91
kL85:
	movw	r0, #65535
	movt	r0, #65535
kL91:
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
	beq.w	kL93
	movs	r0, #1
	b.w	kL94
kL93:
	movw	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL95
	b.w	kL96
kL95:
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
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL94:
	cmp	r0, #0
	beq.w	kL97
	b.w	kL84
kL97:
	subw	r0, r7, #28
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL98:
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
	beq.w	kL99
	subw	r0, r7, #32
	push	{r0}
	subw	r0, r7, #28
	ldr	r0, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL100
	b.w	kL96
kL100:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #105
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL101
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL102
kL101:
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #118
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL103
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL104
kL103:
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #110
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL105
	subw	r0, r7, #16
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL106
kL105:
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #99
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL107
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL108
kL107:
	movw	r0, #1
	push	{r0}
	movw	r1, #4263
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #22
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #22
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL109
	b.w	kL110
kL109:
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
	subw	r0, r7, #32
	ldr	r0, [r0]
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
	movw	r0, #2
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
kL108:
kL106:
kL104:
kL102:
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
	b.w	kL98
kL99:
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
	b.w	kL83
kL84:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL111
	movw	r0, #1
	push	{r0}
	movw	r1, #4286
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #48
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #48
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL112
	b.w	kL113
kL112:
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
	movw	r0, #2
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
kL111:
	subw	r0, r7, #24
	ldr	r0, [r0]
	movw	r1, #4520
	adds	r1, r9, r1
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL114
	movw	r1, #4524
	adds	r1, r9, r1
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #2080
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL115:
	cmp	r0, r5
	blo.w	kL116
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL117
	add	r0, #1
	mov	r2, r5
	b.w	kL92
kL116:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL117
	add	r0, #1
	b.w	kL115
kL117:
	mov	r1, r0
	movw	r0, #0
kL118:
	cmp	r0, r1
	bhs.w	kL119
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL118
kL119:
	addw	r2, r9, #2080
	str	r0, [r2]
	b.w	kL120
kL114:
	movw	r0, #65535
	movt	r0, #65535
kL120:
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
	subw	r0, r7, #36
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
	subw	r0, r7, #40
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #44
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #48
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL121
	b.w	kL77
kL121:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL122:
	cmp	r1, r2
	bhs.w	kL123
	str	r3, [r1]
	add	r1, #4
	b.w	kL122
kL123:
	subw	r1, r7, #52
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL124
	b.w	kL77
kL124:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL125:
	cmp	r1, r2
	bhs.w	kL126
	str	r3, [r1]
	add	r1, #4
	b.w	kL125
kL126:
	subw	r1, r7, #56
	str	r0, [r1]
	subw	r0, r7, #60
	push	{r0}
	subw	r0, r7, #24
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL127:
	subw	r0, r7, #60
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
	beq.w	kL128
	subw	r0, r7, #60
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	subw	r0, r7, #56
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
	beq.w	kL129
	movw	r1, #4424
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4335
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4436
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4342
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #44
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL130
kL129:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL131
	b.w	kL132
kL131:
	subw	r1, r7, #56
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
	beq.w	kL133
	movw	r1, #4448
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4355
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4460
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4362
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #44
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL134
kL133:
	subw	r0, r7, #64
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
	subw	r0, r7, #64
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL135
	movw	r1, #4472
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4380
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4484
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4387
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #44
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL136
kL135:
	addw	r0, r9, #3116
	movw	r1, #0
	str	r1, [r0]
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
	subw	r0, r7, #76
	push	{r0}
	subw	r0, r7, #64
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #52
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL137
	b.w	kL138
kL137:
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
	subw	r0, r7, #80
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL139:
	subw	r0, r7, #80
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL140
	subw	r0, r7, #76
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL141
	movw	r1, #4496
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4402
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4508
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4409
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #44
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #80
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL142
kL141:
	subw	r0, r7, #84
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL143:
	subw	r0, r7, #84
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #76
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL145
	movs	r0, #1
	b.w	kL146
kL145:
	subw	r0, r7, #76
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL147
	movs	r0, #0
	b.w	kL148
kL147:
	addw	r0, r9, #3116
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL148:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL146:
	cmp	r0, #0
	beq.w	kL144
	subw	r0, r7, #88
	push	{r0}
	movw	r0, #10
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #76
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL149
	subw	r0, r7, #88
	push	{r0}
	subw	r0, r7, #84
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL150
	b.w	kL151
kL150:
	subw	r1, r7, #52
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL149:
	subw	r0, r7, #84
	push	{r0}
	subw	r0, r7, #84
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #88
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #13
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL152
	b.w	kL153
kL152:
	subw	r0, r7, #88
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	bne.w	kL154
	movs	r0, #0
	b.w	kL155
kL154:
	addw	r0, r9, #3116
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1023
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL155:
	cmp	r0, #0
	beq.w	kL156
	addw	r1, r9, #3116
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL159
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL160
	b.w	kL77
kL160:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL157:
	cmp	r1, #0
	beq.w	kL158
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL157
kL158:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL159:
	subw	r0, r7, #88
	ldr	r0, [r0]
	addw	r1, r9, #3116
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	b.w	kL161
kL156:
	subw	r0, r7, #88
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL162
	subw	r0, r7, #68
	push	{r0}
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #92
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL163:
	subw	r0, r7, #92
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #3116
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL165
	movs	r0, #0
	b.w	kL166
kL165:
	subw	r0, r7, #92
	ldr	r0, [r0]
	addw	r1, r9, #3116
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL167
	b.w	kL96
kL167:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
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
kL166:
	cmp	r0, #0
	beq.w	kL164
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
	b.w	kL163
kL164:
	subw	r0, r7, #96
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	addw	r0, r9, #3116
	push	{r0}
	subw	r0, r7, #92
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	mch
	add	sp, #16
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #96
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL168
	subw	r0, r7, #72
	push	{r0}
	subw	r0, r7, #72
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #20
	ldr	r0, [r0]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL169
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL170
	subw	r0, r7, #100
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
	subw	r0, r7, #100
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL171
	movw	r0, #58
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
kL171:
kL170:
	subw	r0, r7, #16
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL172
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #58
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
kL172:
	subw	r0, r7, #104
	push	{r0}
	addw	r0, r9, #3116
	push	{r0}
	subw	r0, r7, #92
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #104
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL173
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
kL173:
kL169:
kL168:
	addw	r0, r9, #3116
	movw	r1, #0
	str	r1, [r0]
	subw	r0, r7, #76
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL174
	b.w	kL144
kL174:
kL162:
kL161:
kL153:
	b.w	kL143
kL144:
	subw	r0, r7, #76
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL175
	subw	r0, r7, #80
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL175:
kL142:
	subw	r0, r7, #80
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL176
	subw	r0, r7, #76
	push	{r0}
	subw	r0, r7, #64
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #52
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL177
	b.w	kL138
kL177:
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
kL176:
	b.w	kL139
kL140:
	subw	r0, r7, #64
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
	subw	r0, r7, #20
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL178
	subw	r0, r7, #36
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL179
	subw	r0, r7, #108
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
	subw	r0, r7, #108
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL180
	movw	r0, #58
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
kL180:
kL179:
	subw	r0, r7, #72
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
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
kL178:
	subw	r0, r7, #72
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL181
	subw	r0, r7, #40
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL181:
kL136:
kL134:
kL130:
	subw	r0, r7, #60
	push	{r0}
	subw	r0, r7, #60
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL127
kL128:
	subw	r1, r7, #48
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL182
	movw	r0, #2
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
kL182:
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
	beq.w	kL183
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
kL183:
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
kL71:
	mov	sp, r7
	pop	{r7, pc}
kL132:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL151:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL96:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL110:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #22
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
kL113:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #48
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
kL138:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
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
kL92:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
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
kL77:
	movw	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
	.byte	103, 114, 101, 112, 58, 32, 117, 110, 107, 110, 111, 119, 110, 32, 111, 112
	.byte	116, 105, 111, 110, 32, 45, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 103, 114, 101, 112, 32, 91, 45, 105, 93
	.byte	32, 91, 45, 118, 93, 32, 91, 45, 110, 93, 32, 91, 45, 99, 93, 32
	.byte	112, 97, 116, 116, 101, 114, 110, 32, 102, 105, 108, 101, 46, 46, 46, 10
	.byte	0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121
	.byte	10, 0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 99, 97, 110, 110, 111, 116, 32, 111, 112, 101, 110, 10, 0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 114, 101, 97, 100, 32, 101, 114, 114, 111, 114, 10, 0
	.byte	0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
