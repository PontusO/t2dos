	.syntax unified
	.thumb
	.text
	.global	argz
	.global	rec
	.global	msg
	.global	mkp
mkp:
	push	{r4, r5, r10, r7, r11, lr}
	mov	r7, sp
	sub	sp, #40
	ldr	r11, [r7, #24]
	cmp	r11, #200
	blt	kL1
	addw	r1, r9, #2296
	push	{r1}
	addw	r0, r9, #2191
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #22
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-4]
	ldr	r0, [r7, #28]
	push	{r0}
	mov	r0, r11
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-4]
	addw	r1, r9, #2308
	push	{r1}
	addw	r0, r9, #2214
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	rec
	add	sp, #12
	movs	r0, #1
	b	kL0
kL1:
	addw	r0, r9, #1044
	movs	r1, #0
	str	r1, [r0]
	movs	r5, #0
kL2:
	cmp	r5, r11
	bge	kL3
kL84:
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL6
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL8
kL7:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL4:
	cmp	r1, #0
	beq	kL5
kL83:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL83
kL5:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL6:
	mov	r0, r5
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL9:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r5, r5, #1
	cmp	r5, r11
	blt	kL84
kL3:
	addw	r1, r9, #1044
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
	blo	kL8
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
kL85:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL85
kL12:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL13:
	movs	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL8
kL15:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL16:
	cmp	r1, r2
	bhs	kL17
kL86:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL86
kL17:
	subw	r1, r7, #16
	str	r0, [r1]
	mov	r4, r11
kL18:
	cmp	r4, #1
	ble	kL19
kL87:
kL20:
	subs	r0, r4, #1
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL22:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #47
kL21:
	bne	kL19
	subs	r0, r4, #1
	ldr	r2, [r9, #1044]
	cmp	r0, r2
	bhs	kL10
kL23:
	mov	r1, r0
	movs	r0, #0
	addw	r2, r9, #1044
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	subs	r4, r4, #1
	cmp	r4, #1
	bgt	kL87
kL19:
	movs	r4, #0
kL24:
	mov	r0, r4
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL26:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #0
	beq	kL25
	mov	r0, r4
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL31:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #47
	bne	kL33
kL29:
	cmp	r4, #0
kL30:
	ble	kL33
kL27:
	adds	r0, r4, #1
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL32:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #0
kL28:
	beq	kL33
	mov	r0, r4
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL34:
	ldr	r3, [r1, #8]
	ldrb	r10, [r0, r3]
	mov	r0, r4
	ldr	r2, [r9, #1044]
	cmp	r0, r2
	bhs	kL10
kL35:
	mov	r1, r0
	movs	r0, #0
	addw	r2, r9, #1044
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	bge	kL36
	movs	r0, #1
	b	kL37
kL36:
	movs	r0, #1
kL38:
	ldr	r1, [r7, #-16]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL37:
	cmp	r0, #0
	beq	kL40
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #40
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL41
	addw	r1, r9, #2320
	push	{r1}
	addw	r0, r9, #2216
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #7
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-28]
	movs	r0, #0
	str	r0, [r7, #-32]
kL42:
	ldr	r1, [r7, #-32]
	ldr	r0, [r9, #1044]
	cmp	r1, r0
	bge	kL43
kL88:
kL44:
	ldr	r0, [r7, #-32]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL46:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #0
kL45:
	beq	kL43
	ldr	r1, [r7, #-32]
	adds	r0, r1, #1
	str	r0, [r7, #-32]
	ldr	r1, [r7, #-32]
	ldr	r0, [r9, #1044]
	cmp	r1, r0
	blt	kL88
kL43:
	addw	r0, r9, #1044
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-28]
	addw	r1, r9, #2332
	push	{r1}
	addw	r0, r9, #2224
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #8
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	bl	rec
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #12
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL0
kL41:
kL40:
	mov	r0, r4
	ldr	r2, [r9, #1044]
	cmp	r0, r2
	bhs	kL10
kL47:
	addw	r2, r9, #1044
	ldr	r3, [r2, #8]
	strb	r10, [r3, r0]
kL33:
	adds	r4, r4, #1
	b	kL24
kL25:
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	bge	kL48
	movs	r0, #1
	b	kL49
kL48:
	movs	r0, #1
kL50:
	ldr	r1, [r7, #-16]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL49:
	cmp	r0, #0
	beq	kL51
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #40
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL52
	addw	r1, r9, #2344
	push	{r1}
	addw	r0, r9, #2233
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #7
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-36]
	movs	r5, #0
kL53:
	ldr	r0, [r9, #1044]
	cmp	r5, r0
	bge	kL54
kL89:
kL55:
	mov	r0, r5
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL10
kL57:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #0
kL56:
	beq	kL54
	adds	r5, r5, #1
	ldr	r0, [r9, #1044]
	cmp	r5, r0
	blt	kL89
kL54:
	addw	r0, r9, #1044
	push	{r0}
	mov	r0, r5
	push	{r0}
	ldr	r0, [r7, #-36]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-36]
	addw	r1, r9, #2356
	push	{r1}
	addw	r0, r9, #2241
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #8
	push	{r0}
	ldr	r0, [r7, #-36]
	push	{r0}
	bl	rec
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #12
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL0
kL52:
kL51:
	subw	r1, r7, #12
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
kL0:
	mov	sp, r7
	pop	{r4, r5, r10, r7, r11, pc}
kL39:
	push	{r0}
	addw	r0, r9, #2100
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
kL10:
	push	{r0}
	addw	r0, r9, #2100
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
kL8:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #2080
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
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	str	r1, [r9, #2404]
	str	r2, [r9, #2408]
	push	{r4, r7, lr}
	mov	r7, sp
	movw	r1, #24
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
	bne	kL58
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #2080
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
kL58:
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
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL63
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL65
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL65
kL62:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL60:
	cmp	r2, #0
	beq	kL61
kL90:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL90
kL61:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL63:
kL64:
	ldr	r0, [r9, #2404]
	str	r0, [r7, #-4]
	movs	r0, #0
	str	r0, [r7, #-8]
	movs	r4, #1
kL66:
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	bge	kL67
kL91:
	mov	r0, r4
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	movs	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL71
kL70:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
	bne	kL72
kL68:
	ldr	r1, [r9, #8]
	cmp	r1, #2
kL69:
	ble	kL72
	movs	r0, #0
	str	r0, [r7, #-16]
	movs	r0, #1
	str	r0, [r7, #-20]
kL73:
	ldr	r2, [r7, #-20]
	ldr	r1, [r9, #8]
	subs	r0, r1, #1
	cmp	r2, r0
	bge	kL74
	ldr	r0, [r7, #-20]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL71
kL75:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #112
	beq	kL76
	movs	r0, #1
	str	r0, [r7, #-16]
kL76:
	ldr	r1, [r7, #-20]
	adds	r0, r1, #1
	str	r0, [r7, #-20]
	b	kL73
kL74:
	ldr	r0, [r7, #-16]
	cmp	r0, #0
	beq	kL77
	addw	r1, r9, #2368
	push	{r1}
	addw	r0, r9, #2250
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #25
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL77:
	movs	r0, #1
	str	r0, [r7, #-8]
	b	kL78
kL72:
	ldr	r0, [r7, #-8]
	cmp	r0, #0
	beq	kL79
	addw	r0, r9, #8
	push	{r0}
	ldr	r1, [r9, #8]
	subs	r0, r1, #1
	push	{r0}
	bl	mkp
	add	sp, #8
	cmp	r0, #0
	beq	kL81
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL80:
	b	kL81
kL79:
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #40
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL82
	addw	r1, r9, #2380
	push	{r1}
	addw	r0, r9, #2276
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	addw	r1, r9, #2392
	push	{r1}
	addw	r0, r9, #2284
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
kL82:
kL81:
kL78:
	adds	r4, r4, #1
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	blt	kL91
kL67:
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL59:
	mov	sp, r7
	pop	{r4, r7, pc}
kL71:
	push	{r0}
	addw	r0, r9, #2100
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
kL65:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #2080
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
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
	.byte	109, 107, 100, 105, 114, 58, 32, 112, 97, 116, 104, 32, 116, 111, 111, 32
	.byte	108, 111, 110, 103, 58, 32, 0
	.byte	10, 0
	.byte	109, 107, 100, 105, 114, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	109, 107, 100, 105, 114, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 109, 107, 100, 105, 114, 32, 91, 45, 112
	.byte	93, 32, 100, 105, 114, 46, 46, 46, 10, 0
	.byte	109, 107, 100, 105, 114, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	0, 0, 0
	.byte	22, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	25, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
