	.syntax unified
	.thumb
	.text
	.global	area
area:
	push	{r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #12]
	ldr	r2, [r0, #0]
	ldr	r0, [r7, #8]
	ldr	r0, [r0, #0]
	subs	r3, r2, r0
	ldr	r0, [r7, #12]
	ldr	r2, [r0, #4]
	ldr	r0, [r7, #8]
	ldr	r0, [r0, #4]
	subs	r0, r2, r0
	mov	r1, r3
	muls	r0, r1
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.global	emit
emit:
	push	{r7, lr}
	mov	r7, sp
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL4
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL6
kL5:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL2:
	cmp	r1, #0
	beq	kL3
kL76:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL76
kL3:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL4:
	movs	r0, #84
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL9
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL6
kL10:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL7:
	cmp	r1, #0
	beq	kL8
kL77:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL77
kL8:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL9:
	movs	r1, #32
	ldr	r0, [r7, #12]
	ldr	r0, [r0, #0]
	adds	r0, r1, r0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL13
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL6
kL14:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL11:
	cmp	r1, #0
	beq	kL12
kL78:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL78
kL12:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL13:
	movs	r1, #32
	ldr	r0, [r7, #12]
	ldr	r0, [r0, #4]
	adds	r0, r1, r0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL17
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL6
kL18:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL15:
	cmp	r1, #0
	beq	kL16
kL79:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL79
kL16:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL17:
	movs	r1, #32
	ldr	r0, [r7, #12]
	ldr	r0, [r0, #8]
	adds	r0, r1, r0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movs	r0, #2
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
	bhi	kL20
kL19:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL22
kL21:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
kL1:
	mov	sp, r7
	pop	{r7, pc}
kL22:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	bl	kLsys
	add	sp, #12
	pop	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL20:
	push	{r0}
	addw	r0, r9, #71
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	bl	kLsys
	add	sp, #12
	pop	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL6:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
	.global	main
main:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	sub	sp, #48
	movw	r0, #0
	movt	r0, #16
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #64
	bl	kLsys
	add	sp, #4
	adds	r0, r0, #7
	bic.w	r0, r0, #7
	cmp	r0, #0
	bne	kL23
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL23:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL25:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL27:
	cmp	r1, r2
	bhs	kL28
kL80:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL80
kL28:
	push	{r0}
	movs	r0, #0
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movs	r0, #2
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL29:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL30:
	cmp	r1, r2
	bhs	kL31
kL81:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL81
kL31:
	push	{r0}
	movs	r0, #4
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movs	r0, #7
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	str	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	area
	add	sp, #8
	mov	r6, r0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-20]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL32:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL33:
	cmp	r1, r2
	bhs	kL34
kL82:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL82
kL34:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-24]
	ldr	r1, [r7, #-24]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL37
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL38:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL35:
	cmp	r1, #0
	beq	kL36
kL83:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL83
kL36:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL37:
	movs	r0, #65
	ldr	r1, [r7, #-24]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-24]
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	ldr	r0, [r9, #0]
	cmp	r1, r0
	blo	kL26
kL39:
	str	r1, [r9, #4]
	push	{r1, r3}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL43:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL44:
	cmp	r1, r2
	bhs	kL45
kL84:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL84
kL45:
	ldr	r1, [r7, #-24]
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
kL40:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs	kL41
kL85:
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	ldr	r2, [sp]
	cmp	r1, r2
	blo	kL85
kL41:
	add	sp, #12
	str	r0, [r7, #-28]
	ldr	r1, [r7, #-24]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL48
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL49:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL46:
	cmp	r1, #0
	beq	kL47
kL86:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL86
kL47:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL48:
	movs	r0, #66
	ldr	r1, [r7, #-24]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-28]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL52
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL53:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL50:
	cmp	r1, #0
	beq	kL51
kL87:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL87
kL51:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL52:
	movs	r0, #66
	ldr	r1, [r7, #-28]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movs	r0, #1
	ldr	r1, [r7, #-28]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL55
kL54:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #66
	beq	kL56
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL56:
	ldr	r0, [r7, #-24]
	ldr	r1, [r0]
	cmp	r1, #2
	beq	kL57
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL57:
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL58:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL59:
	cmp	r1, r2
	bhs	kL60
kL88:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL88
kL60:
	push	{r0}
	movs	r0, #3
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movs	r0, #4
	ldr	r1, [sp]
	str	r0, [r1, #4]
	movs	r0, #2
	ldr	r1, [sp]
	str	r0, [r1, #8]
	pop	{r0}
	str	r0, [r7, #-32]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL61:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL62:
	cmp	r1, r2
	bhs	kL63
kL89:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL89
kL63:
	push	{r0}
	ldr	r1, [r7, #-32]
	adds	r2, r1, #12
kL64:
	cmp	r1, r2
	bhs	kL65
kL90:
	ldr	r3, [r1]
	str	r3, [r0]
	add	r1, #4
	add	r0, #4
	cmp	r1, r2
	blo	kL90
kL65:
	pop	{r0}
	str	r0, [r7, #-36]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL66:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL67:
	cmp	r1, r2
	bhs	kL68
kL91:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL91
kL68:
	push	{r0}
	ldr	r1, [r7, #-8]
	adds	r2, r1, #8
kL69:
	cmp	r1, r2
	bhs	kL70
kL92:
	ldr	r3, [r1]
	str	r3, [r0]
	add	r1, #4
	add	r0, #4
	cmp	r1, r2
	blo	kL92
kL70:
	pop	{r0}
	str	r0, [r7, #-40]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL26
kL71:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL72:
	cmp	r1, r2
	bhs	kL73
kL93:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL93
kL73:
	push	{r0}
	movs	r0, #6
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movs	r0, #12
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	bl	area
	add	sp, #8
	mov	r4, r0
	ldr	r0, [r7, #-32]
	push	{r0}
	ldr	r0, [r7, #-24]
	push	{r0}
	bl	emit
	add	sp, #8
	mov	r5, r0
	cmp	r5, #65
	beq	kL74
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL74:
	cmp	r4, #60
	beq	kL75
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL75:
	movs	r1, #48
	mov	r2, r6
	movs	r0, #4
	sdiv	r0, r2, r0
	adds	r0, r1, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r1, #48
	mov	r2, r4
	movs	r0, #10
	sdiv	r0, r2, r0
	adds	r0, r1, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r1, #48
	ldr	r0, [r7, #-36]
	ldr	r0, [r0, #0]
	adds	r1, r1, r0
	ldr	r0, [r7, #-36]
	ldr	r0, [r0, #4]
	adds	r1, r1, r0
	ldr	r0, [r7, #-36]
	ldr	r0, [r0, #8]
	adds	r0, r1, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	subw	r1, r7, #20
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
kL24:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
kL55:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	bl	kLsys
	add	sp, #12
	pop	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL26:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kLsys:
	push	{r4, lr}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	blx	r8
	mov	sp, r4
	pop	{r4, pc}
	.data
.Ldata:
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
