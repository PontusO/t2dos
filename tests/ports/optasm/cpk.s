	.syntax unified
	.thumb
	.text
	.global	argz
	.global	msg
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	str	r1, [r9, #3424]
	str	r2, [r9, #3428]
	push	{r4, r5, r6, r7, r10, lr}
	mov	r7, sp
	movw	r1, #32
	movt	r1, #0
	sub.w	sp, sp, r1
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
	bne	kL0
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #3116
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
kL0:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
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
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL5
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL7
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL7
kL4:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL2:
	cmp	r2, #0
	beq	kL3
kL76:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL76
kL3:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL5:
kL6:
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #2080
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL11
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL7
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL7
kL10:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL8:
	cmp	r2, #0
	beq	kL9
kL77:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL77
kL9:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL11:
kL12:
	movw	r0, #0
	movt	r0, #4
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL16
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL7
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL7
kL15:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL13:
	cmp	r2, #0
	beq	kL14
kL78:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL78
kL14:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL16:
kL17:
	addw	r0, r9, #8
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2080
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #1044
	movs	r1, #0
	str	r1, [r0]
	ldr	r1, [r9, #3424]
	cmp	r1, #3
	bge	kL18
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #3227
	push	{r0}
	movs	r0, #18
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #18
	bhi	kL20
kL19:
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
kL18:
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL7
kL21:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL22:
	cmp	r1, r2
	bhs	kL23
kL79:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL79
kL23:
	str	r0, [r7, #-8]
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	bne	kL28
kL24:
	movs	r0, #1
	cmp	r0, #3
	bhs	kL27
kL26:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
kL25:
	beq	kL28
	movs	r6, #0
	movs	r5, #0
kL29:
	ldr	r0, [r9, #8]
	cmp	r5, r0
	bge	kL30
kL80:
	mov	r0, r5
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL32
kL31:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #47
	bne	kL33
	adds	r6, r5, #1
kL33:
	adds	r5, r5, #1
	ldr	r0, [r9, #8]
	cmp	r5, r0
	blt	kL80
kL30:
	movs	r5, #0
kL34:
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	cmp	r5, r0
	bge	kL35
	addw	r1, r9, #2080
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL38
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL7
kL39:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL36:
	cmp	r1, #0
	beq	kL37
kL81:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL81
kL37:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL38:
	mov	r0, r5
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL32
kL40:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #2080
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r5, r5, #1
	b	kL34
kL35:
	addw	r0, r9, #1044
	movs	r1, #0
	str	r1, [r0]
	movs	r5, #0
kL41:
	ldr	r0, [r9, #2080]
	cmp	r5, r0
	bge	kL42
kL83:
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL45
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL7
kL46:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL43:
	cmp	r1, #0
	beq	kL44
kL82:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL82
kL44:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL45:
	mov	r0, r5
	addw	r1, r9, #2080
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL32
kL47:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r5, r5, #1
	ldr	r0, [r9, #2080]
	cmp	r5, r0
	blt	kL83
kL42:
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL50
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL7
kL51:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL48:
	cmp	r1, #0
	beq	kL49
kL84:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL84
kL49:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL50:
	movs	r0, #47
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	mov	r5, r6
kL52:
	ldr	r1, [r9, #8]
	subs	r0, r1, #1
	cmp	r5, r0
	bge	kL53
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL56
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL7
kL57:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL54:
	cmp	r1, #0
	beq	kL55
kL85:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL85
kL55:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL56:
	mov	r0, r5
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL32
kL58:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r5, r5, #1
	b	kL52
kL53:
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL61
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL7
kL62:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL59:
	cmp	r1, #0
	beq	kL60
kL86:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL86
kL60:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL61:
	movs	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
kL28:
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #32
	bl	kLsys
	add	sp, #8
	mov	r4, r0
	cmp	r4, #0
	bge	kL63
	addw	r1, r9, #3328
	push	{r1}
	addw	r0, r9, #3246
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #3340
	push	{r1}
	addw	r0, r9, #3251
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL63:
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #32
	bl	kLsys
	add	sp, #8
	mov	r10, r0
	cmp	r10, #0
	bge	kL64
	addw	r1, r9, #3352
	push	{r1}
	addw	r0, r9, #3264
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #3364
	push	{r1}
	addw	r0, r9, #3282
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL64:
	ldr	r0, [r9, #0]
	movw	r1, #4096
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL7
kL65:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL66:
	cmp	r1, r2
	bhs	kL67
kL87:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL87
kL67:
	str	r0, [r7, #-28]
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	movw	r0, #4096
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #4096
	cmp	r0, r1
	bhi	kL69
kL68:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #34
	bl	kLsys
	add	sp, #12
	str	r0, [r7, #-32]
kL70:
	ldr	r1, [r7, #-32]
	cmp	r1, #0
	ble	kL71
kL88:
	mov	r0, r10
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #4096
	cmp	r0, r1
	bhi	kL69
kL72:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	mov	r1, r0
	ldr	r0, [r7, #-32]
	cmp	r1, r0
	beq	kL73
	addw	r1, r9, #3376
	push	{r1}
	addw	r0, r9, #3284
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #3388
	push	{r1}
	addw	r0, r9, #3302
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	mov	r0, r4
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	mov	r0, r10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL73:
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	movw	r0, #4096
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #4096
	cmp	r0, r1
	bhi	kL69
kL74:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #34
	bl	kLsys
	add	sp, #12
	str	r0, [r7, #-32]
	ldr	r1, [r7, #-32]
	cmp	r1, #0
	bgt	kL88
kL71:
	mov	r0, r4
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	mov	r0, r10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL75
	addw	r1, r9, #3400
	push	{r1}
	addw	r0, r9, #3304
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	addw	r1, r9, #3412
	push	{r1}
	addw	r0, r9, #3322
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL75:
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL1:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL27:
	push	{r0}
	addw	r0, r9, #3136
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #3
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
kL32:
	push	{r0}
	addw	r0, r9, #3136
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
	addw	r0, r9, #3179
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #18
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
kL69:
	push	{r0}
	addw	r0, r9, #3179
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #4096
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
kL7:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #3116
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 99, 112, 32, 115, 114, 99, 32, 100, 115
	.byte	116, 10, 0
	.byte	99, 112, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	99, 112, 58, 32, 99, 97, 110, 110, 111, 116, 32, 119, 114, 105, 116, 101
	.byte	32, 0
	.byte	10, 0
	.byte	99, 112, 58, 32, 99, 97, 110, 110, 111, 116, 32, 119, 114, 105, 116, 101
	.byte	32, 0
	.byte	10, 0
	.byte	99, 112, 58, 32, 99, 97, 110, 110, 111, 116, 32, 119, 114, 105, 116, 101
	.byte	32, 0
	.byte	10, 0
	.byte	0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
