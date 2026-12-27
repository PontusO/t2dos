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
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #8
	ldr	r4, [r7, #28]
	movs	r0, #1
	str	r0, [r7, #-4]
	ldr	r0, [r7, #24]
	cmp	r0, #0
	beq	kL1
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne	kL2
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL2:
	ldr	r0, [r7, #40]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	pad
	add	sp, #8
	movs	r0, #0
	str	r0, [r7, #-4]
kL1:
	ldr	r0, [r7, #20]
	cmp	r0, #0
	beq	kL3
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne	kL4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL4:
	ldr	r0, [r7, #36]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	pad
	add	sp, #8
	movs	r0, #0
	str	r0, [r7, #-4]
kL3:
	ldr	r0, [r7, #16]
	cmp	r0, #0
	beq	kL5
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne	kL6
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL6:
	ldr	r0, [r7, #32]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	pad
	add	sp, #8
	movs	r0, #0
	str	r0, [r7, #-4]
kL5:
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	addw	r0, r9, #8
	push	{r0}
	ldr	r1, [r9, #8]
	subs	r0, r1, #1
	push	{r0}
	movw	r0, #1022
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r5, r0
	cmp	r5, #0
	ble	kL7
	movs	r0, #10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL7:
	movs	r0, #0
kL0:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	str	r1, [r9, #1392]
	str	r2, [r9, #1396]
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	movw	r1, #128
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
	bne	kL8
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #1044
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
kL8:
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
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL13
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL15
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL15
kL12:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL10:
	cmp	r2, #0
	beq	kL11
kL128:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL128
kL11:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL13:
kL14:
	ldr	r0, [r9, #1392]
	str	r0, [r7, #-4]
	movs	r0, #0
	str	r0, [r7, #-8]
	movs	r0, #0
	str	r0, [r7, #-12]
	movs	r0, #0
	str	r0, [r7, #-16]
	movs	r6, #0
	movs	r4, #1
kL16:
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	bge	kL17
kL131:
	ldr	r1, [r9, #1392]
	cmp	r4, r1
	bhs	kL18
	ldr	r1, [r9, #1396]
	lsl	r0, r4, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #8
	ldr	r3, [r0, #4]
	movs	r0, #0
kL19:
	cmp	r0, r3
	blo	kL20
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL21
	add	r0, #1
	mov	r2, r3
	b	kL25
kL20:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL21
	add	r0, #1
	b	kL19
kL21:
	mov	r1, r0
	addw	r3, r9, #8
	ldr	r3, [r3, #8]
	movs	r0, #0
kL22:
	cmp	r0, r1
	bhs	kL23
kL129:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo	kL129
kL23:
	str	r0, [r9, #8]
	b	kL24
kL18:
	movw	r0, #65535
	movt	r0, #65535
kL24:
	ldr	r1, [r9, #8]
	cmp	r1, #2
	blt	kL17
kL26:
	movs	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL27:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
	bne	kL17
kL29:
	movs	r5, #1
kL30:
	ldr	r0, [r9, #8]
	cmp	r5, r0
	bge	kL31
kL130:
	mov	r0, r5
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL32:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #108
	bne	kL33
	movs	r0, #1
	str	r0, [r7, #-8]
	b	kL34
kL33:
	mov	r0, r5
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL35:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #119
	bne	kL36
	movs	r0, #1
	str	r0, [r7, #-12]
	b	kL37
kL36:
	mov	r0, r5
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL38:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #99
	bne	kL39
	movs	r0, #1
	str	r0, [r7, #-16]
	b	kL40
kL39:
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #1155
	push	{r0}
	movs	r0, #20
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #20
	bhi	kL42
kL41:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	mov	r0, r5
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL43:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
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
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL40:
kL37:
kL34:
	movs	r6, #1
	adds	r5, r5, #1
	ldr	r0, [r9, #8]
	cmp	r5, r0
	blt	kL130
kL31:
	adds	r4, r4, #1
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	blt	kL131
kL17:
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	blt	kL44
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #1176
	push	{r0}
	movs	r0, #33
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #33
	bhi	kL46
kL45:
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
kL44:
	cmp	r6, #0
	bne	kL47
	movs	r0, #1
	str	r0, [r7, #-8]
	movs	r0, #1
	str	r0, [r7, #-12]
	movs	r0, #1
	str	r0, [r7, #-16]
kL47:
	ldr	r1, [r7, #-4]
	subs	r0, r1, r4
	str	r0, [r7, #-32]
	ldr	r1, [r7, #-8]
	ldr	r0, [r7, #-12]
	adds	r1, r1, r0
	ldr	r0, [r7, #-16]
	adds	r0, r1, r0
	str	r0, [r7, #-36]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-40]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL15
kL48:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL49:
	cmp	r1, r2
	bhs	kL50
kL132:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL132
kL50:
	subw	r1, r7, #44
	str	r0, [r1]
	movw	r11, #0
	mov	r10, r4
kL51:
	ldr	r0, [r7, #-4]
	cmp	r10, r0
	bge	kL52
kL133:
	mov	r0, r10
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
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	bne	kL57
kL53:
	movs	r0, #1
	cmp	r0, #3
	bhs	kL56
kL55:
	ldr	r1, [r7, #-44]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
kL54:
	bne	kL57
	movs	r0, #0
	cmp	r0, #3
	bhs	kL56
kL58:
	ldr	r1, [r7, #-44]
	lsl	r0, r0, #2
	ldr	r0, [r0, r1]
	adds	r11, r11, r0
kL57:
	adds	r10, r10, #1
	ldr	r0, [r7, #-4]
	cmp	r10, r0
	blt	kL133
kL52:
	mov	r0, r11
	push	{r0}
	bl	digits
	add	sp, #4
	str	r0, [r7, #-56]
	ldr	r1, [r7, #-36]
	cmp	r1, #1
	bne	kL61
kL59:
	ldr	r1, [r7, #-32]
	cmp	r1, #1
kL60:
	bne	kL61
	movs	r0, #1
	str	r0, [r7, #-56]
kL61:
	movs	r0, #0
	str	r0, [r7, #-60]
	movs	r0, #0
	str	r0, [r7, #-64]
	movs	r0, #0
	str	r0, [r7, #-68]
	movs	r0, #0
	str	r0, [r7, #-72]
	ldr	r0, [r9, #0]
	movw	r1, #2048
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL15
kL62:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL63:
	cmp	r1, r2
	bhs	kL64
kL134:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL134
kL64:
	subw	r1, r7, #76
	str	r0, [r1]
	str	r4, [r7, #-80]
kL65:
	ldr	r1, [r7, #-80]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge	kL66
kL136:
	ldr	r0, [r7, #-80]
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	movs	r0, #0
	str	r0, [r7, #-84]
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-44]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	beq	kL67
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
	movs	r0, #1
	str	r0, [r7, #-84]
kL67:
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	bne	kL71
kL68:
	movs	r0, #1
	cmp	r0, #3
	bhs	kL56
kL70:
	ldr	r1, [r7, #-44]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
kL69:
	beq	kL71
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
	movs	r0, #1
	str	r0, [r7, #-84]
kL71:
	movs	r0, #1
	negs	r0, r0
	str	r0, [r7, #-88]
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	bne	kL72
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
	str	r0, [r7, #-88]
	ldr	r1, [r7, #-88]
	cmp	r1, #0
	bge	kL73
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
	movs	r0, #1
	str	r0, [r7, #-84]
kL73:
kL72:
	movw	r11, #0
	movw	r10, #0
	movs	r0, #0
	str	r0, [r7, #-100]
	movs	r0, #0
	str	r0, [r7, #-104]
	movs	r0, #0
	str	r0, [r7, #-108]
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	bne	kL74
	movs	r0, #0
	str	r0, [r7, #-112]
kL75:
	movs	r0, #1
	cmp	r0, #0
	beq	kL76
kL135:
	ldr	r0, [r7, #-88]
	push	{r0}
	ldr	r0, [r7, #-76]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi	kL78
kL77:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #34
	bl	kLsys
	add	sp, #12
	str	r0, [r7, #-112]
	ldr	r1, [r7, #-112]
	cmp	r1, #0
	bge	kL79
	movs	r0, #1
	str	r0, [r7, #-108]
	b	kL76
kL79:
	ldr	r1, [r7, #-112]
	cmp	r1, #0
	beq	kL76
kL80:
	ldr	r1, [r7, #-100]
	ldr	r0, [r7, #-112]
	adds	r0, r1, r0
	str	r0, [r7, #-100]
	movs	r0, #0
	str	r0, [r7, #-116]
	ldr	r1, [r7, #-76]
	adds	r4, r0, r1
kL81:
	ldr	r1, [r7, #-116]
	ldr	r0, [r7, #-112]
	cmp	r1, r0
	bge	kL75
	ldr	r0, [r7, #-116]
	movw	r1, #2048
	cmp	r0, r1
	bhs	kL84
kL83:
	ldrb	r0, [r4]
	str	r0, [r7, #-120]
	ldr	r1, [r7, #-120]
	cmp	r1, #10
	bne	kL85
	adds	r11, r11, #1
kL85:
	ldr	r1, [r7, #-120]
	cmp	r1, #32
	bne	kL94
	movs	r0, #1
	b	kL95
kL94:
	ldr	r1, [r7, #-120]
	cmp	r1, #10
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL95:
	cmp	r0, #0
	beq	kL92
	movs	r0, #1
	b	kL93
kL92:
	ldr	r1, [r7, #-120]
	cmp	r1, #9
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL93:
	cmp	r0, #0
	beq	kL90
	movs	r0, #1
	b	kL91
kL90:
	ldr	r1, [r7, #-120]
	cmp	r1, #13
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL91:
	cmp	r0, #0
	beq	kL88
	movs	r0, #1
	b	kL89
kL88:
	ldr	r1, [r7, #-120]
	cmp	r1, #11
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL89:
	cmp	r0, #0
	beq	kL86
	movs	r0, #1
	b	kL87
kL86:
	ldr	r1, [r7, #-120]
	cmp	r1, #12
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL87:
	cmp	r0, #0
	beq	kL96
	movs	r0, #0
	str	r0, [r7, #-104]
	b	kL97
kL96:
	ldr	r0, [r7, #-104]
	cmp	r0, #0
	bne	kL98
	movs	r0, #1
	str	r0, [r7, #-104]
	adds	r10, r10, #1
kL98:
kL97:
	ldr	r1, [r7, #-116]
	adds	r0, r1, #1
	str	r0, [r7, #-116]
	adds	r4, r4, #1
	b	kL81
kL82:
	movs	r0, #1
	cmp	r0, #0
	bne	kL135
kL76:
	ldr	r0, [r7, #-88]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
kL74:
	ldr	r0, [r7, #-84]
	cmp	r0, #0
	beq	kL99
	movs	r0, #1
	str	r0, [r7, #-72]
	b	kL100
kL99:
	ldr	r0, [r7, #-108]
	cmp	r0, #0
	beq	kL101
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
	movs	r0, #1
	str	r0, [r7, #-72]
	b	kL102
kL101:
	ldr	r1, [r7, #-60]
	adds	r0, r1, r11
	str	r0, [r7, #-60]
	ldr	r1, [r7, #-64]
	adds	r0, r1, r10
	str	r0, [r7, #-64]
	ldr	r1, [r7, #-68]
	ldr	r0, [r7, #-100]
	adds	r0, r1, r0
	str	r0, [r7, #-68]
	ldr	r0, [r7, #-80]
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	mov	r0, r11
	push	{r0}
	mov	r0, r10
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
	ldr	r1, [r7, #-80]
	adds	r0, r1, #1
	str	r0, [r7, #-80]
	ldr	r1, [r7, #-80]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt	kL136
kL66:
	ldr	r1, [r7, #-32]
	cmp	r1, #1
	ble	kL103
	addw	r0, r9, #8
	movs	r1, #0
	str	r1, [r0]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL106
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL15
kL107:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL104:
	cmp	r1, #0
	beq	kL105
kL137:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL137
kL105:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL106:
	movs	r0, #116
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL110
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL15
kL111:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL108:
	cmp	r1, #0
	beq	kL109
kL138:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL138
kL109:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL110:
	movs	r0, #111
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL114
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL15
kL115:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL112:
	cmp	r1, #0
	beq	kL113
kL139:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL139
kL113:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL114:
	movs	r0, #116
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL118
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL15
kL119:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL116:
	cmp	r1, #0
	beq	kL117
kL140:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL140
kL117:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL118:
	movs	r0, #97
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL122
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL15
kL123:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL120:
	cmp	r1, #0
	beq	kL121
kL141:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL141
kL121:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL122:
	movs	r0, #108
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL126
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL15
kL127:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL124:
	cmp	r1, #0
	beq	kL125
kL142:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL142
kL125:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL126:
	movs	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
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
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
	subw	r1, r7, #40
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL9:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
kL56:
	push	{r0}
	addw	r0, r9, #1064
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
kL84:
	push	{r0}
	addw	r0, r9, #1064
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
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
kL42:
	push	{r0}
	addw	r0, r9, #1107
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #20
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
kL46:
	push	{r0}
	addw	r0, r9, #1107
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #33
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
kL78:
	push	{r0}
	addw	r0, r9, #1107
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2048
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
kL15:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #1044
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
# KOPTFIRE 19 main chunk stride 1 step 1
