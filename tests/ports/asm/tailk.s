	.syntax unified
	.thumb
	.text
	.global	argz
	.global	scan
scan:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL1:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL3
	movs	r0, #0
	b.w	kL4
kL3:
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL5
	b.w	kL6
kL5:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #32
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL4:
	cmp	r0, #0
	beq.w	kL2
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
	b.w	kL1
kL2:
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL7
	movs	r0, #0
	b.w	kL8
kL7:
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL9
	b.w	kL6
kL9:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #45
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL8:
	cmp	r0, #0
	beq.w	kL10
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #1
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
	b.w	kL11
kL10:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL12
	movs	r0, #0
	b.w	kL13
kL12:
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL14
	b.w	kL6
kL14:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #43
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL13:
	cmp	r0, #0
	beq.w	kL15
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
kL15:
kL11:
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL16:
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL20
	movs	r0, #0
	b.w	kL21
kL20:
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL22
	b.w	kL6
kL22:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #48
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL21:
	cmp	r0, #0
	bne.w	kL18
	movs	r0, #0
	b.w	kL19
kL18:
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL23
	b.w	kL6
kL23:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #57
	pop	{r1}
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL19:
	cmp	r0, #0
	beq.w	kL17
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	muls	r0, r1
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL24
	b.w	kL6
kL24:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #48
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	adds	r0, r1, r0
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
	b.w	kL16
kL17:
	subw	r0, r7, #8
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL25
	movw	r0, #0
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	b.w	kL0
kL25:
	subw	r0, r7, #12
	ldr	r0, [r0]
	b.w	kL0
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL6:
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
	.global	msg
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
	movw	r1, #72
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
	bne.w	kL26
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
kL26:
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
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL31
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL33
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	bhs.w	kL30
	b.w	kL33
kL30:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL28:
	cmp	r2, #0
	beq.w	kL29
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL28
kL29:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL32
kL31:
	mov	r0, r2
kL32:
	subw	r0, r7, #4
	push	{r0}
	addw	r0, r9, #2424
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #10
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #12
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
kL34:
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
	beq.w	kL35
	subw	r0, r7, #12
	ldr	r0, [r0]
	addw	r1, r9, #2424
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL36
	addw	r1, r9, #2428
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #8
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL37:
	cmp	r0, r5
	blo.w	kL38
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL39
	add	r0, #1
	mov	r2, r5
	b.w	kL43
kL38:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL39
	add	r0, #1
	b.w	kL37
kL39:
	mov	r1, r0
	movw	r0, #0
kL40:
	cmp	r0, r1
	bhs.w	kL41
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL40
kL41:
	addw	r2, r9, #8
	str	r0, [r2]
	b.w	kL42
kL36:
	movw	r0, #65535
	movt	r0, #65535
kL42:
	addw	r0, r9, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL44
	movs	r0, #1
	b.w	kL45
kL44:
	movw	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL46
	b.w	kL47
kL46:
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
kL45:
	cmp	r0, #0
	beq.w	kL48
	b.w	kL35
kL48:
	addw	r0, r9, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL51
	movs	r0, #0
	b.w	kL52
kL51:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL53
	b.w	kL47
kL53:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #110
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL52:
	cmp	r0, #0
	bne.w	kL49
	movs	r0, #0
	b.w	kL50
kL49:
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL50:
	cmp	r0, #0
	beq.w	kL54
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
	subw	r0, r7, #12
	ldr	r0, [r0]
	addw	r1, r9, #2424
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL55
	addw	r1, r9, #2428
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #8
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL56:
	cmp	r0, r5
	blo.w	kL57
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL58
	add	r0, #1
	mov	r2, r5
	b.w	kL43
kL57:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL58
	add	r0, #1
	b.w	kL56
kL58:
	mov	r1, r0
	movw	r0, #0
kL59:
	cmp	r0, r1
	bhs.w	kL60
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL59
kL60:
	addw	r2, r9, #8
	str	r0, [r2]
	b.w	kL61
kL55:
	movw	r0, #65535
	movt	r0, #65535
kL61:
	subw	r0, r7, #8
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	scan
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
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
	b.w	kL62
kL54:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL65
	b.w	kL47
kL65:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #48
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	bne.w	kL63
	movs	r0, #0
	b.w	kL64
kL63:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL66
	b.w	kL47
kL66:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #57
	pop	{r1}
	cmp	r1, r0
	ite	le
	movle	r0, #1
	movgt	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL64:
	cmp	r0, #0
	beq.w	kL67
	subw	r0, r7, #8
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	movw	r0, #1
	push	{r0}
	bl	scan
	add	sp, #8
	pop	{r1}
	str	r0, [r1]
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
	b.w	kL68
kL67:
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2191
	push	{r0}
	movw	r0, #27
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #27
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL69
	b.w	kL70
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
kL62:
	b.w	kL34
kL35:
	subw	r0, r7, #12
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
	beq.w	kL71
	movs	r0, #1
	b.w	kL72
kL71:
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL72:
	cmp	r0, #0
	beq.w	kL73
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2219
	push	{r0}
	movw	r0, #27
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #27
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL74
	b.w	kL70
kL74:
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
kL73:
	subw	r0, r7, #16
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #24
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #28
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL75
	b.w	kL33
kL75:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL76:
	cmp	r1, r2
	bhs.w	kL77
	str	r3, [r1]
	add	r1, #4
	b.w	kL76
kL77:
	subw	r1, r7, #32
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL78
	b.w	kL33
kL78:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL79:
	cmp	r1, r2
	bhs.w	kL80
	str	r3, [r1]
	add	r1, #4
	b.w	kL79
kL80:
	subw	r1, r7, #36
	str	r0, [r1]
	subw	r0, r7, #40
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL81:
	subw	r0, r7, #40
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
	beq.w	kL82
	subw	r0, r7, #40
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	subw	r0, r7, #36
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
	beq.w	kL83
	addw	r1, r9, #2328
	push	{r1}
	addw	r0, r9, #2247
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #2340
	push	{r1}
	addw	r0, r9, #2254
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL84
kL83:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL85
	b.w	kL86
kL85:
	subw	r1, r7, #36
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
	beq.w	kL87
	addw	r1, r9, #2352
	push	{r1}
	addw	r0, r9, #2267
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #2364
	push	{r1}
	addw	r0, r9, #2274
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL88
kL87:
	subw	r0, r7, #44
	push	{r0}
	addw	r0, r9, #8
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
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL89
	addw	r1, r9, #2376
	push	{r1}
	addw	r0, r9, #2292
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #2388
	push	{r1}
	addw	r0, r9, #2299
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #20
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	b.w	kL90
kL89:
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL91
	subw	r0, r7, #24
	ldr	r0, [r0]
	cmp	r0, #0
	beq.w	kL92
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
kL92:
	addw	r1, r9, #2400
	push	{r1}
	addw	r0, r9, #2314
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #2412
	push	{r1}
	addw	r0, r9, #2319
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
kL91:
	subw	r0, r7, #24
	push	{r0}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #48
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #52
	push	{r0}
	movw	r0, #10
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #56
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL93
	b.w	kL94
kL93:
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
kL95:
	subw	r0, r7, #56
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL96
	subw	r0, r7, #60
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL97:
	subw	r0, r7, #60
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL98
	subw	r0, r7, #60
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL99
	b.w	kL100
kL99:
	subw	r1, r7, #32
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL101
	subw	r0, r7, #48
	push	{r0}
	subw	r0, r7, #48
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL101:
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
	b.w	kL97
kL98:
	subw	r0, r7, #52
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	subs	r0, r1, r0
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL102
	b.w	kL100
kL102:
	subw	r1, r7, #32
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #56
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL103
	b.w	kL94
kL103:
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
	b.w	kL95
kL96:
	subw	r0, r7, #52
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	beq.w	kL104
	subw	r0, r7, #48
	push	{r0}
	subw	r0, r7, #48
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL104:
	subw	r0, r7, #64
	push	{r0}
	subw	r0, r7, #48
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #44
	ldr	r0, [r0]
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
	movs	r0, #36
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	subw	r0, r7, #56
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL105
	b.w	kL94
kL105:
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
kL106:
	subw	r0, r7, #56
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL107
	subw	r0, r7, #68
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL108:
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL110
	movs	r0, #0
	b.w	kL111
kL110:
	subw	r0, r7, #64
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
kL111:
	cmp	r0, #0
	beq.w	kL109
	subw	r0, r7, #68
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL112
	b.w	kL100
kL112:
	subw	r1, r7, #32
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #10
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL113
	subw	r0, r7, #64
	push	{r0}
	subw	r0, r7, #64
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL113:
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
	b.w	kL108
kL109:
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL114
	subw	r0, r7, #68
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #0
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL115
	movw	r0, #1
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL116
	b.w	kL94
kL116:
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
	b.w	kL117
kL115:
	addw	r0, r9, #1044
	movw	r1, #0
	str	r1, [r0]
	subw	r0, r7, #72
	push	{r0}
	subw	r0, r7, #68
	ldr	r0, [r0]
	pop	{r1}
	str	r0, [r1]
kL118:
	subw	r0, r7, #72
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #56
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL119
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL122
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	bhs.w	kL123
	b.w	kL33
kL123:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL120:
	cmp	r1, #0
	beq.w	kL121
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL120
kL121:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL122:
	subw	r0, r7, #72
	ldr	r0, [r0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL124
	b.w	kL100
kL124:
	subw	r1, r7, #32
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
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
	b.w	kL118
kL119:
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	addw	r0, r9, #1044
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bls.w	kL125
	b.w	kL43
kL125:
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
kL117:
kL114:
	subw	r0, r7, #56
	push	{r0}
	subw	r0, r7, #44
	ldr	r0, [r0]
	push	{r0}
	subw	r0, r7, #32
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bls.w	kL126
	b.w	kL94
kL126:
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
	b.w	kL106
kL107:
	subw	r0, r7, #44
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
kL90:
kL88:
kL84:
	subw	r0, r7, #40
	push	{r0}
	subw	r0, r7, #40
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL81
kL82:
	subw	r1, r7, #28
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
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
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL27:
	mov	sp, r7
	pop	{r7, pc}
kL86:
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
kL100:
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
kL47:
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
kL70:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #27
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
kL94:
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
kL33:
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
	.byte	117, 115, 97, 103, 101, 58, 32, 116, 97, 105, 108, 32, 91, 45, 110, 32
	.byte	78, 93, 32, 102, 105, 108, 101, 46, 46, 46, 10, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 116, 97, 105, 108, 32, 91, 45, 110, 32
	.byte	78, 93, 32, 102, 105, 108, 101, 46, 46, 46, 10, 0
	.byte	116, 97, 105, 108, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	116, 97, 105, 108, 58, 32, 0
	.byte	58, 32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121
	.byte	10, 0
	.byte	116, 97, 105, 108, 58, 32, 0
	.byte	58, 32, 99, 97, 110, 110, 111, 116, 32, 111, 112, 101, 110, 10, 0
	.byte	61, 61, 62, 32, 0
	.byte	32, 60, 61, 61, 10, 0
	.byte	0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
