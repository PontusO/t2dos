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
	addw	r0, r9, #1044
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
	addw	r0, r9, #1107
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
	.global	lettered
lettered:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	subw	r1, r7, #16
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #272
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL26
	b.w	kL27
kL26:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL28:
	cmp	r1, r2
	bhs.w	kL29
	str	r3, [r1]
	add	r1, #4
	b.w	kL28
kL29:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	subw	r1, r7, #8
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL30:
	subw	r0, r7, #12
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
	beq.w	kL31
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL34
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL35
	b.w	kL27
kL35:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL32:
	cmp	r1, #0
	beq.w	kL33
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL32
kL33:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL34:
	movw	r0, #65
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #26
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	adds	r0, r1, r0
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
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
	b.w	kL30
kL31:
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	movw	r2, #12
	movt	r2, #0
kL36:
	ldr	r3, [r0]
	str	r3, [r1]
	add	r0, #4
	add	r1, #4
	subs	r2, #4
	bne.w	kL36
	b.w	kL25
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
kL25:
	mov	sp, r7
	pop	{r7, pc}
kL27:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #1044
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
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #32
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
	bne.w	kL37
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #1044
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
kL37:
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
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #32
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL39
	b.w	kL40
kL39:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL41:
	cmp	r1, r2
	bhs.w	kL42
	str	r3, [r1]
	add	r1, #4
	b.w	kL41
kL42:
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL43
	b.w	kL40
kL43:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL44:
	cmp	r1, r2
	bhs.w	kL45
	str	r3, [r1]
	add	r1, #4
	b.w	kL44
kL45:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL46
	b.w	kL40
kL46:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL47:
	cmp	r1, r2
	bhs.w	kL48
	str	r3, [r1]
	add	r1, #4
	b.w	kL47
kL48:
	ldr	r1, [sp]
	str	r0, [r1, #8]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL49
	b.w	kL40
kL49:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL50:
	cmp	r1, r2
	bhs.w	kL51
	str	r3, [r1]
	add	r1, #4
	b.w	kL50
kL51:
	ldr	r1, [sp]
	str	r0, [r1, #16]
	pop	{r0}
	push	{r0}
	movw	r0, #7
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movw	r0, #300
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL52
	b.w	kL40
kL52:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL53:
	cmp	r1, r2
	bhs.w	kL54
	str	r3, [r1]
	add	r1, #4
	b.w	kL53
kL54:
	push	{r0}
	bl	lettered
	ldr	r0, [sp]
	ldr	r1, [sp, #8]
	str	r0, [r1, #4]
	add	sp, #8
	movw	r0, #3
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL55
	b.w	kL40
kL55:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL56:
	cmp	r1, r2
	bhs.w	kL57
	str	r3, [r1]
	add	r1, #4
	b.w	kL56
kL57:
	push	{r0}
	bl	lettered
	ldr	r0, [sp]
	ldr	r1, [sp, #8]
	str	r0, [r1, #8]
	add	sp, #8
	ldr	r0, [sp]
	push	{r0}
	movw	r0, #9
	ldr	r1, [sp]
	str	r0, [r1, #12]
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL58
	b.w	kL40
kL58:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL59:
	cmp	r1, r2
	bhs.w	kL60
	str	r3, [r1]
	add	r1, #4
	b.w	kL59
kL60:
	push	{r0}
	bl	lettered
	ldr	r0, [sp]
	ldr	r1, [sp, #8]
	str	r0, [r1, #16]
	add	sp, #8
	pop	{r0}
	ldr	r0, [sp]
	push	{r0}
	movw	r0, #11
	ldr	r1, [sp]
	str	r0, [r1, #20]
	movw	r0, #22
	ldr	r1, [sp]
	str	r0, [r1, #24]
	pop	{r0}
	pop	{r0}
	subw	r1, r7, #8
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #32
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL61
	b.w	kL40
kL61:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL62:
	cmp	r1, r2
	bhs.w	kL63
	str	r3, [r1]
	add	r1, #4
	b.w	kL62
kL63:
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL64
	b.w	kL40
kL64:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL65:
	cmp	r1, r2
	bhs.w	kL66
	str	r3, [r1]
	add	r1, #4
	b.w	kL65
kL66:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL67
	b.w	kL40
kL67:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL68:
	cmp	r1, r2
	bhs.w	kL69
	str	r3, [r1]
	add	r1, #4
	b.w	kL68
kL69:
	ldr	r1, [sp]
	str	r0, [r1, #8]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL70
	b.w	kL40
kL70:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL71:
	cmp	r1, r2
	bhs.w	kL72
	str	r3, [r1]
	add	r1, #4
	b.w	kL71
kL72:
	ldr	r1, [sp]
	str	r0, [r1, #16]
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	movw	r3, #4
	movt	r3, #0
kL73:
	ldr	r0, [r1]
	str	r0, [r2]
	add	r1, #4
	add	r2, #4
	subs	r3, #4
	bne.w	kL73
	ldr	r1, [sp, #4]
	addw	r1, r1, #4
	ldr	r1, [r1]
	push	{r1}
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	addw	r0, r9, #0
	ldr	r0, [r0]
	cmp	r1, r0
	bhs.w	kL75
	b.w	kL40
kL75:
	addw	r0, r9, #4
	str	r1, [r0]
	push	{r1, r3}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL79
	b.w	kL40
kL79:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL80:
	cmp	r1, r2
	bhs.w	kL81
	str	r3, [r1]
	add	r1, #4
	b.w	kL80
kL81:
	ldr	r1, [sp, #8]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL76:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs.w	kL77
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	b.w	kL76
kL77:
	add	sp, #16
	ldr	r2, [sp]
	str	r0, [r2, #4]
	ldr	r1, [sp, #4]
	addw	r1, r1, #8
	ldr	r1, [r1]
	push	{r1}
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	addw	r0, r9, #0
	ldr	r0, [r0]
	cmp	r1, r0
	bhs.w	kL82
	b.w	kL40
kL82:
	addw	r0, r9, #4
	str	r1, [r0]
	push	{r1, r3}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL86
	b.w	kL40
kL86:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL87:
	cmp	r1, r2
	bhs.w	kL88
	str	r3, [r1]
	add	r1, #4
	b.w	kL87
kL88:
	ldr	r1, [sp, #8]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL83:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs.w	kL84
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	b.w	kL83
kL84:
	add	sp, #16
	ldr	r2, [sp]
	str	r0, [r2, #8]
	ldr	r1, [sp, #4]
	addw	r1, r1, #12
	ldr	r2, [sp]
	addw	r2, r2, #12
	movw	r3, #4
	movt	r3, #0
kL89:
	ldr	r0, [r1]
	str	r0, [r2]
	add	r1, #4
	add	r2, #4
	subs	r3, #4
	bne.w	kL89
	ldr	r1, [sp, #4]
	addw	r1, r1, #16
	ldr	r1, [r1]
	push	{r1}
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	addw	r0, r9, #0
	ldr	r0, [r0]
	cmp	r1, r0
	bhs.w	kL91
	b.w	kL40
kL91:
	addw	r0, r9, #4
	str	r1, [r0]
	push	{r1, r3}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL95
	b.w	kL40
kL95:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL96:
	cmp	r1, r2
	bhs.w	kL97
	str	r3, [r1]
	add	r1, #4
	b.w	kL96
kL97:
	ldr	r1, [sp, #8]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL92:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs.w	kL93
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	b.w	kL92
kL93:
	add	sp, #16
	ldr	r2, [sp]
	str	r0, [r2, #16]
	ldr	r1, [sp, #4]
	addw	r1, r1, #20
	ldr	r2, [sp]
	addw	r2, r2, #20
	movw	r3, #8
	movt	r3, #0
kL98:
	ldr	r0, [r1]
	str	r0, [r2]
	add	r1, #4
	add	r2, #4
	subs	r3, #4
	bne.w	kL98
	ldr	r0, [sp]
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0, #0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0, #12]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	addw	r0, r0, #16
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0, #20]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0, #24]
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
	movw	r0, #0
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL100
	b.w	kL101
kL100:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL102
	b.w	kL101
kL102:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL103
	movw	r0, #299
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL104
	b.w	kL101
kL104:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #299
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL105
	b.w	kL101
kL105:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL106
	movw	r0, #2
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL107
	b.w	kL101
kL107:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #2
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL108
	b.w	kL101
kL108:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL109
	movw	r0, #1
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL110
	b.w	kL101
kL110:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #1
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL111
	b.w	kL101
kL111:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL112
	movw	r0, #79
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
	movw	r0, #75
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
kL112:
kL109:
kL106:
kL103:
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
	movw	r0, #0
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL113
	b.w	kL101
kL113:
	push	{r0}
	movw	r0, #97
	pop	{r1}
	subw	r2, r7, #12
	ldr	r2, [r2]
	addw	r2, r2, #4
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL116
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL117
	b.w	kL40
kL117:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL114:
	cmp	r1, #0
	beq.w	kL115
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL114
kL115:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL116:
	movw	r0, #42
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #8
	ldr	r0, [r0]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	movw	r0, #0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL118
	b.w	kL101
kL118:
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
	movw	r0, #299
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL119
	b.w	kL101
kL119:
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
	movw	r0, #0
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL120
	b.w	kL101
kL120:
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
	movw	r0, #0
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL121
	b.w	kL101
kL121:
	push	{r0}
	movw	r0, #122
	pop	{r1}
	subw	r2, r7, #12
	ldr	r2, [r2]
	addw	r2, r2, #8
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	adds	r3, r3, r1
	strb	r0, [r3]
	movw	r0, #0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL122
	b.w	kL101
kL122:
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
	subw	r0, r7, #16
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL123:
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #300
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL124
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL127
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL128
	b.w	kL40
kL128:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL125:
	cmp	r1, #0
	beq.w	kL126
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL125
kL126:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL127:
	movw	r0, #97
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #26
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	adds	r0, r1, r0
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #16
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL123
kL124:
	subw	r0, r7, #8
	ldr	r0, [r0]
	addw	r0, r0, #16
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	movw	r0, #0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL129
	b.w	kL101
kL129:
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
	movw	r0, #1
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL130
	b.w	kL101
kL130:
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
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #400
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL134
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL40
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	bhs.w	kL133
	b.w	kL40
kL133:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL131:
	cmp	r2, #0
	beq.w	kL132
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL131
kL132:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL135
kL134:
	mov	r0, r2
kL135:
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #20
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
	subw	r0, r7, #8
	ldr	r0, [r0]
	addw	r0, r0, #8
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	movw	r0, #2
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL136
	b.w	kL101
kL136:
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
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #272
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL137
	b.w	kL40
kL137:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL138:
	cmp	r1, r2
	bhs.w	kL139
	str	r3, [r1]
	add	r1, #4
	b.w	kL138
kL139:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	subw	r1, r7, #24
	str	r0, [r1]
	subw	r0, r7, #28
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL140:
	subw	r0, r7, #28
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #400
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL141
	subw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL144
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL145
	b.w	kL40
kL145:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL142:
	cmp	r1, #0
	beq.w	kL143
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL142
kL143:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL144:
	movw	r0, #48
	subw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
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
	b.w	kL140
kL141:
	movw	r0, #0
	subw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL146
	b.w	kL101
kL146:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	movw	r0, #399
	subw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL147
	b.w	kL101
kL147:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	subw	r0, r7, #24
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	bl	put_int
	add	sp, #4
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
	movw	r0, #0
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r1, r1, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL148
	b.w	kL101
kL148:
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
	movw	r0, #99
	subw	r1, r7, #12
	ldr	r1, [r1]
	str	r0, [r1, #20]
	subw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0, #20]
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
	subw	r1, r7, #4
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
kL38:
	mov	sp, r7
	pop	{r7, pc}
kL101:
	push	{r0}
	addw	r0, r9, #1064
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
kL40:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #1044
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
	.byte	0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
