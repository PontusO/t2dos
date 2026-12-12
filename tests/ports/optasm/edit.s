	.syntax unified
	.thumb
	.text
	.global	print
print:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL2
kL1:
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
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL2:
	push	{r0}
	movw	r1, #8447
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
	.global	append_int
append_int:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	str	r0, [r7, #-4]
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL4
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL7
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL9
kL8:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL5:
	cmp	r1, #0
	beq.w	kL6
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL5
kL6:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL7:
	movw	r0, #45
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
kL4:
	ldr	r0, [r7, #8]
	str	r0, [r7, #-8]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL10
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #0
	mov	r1, r0
	ldr	r0, [r7, #-8]
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL10:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL11
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL14
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL9
kL15:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL12:
	cmp	r1, #0
	beq.w	kL13
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL12
kL13:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL14:
	movw	r0, #48
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	b.w	kL16
kL11:
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	str	r0, [r1]
kL17:
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #10
	sdiv	r0, r1, r0
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL18
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #10
	muls	r0, r1
	pop	{r1}
	str	r0, [r1]
	b.w	kL17
kL18:
kL19:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL20
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL23
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL9
kL24:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL21:
	cmp	r1, #0
	beq.w	kL22
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL21
kL22:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL23:
	movw	r0, #48
	mov	r1, r0
	ldr	r0, [r7, #-8]
	mov	r2, r0
	ldr	r0, [r7, #-12]
	sdiv	r0, r2, r0
	adds	r0, r1, r0
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	str	r0, [r7, #-8]
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #10
	sdiv	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL19
kL20:
kL16:
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	subs	r0, r1, r0
kL3:
	mov	sp, r7
	pop	{r7, pc}
kL9:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	put_chunk
put_chunk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	str	r0, [r7, #-4]
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL26:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #8]
	cmp	r1, r0
	bge.w	kL27
	ldr	r0, [r7, #8]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	subs	r0, r1, r0
	str	r0, [r7, #-12]
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #512
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL28
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #512
	str	r0, [r1]
kL28:
	addw	r0, r9, #8
	movw	r1, #0
	str	r1, [r0]
	subw	r0, r7, #16
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL29:
	ldr	r0, [r7, #-16]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL30
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL33
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL35
kL34:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL31:
	cmp	r1, #0
	beq.w	kL32
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL31
kL32:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL33:
	ldr	r0, [r7, #12]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #-16]
	adds	r0, r1, r0
	addw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL37
kL36:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #16
	push	{r0}
	ldr	r0, [r7, #-16]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL29
kL30:
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL39
kL38:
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
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL26
kL27:
	ldr	r0, [r7, #-4]
kL25:
	mov	sp, r7
	pop	{r7, pc}
kL37:
	push	{r0}
	movw	r1, #8404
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
kL39:
	push	{r0}
	movw	r1, #8447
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
kL35:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	flush
flush:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1120]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL41
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1120]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL43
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
	addw	r0, r9, #1120
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	movw	r0, #0
kL40:
	mov	sp, r7
	pop	{r7, pc}
kL43:
	push	{r0}
	movw	r1, #8447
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
	.global	outc
outc:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1120]
	mov	r1, r0
	movw	r0, #4000
	cmp	r1, r0
	blt.w	kL45
	ldr	r0, [r7, #12]
	push	{r0}
	bl	flush
	add	sp, #4
kL45:
	ldr	r0, [r9, #1120]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL47
kL46:
	mov	r1, r0
	ldr	r0, [r7, #8]
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	addw	r0, r9, #1120
	push	{r0}
	ldr	r0, [r9, #1120]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	movw	r0, #0
kL44:
	mov	sp, r7
	pop	{r7, pc}
kL47:
	push	{r0}
	movw	r1, #8404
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
	.global	out
out:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL49:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #8]
	ldr	r0, [r0]
	cmp	r1, r0
	bge.w	kL50
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-4]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL52
kL51:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	outc
	add	sp, #8
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL49
kL50:
	movw	r0, #0
kL48:
	mov	sp, r7
	pop	{r7, pc}
kL52:
	push	{r0}
	movw	r1, #8404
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
	.global	outn
outn:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #4240
	adds	r0, r9, r0
	movw	r1, #0
	str	r1, [r0]
	movw	r0, #4240
	adds	r0, r9, r0
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	append_int
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #4240
	adds	r0, r9, r0
	push	{r0}
	bl	out
	add	sp, #8
kL53:
	mov	sp, r7
	pop	{r7, pc}
	.global	csi
csi:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #27
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #91
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	out
	add	sp, #8
kL54:
	mov	sp, r7
	pop	{r7, pc}
	.global	gotoxy
gotoxy:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r0, #27
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r0, #91
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #12]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	push	{r0}
	bl	outn
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r0, #59
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	push	{r0}
	bl	outn
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r0, #72
	push	{r0}
	bl	outc
	add	sp, #8
	movw	r0, #0
kL55:
	mov	sp, r7
	pop	{r7, pc}
	.global	pushstr
pushstr:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL57:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #8]
	ldr	r0, [r0]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL58
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL61
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL63
kL62:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL59:
	cmp	r1, #0
	beq.w	kL60
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL59
kL60:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL61:
	ldr	r0, [r7, #-4]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL65
kL64:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL57
kL58:
	movw	r0, #0
kL56:
	mov	sp, r7
	pop	{r7, pc}
kL65:
	push	{r0}
	movw	r1, #8404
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
kL63:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	msgstr
msgstr:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	pushstr
	add	sp, #8
kL66:
	mov	sp, r7
	pop	{r7, pc}
	.global	fnamestr
fnamestr:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL68:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r9, #1108]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL69
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL72
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL74
kL73:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL70:
	cmp	r1, #0
	beq.w	kL71
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL70
kL71:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL72:
	ldr	r0, [r7, #-4]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL76
kL75:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL68
kL69:
	movw	r0, #0
kL67:
	mov	sp, r7
	pop	{r7, pc}
kL76:
	push	{r0}
	movw	r1, #8404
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
kL74:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	tlen
tlen:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1044]
	mov	r1, r0
	ldr	r0, [r9, #1052]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r9, #1048]
	subs	r0, r1, r0
kL77:
	mov	sp, r7
	pop	{r7, pc}
	.global	at
at:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	mov	r1, r0
	ldr	r0, [r9, #1044]
	cmp	r1, r0
	bge.w	kL79
	ldr	r0, [r7, #8]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL81
kL80:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	b.w	kL78
kL79:
	ldr	r0, [r7, #8]
	mov	r1, r0
	ldr	r0, [r9, #1048]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL81
kL82:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
kL78:
	mov	sp, r7
	pop	{r7, pc}
kL81:
	push	{r0}
	movw	r1, #8404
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
	.global	gap_to
gap_to:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
kL84:
	ldr	r0, [r9, #1044]
	mov	r1, r0
	ldr	r0, [r7, #8]
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL85
	addw	r0, r9, #1048
	mov	r1, r0
	ldr	r0, [r9, #1048]
	mov	r2, r0
	movw	r0, #1
	subs	r0, r2, r0
	str	r0, [r1]
	addw	r0, r9, #1044
	mov	r1, r0
	ldr	r0, [r9, #1044]
	mov	r2, r0
	movw	r0, #1
	subs	r0, r2, r0
	str	r0, [r1]
	ldr	r0, [r9, #1048]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
kL86:
	push	{r0}
	ldr	r0, [r9, #1044]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
kL88:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	b.w	kL84
kL85:
kL89:
	ldr	r0, [r9, #1044]
	mov	r1, r0
	ldr	r0, [r7, #8]
	cmp	r1, r0
	bge.w	kL90
	ldr	r0, [r9, #1044]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
kL91:
	push	{r0}
	ldr	r0, [r9, #1048]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
kL92:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	addw	r0, r9, #1044
	push	{r0}
	ldr	r0, [r9, #1044]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1048
	push	{r0}
	ldr	r0, [r9, #1048]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL89
kL90:
	movw	r0, #0
kL83:
	mov	sp, r7
	pop	{r7, pc}
kL87:
	push	{r0}
	movw	r1, #8404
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
	.global	ins
ins:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1044]
	mov	r1, r0
	ldr	r0, [r9, #1048]
	cmp	r1, r0
	bne.w	kL94
	movw	r1, #9104
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8495
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL93
kL94:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	gap_to
	add	sp, #8
	ldr	r0, [r9, #1044]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL96
kL95:
	mov	r1, r0
	ldr	r0, [r7, #8]
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	addw	r0, r9, #1044
	push	{r0}
	ldr	r0, [r9, #1044]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1084
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	addw	r0, r9, #1096
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	str	r0, [r1]
	movw	r0, #1
kL93:
	mov	sp, r7
	pop	{r7, pc}
kL96:
	push	{r0}
	movw	r1, #8404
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
	.global	del
del:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL98
	movw	r0, #0
	b.w	kL97
kL98:
	ldr	r0, [r7, #8]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	blt.w	kL99
	movw	r0, #0
	b.w	kL97
kL99:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	gap_to
	add	sp, #8
	addw	r0, r9, #1048
	push	{r0}
	ldr	r0, [r9, #1048]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1056
	mov	r1, r0
	ldr	r0, [r7, #8]
	str	r0, [r1]
	addw	r0, r9, #1084
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	addw	r0, r9, #1096
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	str	r0, [r1]
	movw	r0, #1
kL97:
	mov	sp, r7
	pop	{r7, pc}
	.global	lstart
lstart:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
kL101:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL102
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	push	{r0}
	bl	at
	add	sp, #8
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL102
kL103:
	addw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL101
kL102:
	ldr	r0, [r7, #8]
kL100:
	mov	sp, r7
	pop	{r7, pc}
	.global	lend
lend:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	bl	tlen
	pop	{r1}
	str	r0, [r1]
kL105:
	ldr	r0, [r7, #8]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge.w	kL106
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	at
	add	sp, #8
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL106
kL107:
	addw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL105
kL106:
	ldr	r0, [r7, #8]
kL104:
	mov	sp, r7
	pop	{r7, pc}
	.global	cwidth
cwidth:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #12]
	mov	r1, r0
	movw	r0, #9
	cmp	r1, r0
	bne.w	kL109
	movw	r0, #8
	push	{r0}
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #8
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	subs	r0, r1, r0
	b.w	kL108
kL109:
	movw	r0, #1
kL108:
	mov	sp, r7
	pop	{r7, pc}
	.global	col_of
col_of:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL111:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #8]
	cmp	r1, r0
	bge.w	kL112
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	at
	add	sp, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL111
kL112:
	ldr	r0, [r7, #-8]
kL110:
	mov	sp, r7
	pop	{r7, pc}
	.global	pos_at_col
pos_at_col:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	bl	tlen
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL114:
	ldr	r0, [r7, #12]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge.w	kL115
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	at
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL115
kL116:
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #8]
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	bne.w	kL115
kL117:
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #12]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL114
kL115:
	ldr	r0, [r7, #12]
kL113:
	mov	sp, r7
	pop	{r7, pc}
	.global	up
up:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL119
	movw	r0, #0
	b.w	kL118
kL119:
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	push	{r0}
	bl	lstart
	add	sp, #8
	push	{r0}
	ldr	r0, [r9, #1060]
	push	{r0}
	bl	pos_at_col
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	movw	r0, #1
kL118:
	mov	sp, r7
	pop	{r7, pc}
	.global	down
down:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	blt.w	kL121
	movw	r0, #0
	b.w	kL120
kL121:
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	push	{r0}
	ldr	r0, [r9, #1060]
	push	{r0}
	bl	pos_at_col
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	movw	r0, #1
kL120:
	mov	sp, r7
	pop	{r7, pc}
	.global	more_below
more_below:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	bl	tlen
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #1064]
	str	r0, [r7, #-8]
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL123:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	bge.w	kL124
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	lend
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt.w	kL125
	movw	r0, #0
	b.w	kL122
kL125:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	str	r0, [r7, #-8]
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL123
kL124:
	movw	r0, #1
kL122:
	mov	sp, r7
	pop	{r7, pc}
	.global	sels
sels:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1096]
	mov	r1, r0
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge.w	kL127
	ldr	r0, [r9, #1096]
	b.w	kL126
kL127:
	ldr	r0, [r9, #1056]
kL126:
	mov	sp, r7
	pop	{r7, pc}
	.global	sele
sele:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1096]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #1096]
	mov	r1, r0
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge.w	kL129
	subw	r0, r7, #4
	mov	r1, r0
	ldr	r0, [r9, #1056]
	str	r0, [r1]
kL129:
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge.w	kL130
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL130:
	ldr	r0, [r7, #-4]
kL128:
	mov	sp, r7
	pop	{r7, pc}
	.global	tlineno
tlineno:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #1
	str	r0, [r7, #-4]
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL132:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge.w	kL133
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	at
	add	sp, #8
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	bne.w	kL134
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL134:
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL132
kL133:
	ldr	r0, [r7, #-4]
kL131:
	mov	sp, r7
	pop	{r7, pc}
	.global	scroll
scroll:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1056]
	mov	r1, r0
	ldr	r0, [r9, #1064]
	cmp	r1, r0
	bge.w	kL136
	addw	r0, r9, #1064
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL136:
	movw	r0, #0
	str	r0, [r7, #-4]
	subw	r0, r7, #8
	mov	r1, r0
	ldr	r0, [r9, #1064]
	str	r0, [r1]
kL137:
	movw	r0, #1
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL138
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	lend
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	bne.w	kL138
kL139:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	str	r0, [r7, #-8]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL137
kL138:
kL140:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	blt.w	kL141
	addw	r0, r9, #1064
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1064]
	push	{r0}
	bl	lend
	add	sp, #8
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL140
kL141:
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-12]
	mov	r1, r0
	ldr	r0, [r9, #1068]
	cmp	r1, r0
	bge.w	kL142
	addw	r0, r9, #1068
	mov	r1, r0
	ldr	r0, [r7, #-12]
	str	r0, [r1]
kL142:
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r9, #1068]
	mov	r1, r0
	ldr	r0, [r9, #1080]
	adds	r0, r1, r0
	pop	{r1}
	cmp	r1, r0
	blt.w	kL143
	addw	r0, r9, #1068
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	ldr	r0, [r9, #1080]
	subs	r0, r1, r0
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL143:
	ldr	r0, [r7, #-4]
kL135:
	mov	sp, r7
	pop	{r7, pc}
	.global	status
status:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1076]
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9116
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8507
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	addw	r0, r9, #3204
	movw	r1, #0
	str	r1, [r0]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL147
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL149
kL148:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL145:
	cmp	r1, #0
	beq.w	kL146
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL145
kL146:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL147:
	movw	r0, #32
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL150:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r9, #1108]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL151
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL154
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL149
kL155:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL152:
	cmp	r1, #0
	beq.w	kL153
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL152
kL153:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL154:
	ldr	r0, [r7, #-4]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL157
kL156:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL150
kL151:
	ldr	r0, [r9, #1084]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL158
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9128
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8510
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
kL158:
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9140
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8522
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	tlineno
	add	sp, #4
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9152
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8530
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9164
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8536
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	ldr	r0, [r9, #3204]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #2168]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL159
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL160:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r9, #2168]
	cmp	r1, r0
	blt.w	kL162
	movs	r0, #0
	b.w	kL163
kL162:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #250
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL163:
	cmp	r0, #0
	beq.w	kL169
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL166
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL149
kL167:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL164:
	cmp	r1, #0
	beq.w	kL165
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL164
kL165:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL166:
	ldr	r0, [r7, #-4]
	addw	r1, r9, #2168
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL157
kL168:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	str	r0, [r7, #-8]
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL160
kL161:
	b.w	kL169
kL159:
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	blt.w	kL170
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9176
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8540
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	b.w	kL171
kL170:
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9188
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8571
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
kL171:
	subw	r0, r7, #8
	mov	r1, r0
	ldr	r0, [r9, #3204]
	str	r0, [r1]
kL169:
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL172:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r9, #1080]
	mov	r2, r0
	movw	r0, #1
	subs	r0, r2, r0
	cmp	r1, r0
	bge.w	kL173
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	cmp	r1, r0
	bge.w	kL174
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL157
kL175:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	outc
	add	sp, #8
	b.w	kL176
kL174:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r0, #32
	push	{r0}
	bl	outc
	add	sp, #8
kL176:
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL172
kL173:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9200
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8634
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	movw	r0, #0
kL144:
	mov	sp, r7
	pop	{r7, pc}
kL157:
	push	{r0}
	movw	r1, #8404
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
kL149:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	draw
draw:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #56
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	scroll
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	movw	r0, #1
	negs	r0, r0
	str	r0, [r7, #-8]
	movw	r0, #1
	negs	r0, r0
	str	r0, [r7, #-12]
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	blt.w	kL178
	subw	r0, r7, #8
	push	{r0}
	bl	sels
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	bl	sele
	pop	{r1}
	str	r0, [r1]
kL178:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9212
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8637
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	subw	r0, r7, #16
	push	{r0}
	bl	tlen
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #1064]
	str	r0, [r7, #-20]
	movw	r0, #1
	str	r0, [r7, #-24]
	subw	r0, r7, #28
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL179:
	ldr	r0, [r7, #-28]
	mov	r1, r0
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	bge.w	kL180
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9224
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8642
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-24]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL181
	movw	r0, #0
	str	r0, [r7, #-32]
	movw	r0, #0
	str	r0, [r7, #-36]
	subw	r0, r7, #40
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL182:
	ldr	r0, [r7, #-20]
	mov	r1, r0
	ldr	r0, [r7, #-16]
	cmp	r1, r0
	bge.w	kL183
	subw	r0, r7, #40
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	at
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-40]
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL183
kL184:
	subw	r0, r7, #44
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-32]
	str	r0, [r7, #-48]
	movw	r0, #0
	str	r0, [r7, #-52]
	ldr	r0, [r7, #-20]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	cmp	r1, r0
	bge.w	kL185
	movs	r0, #0
	b.w	kL186
kL185:
	ldr	r0, [r7, #-20]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL186:
	cmp	r0, #0
	beq.w	kL187
	subw	r0, r7, #52
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL187:
	ldr	r0, [r7, #-52]
	mov	r1, r0
	ldr	r0, [r7, #-36]
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL188
	ldr	r0, [r7, #-52]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL189
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9236
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8644
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	b.w	kL190
kL189:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9248
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8647
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
kL190:
	subw	r0, r7, #36
	mov	r1, r0
	ldr	r0, [r7, #-52]
	str	r0, [r1]
kL188:
kL191:
	ldr	r0, [r7, #-48]
	push	{r0}
	ldr	r0, [r7, #-32]
	mov	r1, r0
	ldr	r0, [r7, #-44]
	adds	r0, r1, r0
	pop	{r1}
	cmp	r1, r0
	bge.w	kL192
	ldr	r0, [r7, #-48]
	mov	r1, r0
	ldr	r0, [r9, #1068]
	cmp	r1, r0
	bge.w	kL193
	movs	r0, #0
	b.w	kL194
kL193:
	ldr	r0, [r7, #-48]
	push	{r0}
	ldr	r0, [r9, #1068]
	mov	r1, r0
	ldr	r0, [r9, #1080]
	adds	r0, r1, r0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL194:
	cmp	r0, #0
	beq.w	kL195
	ldr	r0, [r7, #-40]
	mov	r1, r0
	movw	r0, #9
	cmp	r1, r0
	bne.w	kL196
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r0, #32
	push	{r0}
	bl	outc
	add	sp, #8
	b.w	kL197
kL196:
	ldr	r0, [r7, #-40]
	mov	r1, r0
	movw	r0, #32
	cmp	r1, r0
	bge.w	kL198
	movs	r0, #1
	b.w	kL199
kL198:
	ldr	r0, [r7, #-40]
	mov	r1, r0
	movw	r0, #127
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL199:
	cmp	r0, #0
	beq.w	kL200
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r0, #63
	push	{r0}
	bl	outc
	add	sp, #8
	b.w	kL201
kL200:
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	bl	outc
	add	sp, #8
kL201:
kL197:
kL195:
	subw	r0, r7, #48
	push	{r0}
	ldr	r0, [r7, #-48]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL191
kL192:
	ldr	r0, [r7, #-32]
	mov	r1, r0
	ldr	r0, [r7, #-44]
	adds	r0, r1, r0
	str	r0, [r7, #-32]
	subw	r0, r7, #20
	push	{r0}
	ldr	r0, [r7, #-20]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL182
kL183:
	ldr	r0, [r7, #-36]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL202
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9260
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8650
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
kL202:
	ldr	r0, [r7, #-20]
	mov	r1, r0
	ldr	r0, [r7, #-16]
	cmp	r1, r0
	blt.w	kL203
	subw	r0, r7, #24
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	b.w	kL205
kL203:
	subw	r0, r7, #20
	push	{r0}
	ldr	r0, [r7, #-20]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL204:
	b.w	kL205
kL181:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9272
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8653
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r0, #126
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9284
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8656
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
kL205:
	subw	r0, r7, #28
	push	{r0}
	ldr	r0, [r7, #-28]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL179
kL180:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	status
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	mov	r1, r0
	ldr	r0, [r9, #1068]
	subs	r0, r1, r0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9296
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8659
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	bl	flush
	add	sp, #4
	movw	r0, #0
kL177:
	mov	sp, r7
	pop	{r7, pc}
	.global	waitkey
waitkey:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #2
	blx	r8
	mov	sp, r4
	pop	{r4}
	pop	{r1}
	str	r0, [r1]
kL207:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #18
	blx	r8
	mov	sp, r4
	pop	{r4}
	cmp	r0, #0
	bne.w	kL208
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #2
	blx	r8
	mov	sp, r4
	pop	{r4}
	mov	r1, r0
	ldr	r0, [r7, #-4]
	subs	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #8]
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL207
	movw	r0, #1
	negs	r0, r0
	b.w	kL206
kL209:
	b.w	kL207
kL208:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #17
	blx	r8
	mov	sp, r4
	pop	{r4}
kL206:
	mov	sp, r7
	pop	{r7, pc}
	.global	letterkey
letterkey:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #65
	cmp	r1, r0
	bne.w	kL211
	movw	r0, #1000
	b.w	kL210
kL211:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #66
	cmp	r1, r0
	bne.w	kL212
	movw	r0, #1001
	b.w	kL210
kL212:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #67
	cmp	r1, r0
	bne.w	kL213
	movw	r0, #1002
	b.w	kL210
kL213:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #68
	cmp	r1, r0
	bne.w	kL214
	movw	r0, #1003
	b.w	kL210
kL214:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #72
	cmp	r1, r0
	bne.w	kL215
	movw	r0, #1004
	b.w	kL210
kL215:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #70
	cmp	r1, r0
	bne.w	kL216
	movw	r0, #1005
	b.w	kL210
kL216:
	movw	r0, #1009
kL210:
	mov	sp, r7
	pop	{r7, pc}
	.global	getkey
getkey:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	str	r0, [r7, #-4]
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL218:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #18
	blx	r8
	mov	sp, r4
	pop	{r4}
	cmp	r0, #0
	bne.w	kL219
	movw	r0, #5
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #4
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	mov	r1, r0
	ldr	r0, [r9, #1092]
	cmp	r1, r0
	beq.w	kL220
	movw	r0, #1010
	b.w	kL217
kL220:
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #3
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	b.w	kL218
kL219:
	subw	r0, r7, #4
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #17
	blx	r8
	mov	sp, r4
	pop	{r4}
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #27
	cmp	r1, r0
	beq.w	kL221
	ldr	r0, [r7, #-4]
	b.w	kL217
kL221:
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL222
	movw	r0, #27
	b.w	kL217
kL222:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #91
	cmp	r1, r0
	bne.w	kL223
	movs	r0, #0
	b.w	kL224
kL223:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #79
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL224:
	cmp	r0, #0
	beq.w	kL225
	movw	r0, #1009
	b.w	kL217
kL225:
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #48
	cmp	r1, r0
	bge.w	kL226
	movs	r0, #1
	b.w	kL227
kL226:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #57
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL227:
	cmp	r0, #0
	beq.w	kL228
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	letterkey
	add	sp, #4
	b.w	kL217
kL228:
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL229:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #48
	cmp	r1, r0
	bge.w	kL231
	movs	r0, #0
	b.w	kL232
kL231:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #57
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL232:
	cmp	r0, #0
	beq.w	kL230
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r0, r1, r0
	mov	r1, r0
	movw	r0, #48
	subs	r0, r1, r0
	str	r0, [r7, #-8]
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	b.w	kL229
kL230:
kL233:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #59
	cmp	r1, r0
	bne.w	kL235
	movs	r0, #1
	b.w	kL236
kL235:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #48
	cmp	r1, r0
	bge.w	kL237
	movs	r0, #0
	b.w	kL238
kL237:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #57
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL238:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL236:
	cmp	r0, #0
	beq.w	kL234
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	b.w	kL233
kL234:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #126
	cmp	r1, r0
	beq.w	kL239
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	letterkey
	add	sp, #4
	b.w	kL217
kL239:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	cmp	r1, r0
	bne.w	kL240
	movs	r0, #1
	b.w	kL241
kL240:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #7
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL241:
	cmp	r0, #0
	beq.w	kL242
	movw	r0, #1004
	b.w	kL217
kL242:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #4
	cmp	r1, r0
	bne.w	kL243
	movs	r0, #1
	b.w	kL244
kL243:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #8
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL244:
	cmp	r0, #0
	beq.w	kL245
	movw	r0, #1005
	b.w	kL217
kL245:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #3
	cmp	r1, r0
	bne.w	kL246
	movw	r0, #1008
	b.w	kL217
kL246:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #5
	cmp	r1, r0
	bne.w	kL247
	movw	r0, #1006
	b.w	kL217
kL247:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #6
	cmp	r1, r0
	bne.w	kL248
	movw	r0, #1007
	b.w	kL217
kL248:
	movw	r0, #1009
kL217:
	mov	sp, r7
	pop	{r7, pc}
	.global	term_size
term_size:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	str	r0, [r7, #-4]
	movw	r0, #0
	str	r0, [r7, #-8]
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #5
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #4
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1092
	mov	r1, r0
	ldr	r0, [r7, #-12]
	str	r0, [r1]
	addw	r0, r9, #1080
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #65535
	ands	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1072
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #16
	asr.w	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #1080]
	mov	r1, r0
	movw	r0, #20
	cmp	r1, r0
	bge.w	kL250
	addw	r0, r9, #1080
	mov	r1, r0
	movw	r0, #80
	str	r0, [r1]
kL250:
	ldr	r0, [r9, #1072]
	mov	r1, r0
	movw	r0, #4
	cmp	r1, r0
	bge.w	kL251
	addw	r0, r9, #1072
	mov	r1, r0
	movw	r0, #24
	str	r0, [r1]
kL251:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9308
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8664
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9320
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8673
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	bl	flush
	add	sp, #4
	movw	r0, #500
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r1, r0
	movw	r0, #27
	cmp	r1, r0
	beq.w	kL252
	movw	r0, #0
	b.w	kL249
kL252:
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r1, r0
	movw	r0, #91
	cmp	r1, r0
	beq.w	kL253
	movw	r0, #0
	b.w	kL249
kL253:
	movw	r0, #0
	str	r0, [r7, #-8]
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
kL254:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #48
	cmp	r1, r0
	bge.w	kL256
	movs	r0, #0
	b.w	kL257
kL256:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #57
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL257:
	cmp	r0, #0
	beq.w	kL255
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r0, r1, r0
	mov	r1, r0
	movw	r0, #48
	subs	r0, r1, r0
	str	r0, [r7, #-8]
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	b.w	kL254
kL255:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #59
	cmp	r1, r0
	beq.w	kL258
	movw	r0, #0
	b.w	kL249
kL258:
	movw	r0, #0
	str	r0, [r7, #-12]
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
kL259:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #48
	cmp	r1, r0
	bge.w	kL261
	movs	r0, #0
	b.w	kL262
kL261:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #57
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL262:
	cmp	r0, #0
	beq.w	kL260
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r0, r1, r0
	mov	r1, r0
	movw	r0, #48
	subs	r0, r1, r0
	str	r0, [r7, #-12]
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	b.w	kL259
kL260:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #82
	cmp	r1, r0
	beq.w	kL265
	movs	r0, #0
	b.w	kL266
kL265:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #4
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL266:
	cmp	r0, #0
	bne.w	kL263
	movs	r0, #0
	b.w	kL264
kL263:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #20
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL264:
	cmp	r0, #0
	beq.w	kL267
	addw	r0, r9, #1072
	mov	r1, r0
	ldr	r0, [r7, #-8]
	str	r0, [r1]
	addw	r0, r9, #1080
	mov	r1, r0
	ldr	r0, [r7, #-12]
	str	r0, [r1]
kL267:
	movw	r0, #0
kL249:
	mov	sp, r7
	pop	{r7, pc}
	.global	resized
resized:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r9, #1092
	push	{r0}
	movw	r0, #5
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #4
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1080
	push	{r0}
	ldr	r0, [r9, #1092]
	mov	r1, r0
	movw	r0, #65535
	ands	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1072
	push	{r0}
	ldr	r0, [r9, #1092]
	mov	r1, r0
	movw	r0, #16
	asr.w	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #1080]
	mov	r1, r0
	movw	r0, #20
	cmp	r1, r0
	bge.w	kL269
	addw	r0, r9, #1080
	mov	r1, r0
	movw	r0, #80
	str	r0, [r1]
kL269:
	ldr	r0, [r9, #1072]
	mov	r1, r0
	movw	r0, #4
	cmp	r1, r0
	bge.w	kL270
	addw	r0, r9, #1072
	mov	r1, r0
	movw	r0, #24
	str	r0, [r1]
kL270:
	addw	r0, r9, #1076
	push	{r0}
	ldr	r0, [r9, #1072]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1068
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	movw	r0, #0
kL268:
	mov	sp, r7
	pop	{r7, pc}
	.global	save
save:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #1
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
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL272
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9332
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8676
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	bl	fnamestr
	movw	r0, #0
	b.w	kL271
kL272:
	movw	r0, #0
	str	r0, [r7, #-8]
	subw	r0, r7, #12
	push	{r0}
	bl	tlen
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #1044]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL273
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	movw	r0, #0
	push	{r0}
	ldr	r0, [r9, #1044]
	push	{r0}
	bl	put_chunk
	add	sp, #16
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL273:
	ldr	r0, [r9, #1052]
	mov	r1, r0
	ldr	r0, [r9, #1048]
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL274
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	ldr	r0, [r9, #1048]
	push	{r0}
	ldr	r0, [r9, #1052]
	mov	r1, r0
	ldr	r0, [r9, #1048]
	subs	r0, r1, r0
	push	{r0}
	bl	put_chunk
	add	sp, #16
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL274:
	ldr	r0, [r7, #-4]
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
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL275
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9344
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8690
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	bl	fnamestr
	movw	r0, #0
	b.w	kL271
kL275:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	cmp	r1, r0
	beq.w	kL276
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9356
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8703
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9368
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8717
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9380
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8722
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movw	r0, #0
	b.w	kL271
kL276:
	addw	r0, r9, #1084
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9392
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8729
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9404
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8736
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movw	r0, #1
kL271:
	mov	sp, r7
	pop	{r7, pc}
	.global	isbas
isbas:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1108]
	mov	r1, r0
	movw	r0, #4
	cmp	r1, r0
	bge.w	kL278
	movw	r0, #0
	b.w	kL277
kL278:
	ldr	r0, [r9, #1108]
	mov	r1, r0
	movw	r0, #4
	subs	r0, r1, r0
	str	r0, [r7, #-4]
	ldr	r0, [r7, #-4]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL279:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	mov	r1, r0
	movw	r0, #46
	cmp	r1, r0
	beq.w	kL281
	movw	r0, #0
	b.w	kL277
kL281:
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL282:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #98
	cmp	r1, r0
	bne.w	kL283
	movs	r0, #0
	b.w	kL284
kL283:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #66
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL284:
	cmp	r0, #0
	beq.w	kL285
	movw	r0, #0
	b.w	kL277
kL285:
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #2
	adds	r0, r1, r0
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL286:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #97
	cmp	r1, r0
	bne.w	kL287
	movs	r0, #0
	b.w	kL288
kL287:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #65
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL288:
	cmp	r0, #0
	beq.w	kL289
	movw	r0, #0
	b.w	kL277
kL289:
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #3
	adds	r0, r1, r0
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL290:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #115
	cmp	r1, r0
	bne.w	kL291
	movs	r0, #0
	b.w	kL292
kL291:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #83
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL292:
	cmp	r0, #0
	beq.w	kL293
	movw	r0, #0
	b.w	kL277
kL293:
	movw	r0, #1
kL277:
	mov	sp, r7
	pop	{r7, pc}
kL280:
	push	{r0}
	movw	r1, #8404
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
	.global	runbas
runbas:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #12]
	push	{r0}
	bl	save
	add	sp, #4
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL295
	movw	r0, #0
	b.w	kL294
kL295:
	bl	isbas
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL296
	movw	r1, #9416
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8743
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL294
kL296:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9428
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8762
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9440
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8765
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9452
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8767
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	bl	flush
	add	sp, #4
	subw	r0, r7, #4
	push	{r0}
	movw	r1, #8787
	adds	r0, r9, r1
	movw	r1, #9848
	adds	r1, r9, r1
	str	r0, [r1]
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	movw	r1, #9852
	adds	r1, r9, r1
	str	r0, [r1]
	movw	r1, #8772
	adds	r0, r9, r1
	push	{r0}
	movs	r0, #2
	push	{r0}
	movw	r0, #9848
	adds	r0, r9, r0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #1
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	movw	r0, #2
	push	{r0}
	movw	r0, #7
	push	{r0}
	movw	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #19
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9464
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8793
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	out
	add	sp, #8
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL297
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9476
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8809
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	out
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	outn
	add	sp, #8
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9488
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8817
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	out
	add	sp, #8
kL297:
	ldr	r0, [r7, #8]
	push	{r0}
	bl	flush
	add	sp, #4
kL298:
	bl	getkey
	mov	r1, r0
	movw	r0, #1010
	cmp	r1, r0
	bne.w	kL299
	bl	resized
	b.w	kL298
kL299:
	movw	r0, #1
kL294:
	mov	sp, r7
	pop	{r7, pc}
	.global	lineend
lineend:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge.w	kL301
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL301:
	ldr	r0, [r7, #-4]
kL300:
	mov	sp, r7
	pop	{r7, pc}
	.global	clipput
clipput:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL303
	addw	r0, r9, #1124
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL303:
	ldr	r0, [r9, #1124]
	mov	r1, r0
	ldr	r0, [r7, #12]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #16]
	subs	r0, r1, r0
	str	r0, [r7, #-4]
	ldr	r0, [r7, #-4]
	push	{r0}
	movw	r0, #5276
	adds	r0, r9, r0
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL304
	ldr	r0, [r7, #-4]
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL308
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL310
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL310
kL307:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL305:
	cmp	r2, #0
	beq.w	kL306
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL305
kL306:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL309
kL308:
	mov	r0, r2
kL309:
kL304:
kL311:
	ldr	r0, [r7, #16]
	mov	r1, r0
	ldr	r0, [r7, #12]
	cmp	r1, r0
	bge.w	kL312
	ldr	r0, [r9, #1124]
	push	{r0}
	movw	r0, #5276
	adds	r0, r9, r0
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL313
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL316
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL310
kL317:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL314:
	cmp	r1, #0
	beq.w	kL315
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL314
kL315:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL316:
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	bl	at
	add	sp, #8
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	b.w	kL318
kL313:
	ldr	r0, [r9, #1124]
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL320
kL319:
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	bl	at
	add	sp, #8
	pop	{r1}
	movw	r2, #5276
	adds	r2, r9, r2
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
kL318:
	addw	r0, r9, #1124
	push	{r0}
	ldr	r0, [r9, #1124]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r7, #16
	push	{r0}
	ldr	r0, [r7, #16]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL311
kL312:
	movw	r0, #1
kL302:
	mov	sp, r7
	pop	{r7, pc}
kL320:
	push	{r0}
	movw	r1, #8404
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
kL310:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	cutk
cutk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	str	r0, [r7, #-4]
	movw	r0, #0
	str	r0, [r7, #-8]
	ldr	r0, [r7, #8]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL322
	addw	r0, r9, #1100
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL323
kL322:
	addw	r0, r9, #1100
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL323:
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	blt.w	kL324
	subw	r0, r7, #4
	push	{r0}
	bl	sels
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	bl	sele
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	b.w	kL325
kL324:
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	lineend
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
kL325:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	cmp	r1, r0
	bne.w	kL326
	movw	r1, #9500
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8819
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL321
kL326:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	clipput
	add	sp, #16
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL327
	movw	r0, #0
	b.w	kL321
kL327:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	gap_to
	add	sp, #8
	addw	r0, r9, #1048
	push	{r0}
	ldr	r0, [r9, #1048]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	mov	r2, r0
	ldr	r0, [r7, #-4]
	subs	r0, r2, r0
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1056
	mov	r1, r0
	ldr	r0, [r7, #-4]
	str	r0, [r1]
	addw	r0, r9, #1084
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	addw	r0, r9, #1096
	mov	r1, r0
	movw	r0, #1
	negs	r0, r0
	str	r0, [r1]
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9512
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8834
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r9, #1124]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9524
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8839
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movw	r0, #1
kL321:
	mov	sp, r7
	pop	{r7, pc}
	.global	copyk
copyk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	str	r0, [r7, #-4]
	movw	r0, #0
	str	r0, [r7, #-8]
	ldr	r0, [r7, #8]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL329
	addw	r0, r9, #1100
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL330
kL329:
	addw	r0, r9, #1100
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL330:
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	blt.w	kL331
	subw	r0, r7, #4
	push	{r0}
	bl	sels
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	bl	sele
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	b.w	kL332
kL331:
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	lineend
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
kL332:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	cmp	r1, r0
	bne.w	kL333
	movw	r1, #9536
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8846
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL328
kL333:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	clipput
	add	sp, #16
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL334
	movw	r0, #0
	b.w	kL328
kL334:
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	blt.w	kL335
	addw	r0, r9, #1096
	push	{r0}
	movw	r0, #1
	negs	r0, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL336
kL335:
	addw	r0, r9, #1056
	mov	r1, r0
	ldr	r0, [r7, #-8]
	str	r0, [r1]
kL336:
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9548
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8862
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r9, #1124]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9560
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8870
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movw	r0, #1
kL328:
	mov	sp, r7
	pop	{r7, pc}
	.global	pastek
pastek:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r9, #1124]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL338
	movw	r1, #9572
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8877
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL337
kL338:
	ldr	r0, [r9, #1124]
	push	{r0}
	ldr	r0, [r9, #1048]
	mov	r1, r0
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL339
	movw	r1, #9584
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8894
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL337
kL339:
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL340:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r9, #1124]
	cmp	r1, r0
	bge.w	kL341
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL343
kL342:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	ins
	add	sp, #8
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL340
kL341:
	movw	r0, #1
kL337:
	mov	sp, r7
	pop	{r7, pc}
kL343:
	push	{r0}
	movw	r1, #8404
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
	.global	promptk
promptk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #0
	str	r0, [r7, #-4]
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL345:
	movw	r0, #1
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL346
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1076]
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9596
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8906
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9608
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8909
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	out
	add	sp, #8
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL347:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r9, #1128]
	cmp	r1, r0
	bge.w	kL348
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-8]
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL350
kL349:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	outc
	add	sp, #8
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL347
kL348:
	ldr	r0, [r7, #12]
	push	{r0}
	bl	flush
	add	sp, #4
	subw	r0, r7, #4
	push	{r0}
	bl	getkey
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1010
	cmp	r1, r0
	bne.w	kL351
	bl	resized
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9620
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8911
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	draw
	add	sp, #8
	b.w	kL345
kL351:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #13
	cmp	r1, r0
	bne.w	kL352
	movs	r0, #1
	b.w	kL353
kL352:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL353:
	cmp	r0, #0
	beq.w	kL354
	movw	r0, #1
	b.w	kL344
kL354:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #27
	cmp	r1, r0
	bne.w	kL359
	movs	r0, #1
	b.w	kL360
kL359:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #3
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL360:
	cmp	r0, #0
	beq.w	kL357
	movs	r0, #1
	b.w	kL358
kL357:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #24
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL358:
	cmp	r0, #0
	beq.w	kL355
	movs	r0, #1
	b.w	kL356
kL355:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #7
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL356:
	cmp	r0, #0
	beq.w	kL361
	movw	r0, #0
	b.w	kL344
kL361:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #127
	cmp	r1, r0
	bne.w	kL362
	movs	r0, #1
	b.w	kL363
kL362:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #8
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL363:
	cmp	r0, #0
	beq.w	kL364
	ldr	r0, [r9, #1128]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL366
	addw	r0, r9, #1128
	push	{r0}
	ldr	r0, [r9, #1128]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL365:
	b.w	kL345
kL364:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #32
	cmp	r1, r0
	bge.w	kL369
	movs	r0, #0
	b.w	kL370
kL369:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #127
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL370:
	cmp	r0, #0
	bne.w	kL367
	movs	r0, #0
	b.w	kL368
kL367:
	ldr	r0, [r9, #1128]
	mov	r1, r0
	movw	r0, #62
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL368:
	cmp	r0, #0
	beq.w	kL345
	ldr	r0, [r9, #1128]
	push	{r0}
	movw	r0, #6312
	adds	r0, r9, r0
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL372
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL375
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL377
kL376:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL373:
	cmp	r1, #0
	beq.w	kL374
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL373
kL374:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL375:
	ldr	r0, [r7, #-4]
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	b.w	kL378
kL372:
	ldr	r0, [r9, #1128]
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL350
kL379:
	mov	r1, r0
	ldr	r0, [r7, #-4]
	movw	r2, #6312
	adds	r2, r9, r2
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
kL378:
	addw	r0, r9, #1128
	push	{r0}
	ldr	r0, [r9, #1128]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL371:
kL366:
	b.w	kL345
kL346:
	movw	r0, #0
kL344:
	mov	sp, r7
	pop	{r7, pc}
kL350:
	push	{r0}
	movw	r1, #8404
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
kL377:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	findfrom
findfrom:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	bl	tlen
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #1128]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL381
	movw	r0, #1
	negs	r0, r0
	b.w	kL380
kL381:
	subw	r0, r7, #8
	mov	r1, r0
	ldr	r0, [r7, #8]
	str	r0, [r1]
kL382:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r9, #1128]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	beq.w	kL383
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL384:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	ldr	r0, [r9, #1128]
	cmp	r1, r0
	bge.w	kL385
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	adds	r0, r1, r0
	push	{r0}
	bl	at
	add	sp, #8
	push	{r0}
	ldr	r0, [r7, #-12]
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL387
kL386:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	bne.w	kL385
kL388:
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL384
kL385:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	ldr	r0, [r9, #1128]
	cmp	r1, r0
	bne.w	kL389
	ldr	r0, [r7, #-8]
	b.w	kL380
kL389:
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL382
kL383:
	movw	r0, #1
	negs	r0, r0
kL380:
	mov	sp, r7
	pop	{r7, pc}
kL387:
	push	{r0}
	movw	r1, #8404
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
	.global	findk
findk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r1, #9632
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8914
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	promptk
	add	sp, #12
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL391
	movw	r1, #9644
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8921
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movw	r0, #0
	b.w	kL390
kL391:
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	push	{r0}
	bl	findfrom
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL392
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	findfrom
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL392:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL393
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9656
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8931
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL394:
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r9, #1128]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL395
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL398
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL400
kL399:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL396:
	cmp	r1, #0
	beq.w	kL397
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL396
kL397:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL398:
	ldr	r0, [r7, #-8]
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL402
kL401:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL394
kL395:
	movw	r0, #0
	b.w	kL390
kL393:
	addw	r0, r9, #1056
	mov	r1, r0
	ldr	r0, [r7, #-4]
	str	r0, [r1]
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	movw	r0, #1
kL390:
	mov	sp, r7
	pop	{r7, pc}
kL402:
	push	{r0}
	movw	r1, #8404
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
kL400:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	newline
newline:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	movw	r0, #0
	str	r0, [r7, #-8]
	movw	r0, #7348
	adds	r0, r9, r0
	movw	r1, #0
	str	r1, [r0]
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #18
	blx	r8
	mov	sp, r4
	pop	{r4}
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL404
kL405:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL406
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #63
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	bne.w	kL406
kL407:
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	adds	r0, r1, r0
	push	{r0}
	bl	at
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #32
	cmp	r1, r0
	bne.w	kL408
	movs	r0, #1
	b.w	kL409
kL408:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #9
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL409:
	cmp	r0, #0
	beq.w	kL406
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL413
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL415
kL414:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL411:
	cmp	r1, #0
	beq.w	kL412
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL411
kL412:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL413:
	ldr	r0, [r7, #-12]
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL405
kL410:
	b.w	kL406
kL416:
	b.w	kL405
kL406:
kL404:
	ldr	r0, [r7, #8]
	push	{r0}
	movw	r0, #10
	push	{r0}
	bl	ins
	add	sp, #8
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL417
	movw	r0, #0
	b.w	kL403
kL417:
	subw	r0, r7, #16
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL418:
	ldr	r0, [r7, #-16]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	cmp	r1, r0
	bge.w	kL419
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #-16]
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL421
kL420:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	ins
	add	sp, #8
	subw	r0, r7, #16
	push	{r0}
	ldr	r0, [r7, #-16]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL418
kL419:
	movw	r0, #1
kL403:
	mov	sp, r7
	pop	{r7, pc}
kL421:
	push	{r0}
	movw	r1, #8404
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
kL415:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	dispatch
dispatch:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1010
	cmp	r1, r0
	bne.w	kL423
	bl	resized
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9668
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8943
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	movw	r0, #0
	b.w	kL422
kL423:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #24
	cmp	r1, r0
	bne.w	kL424
	movs	r0, #0
	b.w	kL425
kL424:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #17
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL425:
	cmp	r0, #0
	beq.w	kL426
	addw	r0, r9, #1088
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL426:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1009
	cmp	r1, r0
	beq.w	kL427
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
kL427:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #24
	cmp	r1, r0
	bne.w	kL428
	movs	r0, #1
	b.w	kL429
kL428:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #17
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL429:
	cmp	r0, #0
	beq.w	kL430
	ldr	r0, [r9, #1084]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL431
	movs	r0, #0
	b.w	kL432
kL431:
	ldr	r0, [r9, #1088]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL432:
	cmp	r0, #0
	beq.w	kL433
	movw	r1, #9680
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8946
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	addw	r0, r9, #1088
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL434
kL433:
	movw	r0, #1
	b.w	kL422
kL434:
kL430:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #15
	cmp	r1, r0
	bne.w	kL435
	movs	r0, #1
	b.w	kL436
kL435:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #19
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL436:
	cmp	r0, #0
	beq.w	kL437
	ldr	r0, [r7, #16]
	push	{r0}
	bl	save
	add	sp, #4
kL437:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #18
	cmp	r1, r0
	bne.w	kL438
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	runbas
	add	sp, #8
kL438:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #6
	cmp	r1, r0
	bne.w	kL439
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	bl	findk
	add	sp, #8
kL439:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #2
	cmp	r1, r0
	bne.w	kL440
	ldr	r0, [r9, #1096]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	blt.w	kL441
	addw	r0, r9, #1096
	mov	r1, r0
	movw	r0, #1
	negs	r0, r0
	str	r0, [r1]
	movw	r1, #9692
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8983
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	b.w	kL442
kL441:
	addw	r0, r9, #1096
	mov	r1, r0
	ldr	r0, [r9, #1056]
	str	r0, [r1]
	movw	r1, #9704
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8996
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
kL442:
kL440:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #11
	cmp	r1, r0
	bne.w	kL443
	movw	r0, #0
	str	r0, [r7, #-4]
	ldr	r0, [r9, #1116]
	mov	r1, r0
	movw	r0, #11
	cmp	r1, r0
	bne.w	kL444
	ldr	r0, [r9, #1100]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL445
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL445:
kL444:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	cutk
	add	sp, #8
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL443:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #3
	cmp	r1, r0
	bne.w	kL446
	movw	r0, #0
	str	r0, [r7, #-8]
	ldr	r0, [r9, #1116]
	mov	r1, r0
	movw	r0, #3
	cmp	r1, r0
	bne.w	kL447
	ldr	r0, [r9, #1100]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL448
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL448:
kL447:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	copyk
	add	sp, #8
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL446:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #21
	cmp	r1, r0
	bne.w	kL449
	ldr	r0, [r7, #16]
	push	{r0}
	bl	pastek
	add	sp, #4
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL449:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #13
	cmp	r1, r0
	bne.w	kL450
	ldr	r0, [r7, #16]
	push	{r0}
	bl	newline
	add	sp, #4
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL450:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	bne.w	kL451
	ldr	r0, [r9, #1112]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL452
	ldr	r0, [r7, #16]
	push	{r0}
	bl	newline
	add	sp, #4
kL452:
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL451:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #127
	cmp	r1, r0
	bne.w	kL453
	movs	r0, #1
	b.w	kL454
kL453:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #8
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL454:
	cmp	r0, #0
	beq.w	kL455
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL456
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	push	{r0}
	bl	del
	add	sp, #8
kL456:
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL455:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1008
	cmp	r1, r0
	bne.w	kL457
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	del
	add	sp, #8
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL457:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #9
	cmp	r1, r0
	bne.w	kL460
	movs	r0, #1
	b.w	kL461
kL460:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #32
	cmp	r1, r0
	bge.w	kL462
	movs	r0, #0
	b.w	kL463
kL462:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #127
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL463:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL461:
	cmp	r0, #0
	beq.w	kL458
	movs	r0, #1
	b.w	kL459
kL458:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #128
	cmp	r1, r0
	bge.w	kL464
	movs	r0, #0
	b.w	kL465
kL464:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #256
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL465:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL459:
	cmp	r0, #0
	beq.w	kL466
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	ins
	add	sp, #8
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL466:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1003
	cmp	r1, r0
	bne.w	kL467
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL468
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL468:
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL467:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1002
	cmp	r1, r0
	bne.w	kL469
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge.w	kL470
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r9, #1056]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL470:
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL469:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1000
	cmp	r1, r0
	bne.w	kL471
	ldr	r0, [r7, #16]
	push	{r0}
	bl	up
	add	sp, #4
kL471:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1001
	cmp	r1, r0
	bne.w	kL472
	ldr	r0, [r7, #16]
	push	{r0}
	bl	down
	add	sp, #4
kL472:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1004
	cmp	r1, r0
	bne.w	kL473
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1060
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL473:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1005
	cmp	r1, r0
	bne.w	kL474
	addw	r0, r9, #1056
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #1060
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL474:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1006
	cmp	r1, r0
	bne.w	kL475
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL476:
	ldr	r0, [r7, #-12]
	mov	r1, r0
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL477
	ldr	r0, [r7, #16]
	push	{r0}
	bl	up
	add	sp, #4
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL477
kL478:
	ldr	r0, [r9, #1064]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL479
	addw	r0, r9, #1064
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1064]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	push	{r0}
	bl	lstart
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
kL479:
	subw	r0, r7, #12
	push	{r0}
	ldr	r0, [r7, #-12]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL476
kL477:
kL475:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1007
	cmp	r1, r0
	bne.w	kL480
	subw	r0, r7, #16
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL481:
	ldr	r0, [r7, #-16]
	mov	r1, r0
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL482
	ldr	r0, [r7, #16]
	push	{r0}
	bl	down
	add	sp, #4
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL482
kL483:
	ldr	r0, [r7, #16]
	push	{r0}
	bl	more_below
	add	sp, #4
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL484
	addw	r0, r9, #1064
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1064]
	push	{r0}
	bl	lend
	add	sp, #8
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL484:
	subw	r0, r7, #16
	push	{r0}
	ldr	r0, [r7, #-16]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL481
kL482:
kL480:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #13
	cmp	r1, r0
	bne.w	kL485
	addw	r0, r9, #1112
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL486
kL485:
	addw	r0, r9, #1112
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL486:
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #1009
	cmp	r1, r0
	beq.w	kL487
	addw	r0, r9, #1116
	mov	r1, r0
	ldr	r0, [r7, #8]
	str	r0, [r1]
kL487:
	movw	r0, #0
kL422:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	movw	r3, #9856
	adds	r3, r9, r3
	str	r1, [r3]
	movw	r3, #9860
	adds	r3, r9, r3
	str	r2, [r3]
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #48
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
	bne.w	kL488
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
kL488:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	movw	r2, #9864
	adds	r2, r9, r2
	str	r0, [r2]
	movw	r1, #0
	movt	r1, #16
	movw	r2, #9868
	adds	r2, r9, r2
	str	r1, [r2]
	addw	r1, r9, #8
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #20
	str	r0, [r1, #8]
	addw	r1, r9, #1132
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #1144
	str	r0, [r1, #8]
	addw	r1, r9, #2168
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #2180
	str	r0, [r1, #8]
	addw	r1, r9, #3204
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #3216
	str	r0, [r1, #8]
	movw	r1, #4240
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #4252
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r1, #5276
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #5288
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r1, #6312
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #6324
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r1, #7348
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #7360
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r0, #4
	push	{r0}
	movw	r0, #0
	push	{r0}
	movw	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #19
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #9856
	adds	r0, r9, r0
	ldr	r0, [r0]
	mov	r1, r0
	movw	r0, #2
	cmp	r1, r0
	bge.w	kL490
	movw	r1, #9716
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9005
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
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
kL490:
	addw	r0, r9, #1108
	push	{r0}
	movw	r0, #1
	movw	r1, #9856
	adds	r1, r9, r1
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL491
	movw	r1, #9860
	adds	r1, r9, r1
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #1132
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL492:
	cmp	r0, r5
	blo.w	kL493
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL494
	add	r0, #1
	mov	r2, r5
	b.w	kL498
kL493:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL494
	add	r0, #1
	b.w	kL492
kL494:
	mov	r1, r0
	movw	r0, #0
kL495:
	cmp	r0, r1
	bhs.w	kL496
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL495
kL496:
	addw	r2, r9, #1132
	str	r0, [r2]
	b.w	kL497
kL491:
	movw	r0, #65535
	movt	r0, #65535
kL497:
	pop	{r1}
	str	r0, [r1]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL501
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL503
kL502:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL499:
	cmp	r1, #0
	beq.w	kL500
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL499
kL500:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL501:
	movw	r0, #0
	addw	r1, r9, #1132
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r0, r9, #1104
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL504:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL505:
	cmp	r1, r2
	bhs.w	kL506
	str	r3, [r1]
	add	r1, #4
	b.w	kL505
kL506:
	str	r0, [r7, #-8]
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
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
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bne.w	kL507
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL509
kL508:
	subw	r1, r7, #8
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	beq.w	kL510
	movw	r1, #9728
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9023
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1108]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL498
kL511:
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
	movw	r1, #9740
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9030
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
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
kL510:
	addw	r0, r9, #1104
	push	{r0}
	movw	r0, #0
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL509
kL512:
	subw	r1, r7, #8
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	b.w	kL513
kL507:
	movw	r1, #9752
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9047
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
kL513:
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	ldr	r0, [r9, #1104]
	mov	r1, r0
	movw	r0, #0
	movt	r0, #4
	adds	r0, r1, r0
	mov	r1, r0
	movw	r0, #0
	movt	r0, #1
	adds	r0, r1, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	movw	r2, #9864
	adds	r2, r9, r2
	ldr	r2, [r2]
	cmp	r1, r2
	bne.w	kL514
	addw	r1, r9, #4
	ldr	r1, [r1]
	movw	r2, #9864
	adds	r2, r9, r2
	ldr	r2, [r2]
	movw	r3, #9868
	adds	r3, r9, r3
	ldr	r3, [r3]
	adds	r2, r2, r3
	cmp	r1, r2
	bne.w	kL514
	push	{r0}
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
	cmp	r0, #0
	beq.w	kL515
	pop	{r1}
	adds	r0, r0, #7
	bic.w	r0, r0, #7
	adds	r2, r0, r1
	addw	r3, r9, #0
	str	r0, [r3]
	movw	r3, #9864
	adds	r3, r9, r3
	str	r0, [r3]
	movw	r3, #9868
	adds	r3, r9, r3
	str	r1, [r3]
	addw	r3, r9, #4
	str	r2, [r3]
	mov	r0, r1
	b.w	kL516
kL514:
	movw	r0, #2
	push	{r0}
	movw	r1, #9872
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #44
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
kL515:
	movw	r0, #2
	push	{r0}
	movw	r1, #9916
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #43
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
kL516:
	ldr	r0, [r9, #0]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #272
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL517:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL518:
	cmp	r1, r2
	bhs.w	kL519
	str	r3, [r1]
	add	r1, #4
	b.w	kL518
kL519:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-16]
	ldr	r0, [r9, #0]
	movw	r1, #272
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL520:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL521:
	cmp	r1, r2
	bhs.w	kL522
	str	r3, [r1]
	add	r1, #4
	b.w	kL521
kL522:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-20]
	addw	r0, r9, #1052
	push	{r0}
	ldr	r0, [r9, #1104]
	mov	r1, r0
	movw	r0, #0
	movt	r0, #4
	adds	r0, r1, r0
	subw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL526
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL503
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL503
kL525:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL523:
	cmp	r2, #0
	beq.w	kL524
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL523
kL524:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL527
kL526:
	mov	r0, r2
kL527:
	pop	{r1}
	str	r0, [r1]
	movw	r0, #4096
	subw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL531
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL503
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL503
kL530:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL528:
	cmp	r2, #0
	beq.w	kL529
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL528
kL529:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL532
kL531:
	mov	r0, r2
kL532:
	addw	r0, r9, #1044
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	ldr	r0, [r9, #1104]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL533
	subw	r0, r7, #24
	push	{r0}
	addw	r0, r9, #1132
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
	ldr	r0, [r7, #-24]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL534
	movw	r1, #9764
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9056
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1108]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL498
kL535:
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
	movw	r1, #9776
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9075
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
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
kL534:
	ldr	r0, [r9, #0]
	str	r0, [r7, #-28]
	ldr	r0, [r9, #0]
	movw	r1, #512
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL536:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL537:
	cmp	r1, r2
	bhs.w	kL538
	str	r3, [r1]
	add	r1, #4
	b.w	kL537
kL538:
	subw	r1, r7, #32
	str	r0, [r1]
kL539:
	ldr	r0, [r9, #1044]
	mov	r1, r0
	ldr	r0, [r9, #1104]
	cmp	r1, r0
	bge.w	kL540
	ldr	r0, [r9, #1104]
	mov	r1, r0
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	str	r0, [r7, #-36]
	ldr	r0, [r7, #-36]
	mov	r1, r0
	movw	r0, #512
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL541
	subw	r0, r7, #36
	mov	r1, r0
	movw	r0, #512
	str	r0, [r1]
kL541:
	subw	r0, r7, #40
	push	{r0}
	ldr	r0, [r7, #-24]
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	ldr	r0, [r7, #-36]
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #512
	movt	r1, #0
	cmp	r0, r1
	bhi.w	kL543
kL542:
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
	ldr	r0, [r7, #-40]
	mov	r1, r0
	movw	r0, #1
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL540
kL544:
	subw	r0, r7, #44
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL545:
	ldr	r0, [r7, #-44]
	mov	r1, r0
	ldr	r0, [r7, #-40]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL539
	ldr	r0, [r9, #1044]
	subw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL548
kL547:
	push	{r0}
	ldr	r0, [r7, #-44]
	movw	r1, #512
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL550
kL549:
	subw	r1, r7, #32
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	pop	{r1}
	subw	r2, r7, #16
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	addw	r0, r9, #1044
	push	{r0}
	ldr	r0, [r9, #1044]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #44
	push	{r0}
	ldr	r0, [r7, #-44]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL545
kL546:
	b.w	kL539
kL540:
	subw	r1, r7, #28
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	ldr	r0, [r7, #-24]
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
kL533:
	addw	r0, r9, #1048
	mov	r1, r0
	ldr	r0, [r9, #1052]
	str	r0, [r1]
	addw	r0, r9, #1056
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1060
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1064
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1068
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1084
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1088
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1112
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1116
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1096
	mov	r1, r0
	movw	r0, #1
	negs	r0, r0
	str	r0, [r1]
	addw	r0, r9, #1124
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1100
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	addw	r0, r9, #1128
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9788
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9077
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	term_size
	add	sp, #4
	addw	r0, r9, #1076
	push	{r0}
	ldr	r0, [r9, #1072]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL551:
	movw	r0, #1
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL552
	ldr	r0, [r7, #-16]
	push	{r0}
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	draw
	add	sp, #8
	subw	r0, r7, #48
	push	{r0}
	bl	getkey
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-16]
	push	{r0}
	ldr	r0, [r7, #-20]
	push	{r0}
	ldr	r0, [r7, #-48]
	push	{r0}
	bl	dispatch
	add	sp, #12
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	bne.w	kL552
kL553:
	b.w	kL551
kL552:
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9800
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9084
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9812
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9087
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9824
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9089
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9836
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9096
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	flush
	add	sp, #4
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
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	movw	r0, #0
kL489:
	mov	sp, r7
	pop	{r7, pc}
kL509:
	push	{r0}
	movw	r1, #8404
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
kL550:
	push	{r0}
	movw	r1, #8404
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #512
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
kL548:
	push	{r0}
	movw	r1, #8404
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
kL543:
	push	{r0}
	movw	r1, #8447
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #512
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
kL498:
	push	{r0}
	movw	r1, #8447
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
kL503:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
	.byte	98, 117, 102, 102, 101, 114, 32, 102, 117, 108, 108, 0
	.byte	55, 109, 0
	.byte	32, 91, 109, 111, 100, 105, 102, 105, 101, 100, 93, 0
	.byte	32, 32, 108, 105, 110, 101, 32, 0
	.byte	32, 99, 111, 108, 32, 0
	.byte	32, 32, 32, 0
	.byte	94, 75, 32, 99, 117, 116, 32, 32, 94, 67, 32, 99, 111, 112, 121, 32
	.byte	32, 94, 66, 32, 99, 108, 101, 97, 114, 32, 109, 97, 114, 107, 0
	.byte	94, 79, 32, 115, 97, 118, 101, 32, 94, 88, 32, 113, 117, 105, 116, 32
	.byte	94, 82, 32, 114, 117, 110, 32, 94, 70, 32, 102, 105, 110, 100, 32, 94
	.byte	66, 32, 109, 97, 114, 107, 32, 94, 75, 32, 99, 117, 116, 32, 94, 67
	.byte	32, 99, 111, 112, 121, 32, 94, 85, 32, 112, 97, 115, 116, 101, 0
	.byte	48, 109, 0
	.byte	63, 50, 53, 108, 0
	.byte	75, 0
	.byte	55, 109, 0
	.byte	48, 109, 0
	.byte	48, 109, 0
	.byte	50, 109, 0
	.byte	48, 109, 0
	.byte	63, 50, 53, 104, 0
	.byte	57, 57, 57, 59, 57, 57, 57, 72, 0
	.byte	54, 110, 0
	.byte	99, 97, 110, 110, 111, 116, 32, 119, 114, 105, 116, 101, 32, 0
	.byte	99, 97, 110, 110, 111, 116, 32, 115, 97, 118, 101, 32, 0
	.byte	119, 114, 105, 116, 101, 32, 101, 114, 114, 111, 114, 58, 32, 0
	.byte	32, 111, 102, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	115, 97, 118, 101, 100, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	94, 82, 32, 114, 117, 110, 115, 32, 46, 98, 97, 115, 32, 102, 105, 108
	.byte	101, 115, 0
	.byte	50, 74, 0
	.byte	72, 0
	.byte	63, 50, 53, 104, 0
	.byte	47, 98, 105, 110, 47, 98, 97, 115, 105, 99, 46, 98, 105, 110, 0
	.byte	98, 97, 115, 105, 99, 0
	.byte	13, 10, 80, 114, 101, 115, 115, 32, 97, 110, 121, 32, 107, 101, 121, 0
	.byte	32, 40, 101, 120, 105, 116, 32, 0
	.byte	41, 0
	.byte	110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 99, 117, 116, 0
	.byte	99, 117, 116, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 99, 111, 112, 121, 0
	.byte	99, 111, 112, 105, 101, 100, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 112, 97, 115, 116, 101
	.byte	0
	.byte	98, 117, 102, 102, 101, 114, 32, 102, 117, 108, 108, 0
	.byte	48, 109, 0
	.byte	75, 0
	.byte	50, 74, 0
	.byte	102, 105, 110, 100, 58, 32, 0
	.byte	99, 97, 110, 99, 101, 108, 108, 101, 100, 0
	.byte	110, 111, 116, 32, 102, 111, 117, 110, 100, 58, 32, 0
	.byte	50, 74, 0
	.byte	117, 110, 115, 97, 118, 101, 100, 32, 99, 104, 97, 110, 103, 101, 115, 44
	.byte	32, 112, 114, 101, 115, 115, 32, 97, 103, 97, 105, 110, 32, 116, 111, 32
	.byte	113, 117, 105, 116, 0
	.byte	109, 97, 114, 107, 32, 99, 108, 101, 97, 114, 101, 100, 0
	.byte	109, 97, 114, 107, 32, 115, 101, 116, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 101, 100, 105, 116, 32, 102, 105, 108, 101
	.byte	10, 0
	.byte	101, 100, 105, 116, 58, 32, 0
	.byte	32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121, 10
	.byte	0
	.byte	110, 101, 119, 32, 102, 105, 108, 101, 0
	.byte	101, 100, 105, 116, 58, 32, 99, 97, 110, 110, 111, 116, 32, 114, 101, 97
	.byte	100, 32, 0
	.byte	10, 0
	.byte	63, 49, 48, 52, 57, 104, 0
	.byte	50, 74, 0
	.byte	72, 0
	.byte	63, 49, 48, 52, 57, 108, 0
	.byte	63, 50, 53, 104, 0
	.byte	0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	3, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0
	.byte	30, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 0
	.byte	62, 0, 0, 0, 62, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	18, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	15, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	15, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	16, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	9, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	36, 0, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	16, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	18, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 112, 111, 111, 108, 40, 41, 32, 109, 117, 115
	.byte	116, 32, 114, 117, 110, 32, 98, 101, 102, 111, 114, 101, 32, 97, 110, 121
	.byte	32, 97, 108, 108, 111, 99, 97, 116, 105, 111, 110, 10
	.byte	107, 105, 108, 110, 58, 32, 116, 104, 101, 32, 112, 111, 111, 108, 32, 114
	.byte	101, 113, 117, 101, 115, 116, 32, 100, 111, 101, 115, 32, 110, 111, 116, 32
	.byte	102, 105, 116, 32, 109, 101, 109, 111, 114, 121, 10
