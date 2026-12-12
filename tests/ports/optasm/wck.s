	.syntax unified
	.thumb
	.text
	.global	argz
	.global	rec
	.global	msg
	.global	digits
	.global	pad
	.global	show_line
show_line:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	ldr	r0, [r7, #16]
	cmp	r0, #0
	beq.w	kL1
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne.w	kL2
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
kL2:
	ldr	r0, [r7, #32]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	pad
	add	sp, #8
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL1:
	ldr	r0, [r7, #12]
	cmp	r0, #0
	beq.w	kL3
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne.w	kL4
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
kL4:
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	pad
	add	sp, #8
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL3:
	ldr	r0, [r7, #8]
	cmp	r0, #0
	beq.w	kL5
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne.w	kL6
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
kL6:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	pad
	add	sp, #8
	subw	r0, r7, #4
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL5:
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
	addw	r0, r9, #8
	push	{r0}
	ldr	r0, [r9, #8]
	mov	r1, r0
	movw	r0, #1
	subs	r0, r1, r0
	push	{r0}
	movw	r0, #1022
	push	{r0}
	bl	rec
	add	sp, #12
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL7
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
kL7:
	movw	r0, #0
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	addw	r3, r9, #1392
	str	r1, [r3]
	addw	r3, r9, #1396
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
	bne.w	kL8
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
kL8:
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
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL13
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL15
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL15
kL12:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL10:
	cmp	r2, #0
	beq.w	kL11
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	b.w	kL10
kL11:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL14
kL13:
	mov	r0, r2
kL14:
	ldr	r0, [r9, #1392]
	str	r0, [r7, #-4]
	movw	r0, #0
	str	r0, [r7, #-8]
	movw	r0, #0
	str	r0, [r7, #-12]
	movw	r0, #0
	str	r0, [r7, #-16]
	movw	r0, #0
	str	r0, [r7, #-20]
	subw	r0, r7, #24
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL16:
	ldr	r0, [r7, #-24]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge.w	kL17
	ldr	r0, [r7, #-24]
	addw	r1, r9, #1392
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL18
	addw	r1, r9, #1396
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r2, [r0]
	addw	r0, r9, #8
	ldr	r5, [r0, #4]
	ldr	r3, [r0, #8]
	movw	r0, #0
kL19:
	cmp	r0, r5
	blo.w	kL20
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL21
	add	r0, #1
	mov	r2, r5
	b.w	kL25
kL20:
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	cmp	r6, #0
	beq.w	kL21
	add	r0, #1
	b.w	kL19
kL21:
	mov	r1, r0
	movw	r0, #0
kL22:
	cmp	r0, r1
	bhs.w	kL23
	mov	r6, r2
	adds	r6, r0
	ldrb	r6, [r6]
	mov	r5, r3
	adds	r5, r0
	strb	r6, [r5]
	add	r0, #1
	b.w	kL22
kL23:
	addw	r2, r9, #8
	str	r0, [r2]
	b.w	kL24
kL18:
	movw	r0, #65535
	movt	r0, #65535
kL24:
	ldr	r0, [r9, #8]
	mov	r1, r0
	movw	r0, #2
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	bne.w	kL17
kL26:
	movw	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL28
kL27:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	mov	r1, r0
	movw	r0, #45
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	bne.w	kL17
kL29:
	subw	r0, r7, #28
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL30:
	ldr	r0, [r7, #-28]
	mov	r1, r0
	ldr	r0, [r9, #8]
	cmp	r1, r0
	bge.w	kL31
	ldr	r0, [r7, #-28]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL28
kL32:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	mov	r1, r0
	movw	r0, #108
	cmp	r1, r0
	bne.w	kL33
	subw	r0, r7, #8
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL34
kL33:
	ldr	r0, [r7, #-28]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL28
kL35:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	mov	r1, r0
	movw	r0, #119
	cmp	r1, r0
	bne.w	kL36
	subw	r0, r7, #12
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL37
kL36:
	ldr	r0, [r7, #-28]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL28
kL38:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	mov	r1, r0
	movw	r0, #99
	cmp	r1, r0
	bne.w	kL39
	subw	r0, r7, #16
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL40
kL39:
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1155
	push	{r0}
	movw	r0, #20
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #20
	movt	r1, #0
	cmp	r0, r1
	bhi.w	kL42
kL41:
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
	ldr	r0, [r7, #-28]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL28
kL43:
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
kL40:
kL37:
kL34:
	movw	r0, #1
	str	r0, [r7, #-20]
	subw	r0, r7, #28
	push	{r0}
	ldr	r0, [r7, #-28]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL30
kL31:
	subw	r0, r7, #24
	push	{r0}
	ldr	r0, [r7, #-24]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL16
kL17:
	ldr	r0, [r7, #-24]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt.w	kL44
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1176
	push	{r0}
	movw	r0, #33
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #33
	movt	r1, #0
	cmp	r0, r1
	bhi.w	kL46
kL45:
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
kL44:
	ldr	r0, [r7, #-20]
	cmp	r0, #0
	bne.w	kL47
	movw	r0, #1
	str	r0, [r7, #-8]
	movw	r0, #1
	str	r0, [r7, #-12]
	subw	r0, r7, #16
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL47:
	ldr	r0, [r7, #-4]
	mov	r1, r0
	ldr	r0, [r7, #-24]
	subs	r0, r1, r0
	str	r0, [r7, #-32]
	ldr	r0, [r7, #-8]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #-16]
	adds	r0, r1, r0
	str	r0, [r7, #-36]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-40]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL15
kL48:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL49:
	cmp	r1, r2
	bhs.w	kL50
	str	r3, [r1]
	add	r1, #4
	b.w	kL49
kL50:
	str	r0, [r7, #-44]
	movw	r0, #0
	str	r0, [r7, #-48]
	subw	r0, r7, #52
	mov	r1, r0
	ldr	r0, [r7, #-24]
	str	r0, [r1]
kL51:
	ldr	r0, [r7, #-52]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge.w	kL52
	ldr	r0, [r7, #-52]
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-44]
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
	beq.w	kL53
	movs	r0, #0
	b.w	kL54
kL53:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL56
kL55:
	subw	r1, r7, #44
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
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
kL54:
	cmp	r0, #0
	beq.w	kL57
	subw	r0, r7, #48
	push	{r0}
	ldr	r0, [r7, #-48]
	push	{r0}
	movw	r0, #0
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL56
kL58:
	subw	r1, r7, #44
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL57:
	subw	r0, r7, #52
	push	{r0}
	ldr	r0, [r7, #-52]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL51
kL52:
	subw	r0, r7, #56
	push	{r0}
	ldr	r0, [r7, #-48]
	push	{r0}
	bl	digits
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-36]
	mov	r1, r0
	movw	r0, #1
	cmp	r1, r0
	beq.w	kL59
	movs	r0, #0
	b.w	kL60
kL59:
	ldr	r0, [r7, #-32]
	mov	r1, r0
	movw	r0, #1
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL60:
	cmp	r0, #0
	beq.w	kL61
	subw	r0, r7, #56
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL61:
	movw	r0, #0
	str	r0, [r7, #-60]
	movw	r0, #0
	str	r0, [r7, #-64]
	movw	r0, #0
	str	r0, [r7, #-68]
	movw	r0, #0
	str	r0, [r7, #-72]
	ldr	r0, [r9, #0]
	movw	r1, #2048
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL15
kL62:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL63:
	cmp	r1, r2
	bhs.w	kL64
	str	r3, [r1]
	add	r1, #4
	b.w	kL63
kL64:
	str	r0, [r7, #-76]
	subw	r0, r7, #80
	mov	r1, r0
	ldr	r0, [r7, #-24]
	str	r0, [r1]
kL65:
	ldr	r0, [r7, #-80]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge.w	kL66
	ldr	r0, [r7, #-80]
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	movw	r0, #0
	str	r0, [r7, #-84]
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-44]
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
	beq.w	kL67
	addw	r1, r9, #1296
	push	{r1}
	addw	r0, r9, #1210
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #1308
	push	{r1}
	addw	r0, r9, #1215
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #84
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL67:
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	beq.w	kL68
	movs	r0, #0
	b.w	kL69
kL68:
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL56
kL70:
	subw	r1, r7, #44
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL69:
	cmp	r0, #0
	beq.w	kL71
	addw	r1, r9, #1320
	push	{r1}
	addw	r0, r9, #1228
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #1332
	push	{r1}
	addw	r0, r9, #1233
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #84
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL71:
	movw	r0, #1
	negs	r0, r0
	str	r0, [r7, #-88]
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	bne.w	kL72
	subw	r0, r7, #88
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
	ldr	r0, [r7, #-88]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL73
	addw	r1, r9, #1344
	push	{r1}
	addw	r0, r9, #1251
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #1356
	push	{r1}
	addw	r0, r9, #1256
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #84
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
kL73:
kL72:
	movw	r0, #0
	str	r0, [r7, #-92]
	movw	r0, #0
	str	r0, [r7, #-96]
	movw	r0, #0
	str	r0, [r7, #-100]
	movw	r0, #0
	str	r0, [r7, #-104]
	subw	r0, r7, #108
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	bne.w	kL74
	subw	r0, r7, #112
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL75:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL76
	subw	r0, r7, #112
	push	{r0}
	ldr	r0, [r7, #-88]
	push	{r0}
	ldr	r0, [r7, #-76]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bhi.w	kL78
kL77:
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
	ldr	r0, [r7, #-112]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	bge.w	kL79
	subw	r0, r7, #108
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL76
kL79:
	ldr	r0, [r7, #-112]
	mov	r1, r0
	movw	r0, #0
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL76
kL80:
	ldr	r0, [r7, #-100]
	mov	r1, r0
	ldr	r0, [r7, #-112]
	adds	r0, r1, r0
	str	r0, [r7, #-100]
	subw	r0, r7, #116
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
kL81:
	ldr	r0, [r7, #-116]
	mov	r1, r0
	ldr	r0, [r7, #-112]
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL75
	subw	r0, r7, #120
	push	{r0}
	ldr	r0, [r7, #-116]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL84
kL83:
	subw	r1, r7, #76
	ldr	r1, [r1]
	adds	r0, r0, r1
	ldrb	r0, [r0]
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-120]
	mov	r1, r0
	movw	r0, #10
	cmp	r1, r0
	bne.w	kL85
	subw	r0, r7, #92
	push	{r0}
	ldr	r0, [r7, #-92]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL85:
	ldr	r0, [r7, #-120]
	mov	r1, r0
	movw	r0, #32
	cmp	r1, r0
	bne.w	kL94
	movs	r0, #1
	b.w	kL95
kL94:
	ldr	r0, [r7, #-120]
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
kL95:
	cmp	r0, #0
	beq.w	kL92
	movs	r0, #1
	b.w	kL93
kL92:
	ldr	r0, [r7, #-120]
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
kL93:
	cmp	r0, #0
	beq.w	kL90
	movs	r0, #1
	b.w	kL91
kL90:
	ldr	r0, [r7, #-120]
	mov	r1, r0
	movw	r0, #13
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL91:
	cmp	r0, #0
	beq.w	kL88
	movs	r0, #1
	b.w	kL89
kL88:
	ldr	r0, [r7, #-120]
	mov	r1, r0
	movw	r0, #11
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL89:
	cmp	r0, #0
	beq.w	kL86
	movs	r0, #1
	b.w	kL87
kL86:
	ldr	r0, [r7, #-120]
	mov	r1, r0
	movw	r0, #12
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL87:
	cmp	r0, #0
	beq.w	kL96
	subw	r0, r7, #104
	mov	r1, r0
	movw	r0, #0
	str	r0, [r1]
	b.w	kL97
kL96:
	ldr	r0, [r7, #-104]
	cmp	r0, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL98
	movw	r0, #1
	str	r0, [r7, #-104]
	subw	r0, r7, #96
	push	{r0}
	ldr	r0, [r7, #-96]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL98:
kL97:
	subw	r0, r7, #116
	push	{r0}
	ldr	r0, [r7, #-116]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL81
kL82:
	b.w	kL75
kL76:
	ldr	r0, [r7, #-88]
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
kL74:
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	beq.w	kL99
	subw	r0, r7, #72
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL100
kL99:
	ldr	r0, [r7, #-108]
	cmp	r0, #0
	beq.w	kL101
	addw	r1, r9, #1368
	push	{r1}
	addw	r0, r9, #1271
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #1380
	push	{r1}
	addw	r0, r9, #1276
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	subw	r0, r7, #72
	mov	r1, r0
	movw	r0, #1
	str	r0, [r1]
	b.w	kL102
kL101:
	ldr	r0, [r7, #-60]
	mov	r1, r0
	ldr	r0, [r7, #-92]
	adds	r0, r1, r0
	str	r0, [r7, #-60]
	ldr	r0, [r7, #-64]
	mov	r1, r0
	ldr	r0, [r7, #-96]
	adds	r0, r1, r0
	str	r0, [r7, #-64]
	ldr	r0, [r7, #-68]
	mov	r1, r0
	ldr	r0, [r7, #-100]
	adds	r0, r1, r0
	str	r0, [r7, #-68]
	ldr	r0, [r7, #-80]
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	ldr	r0, [r7, #-92]
	push	{r0}
	ldr	r0, [r7, #-96]
	push	{r0}
	ldr	r0, [r7, #-100]
	push	{r0}
	ldr	r0, [r7, #-56]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	show_line
	add	sp, #28
kL102:
kL100:
	subw	r0, r7, #80
	push	{r0}
	ldr	r0, [r7, #-80]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL65
kL66:
	ldr	r0, [r7, #-32]
	mov	r1, r0
	movw	r0, #1
	cmp	r1, r0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
	cmp	r0, #0
	beq.w	kL103
	addw	r0, r9, #8
	movw	r1, #0
	str	r1, [r0]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL106
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL15
kL107:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL104:
	cmp	r1, #0
	beq.w	kL105
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL104
kL105:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL106:
	movw	r0, #116
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL110
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL15
kL111:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL108:
	cmp	r1, #0
	beq.w	kL109
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL108
kL109:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL110:
	movw	r0, #111
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL114
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL15
kL115:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL112:
	cmp	r1, #0
	beq.w	kL113
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL112
kL113:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL114:
	movw	r0, #116
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL118
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL15
kL119:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL116:
	cmp	r1, #0
	beq.w	kL117
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL116
kL117:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL118:
	movw	r0, #97
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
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
	blo.w	kL15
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
	movw	r0, #108
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL126
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL15
kL127:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL124:
	cmp	r1, #0
	beq.w	kL125
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL124
kL125:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL126:
	movw	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r7, #-60]
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	ldr	r0, [r7, #-68]
	push	{r0}
	ldr	r0, [r7, #-56]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	show_line
	add	sp, #28
kL103:
	ldr	r0, [r7, #-72]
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
kL9:
	mov	sp, r7
	pop	{r7, pc}
kL56:
	push	{r0}
	addw	r0, r9, #1064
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
kL84:
	push	{r0}
	addw	r0, r9, #1064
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
kL28:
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
kL42:
	push	{r0}
	addw	r0, r9, #1107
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
kL46:
	push	{r0}
	addw	r0, r9, #1107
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
kL78:
	push	{r0}
	addw	r0, r9, #1107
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
kL25:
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
kL15:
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
	.byte	0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
