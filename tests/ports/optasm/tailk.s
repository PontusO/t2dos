	.syntax unified
	.thumb
	.text
	.global	argz
	.global	scan
scan:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #20]
kL1:
	ldr	r0, [r7, #24]
	ldr	r0, [r0]
	cmp	r4, r0
	bge.w	kL2
kL127:
kL3:
	mov	r0, r4
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL6
kL5:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #32
kL4:
	bne.w	kL2
	adds	r4, r4, #1
	ldr	r0, [r7, #24]
	ldr	r0, [r0]
	cmp	r4, r0
	blt.w	kL127
kL2:
	movw	r6, #0
	ldr	r0, [r7, #24]
	ldr	r0, [r0]
	cmp	r4, r0
	bge.w	kL10
kL7:
	mov	r0, r4
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL6
kL9:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
kL8:
	bne.w	kL10
	movw	r6, #1
	adds	r4, r4, #1
	b.w	kL11
kL10:
	ldr	r0, [r7, #24]
	ldr	r0, [r0]
	cmp	r4, r0
	bge.w	kL15
kL12:
	mov	r0, r4
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL6
kL14:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #43
kL13:
	bne.w	kL15
	adds	r4, r4, #1
kL15:
kL11:
	movw	r5, #0
kL16:
	ldr	r0, [r7, #24]
	ldr	r0, [r0]
	cmp	r4, r0
	bge.w	kL17
kL128:
kL20:
	mov	r0, r4
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL6
kL22:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #48
kL21:
	blt.w	kL17
kL18:
	mov	r0, r4
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL6
kL23:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #57
kL19:
	bgt.w	kL17
	mov	r1, r5
	movw	r0, #10
	muls	r0, r1
	push	{r0}
	mov	r0, r4
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL6
kL24:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	subs	r0, r1, #48
	pop	{r1}
	adds	r5, r1, r0
	adds	r4, r4, #1
	ldr	r0, [r7, #24]
	ldr	r0, [r0]
	cmp	r4, r0
	blt.w	kL128
kL17:
	cmp	r6, #0
	beq.w	kL25
	movw	r1, #0
	subs	r0, r1, r5
	b.w	kL0
kL25:
	mov	r0, r5
kL0:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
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
	push	{r4, r10, r11, r7, lr}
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
	blo.w	kL33
kL30:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL28:
	cmp	r2, #0
	beq.w	kL29
kL129:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL129
kL29:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL31:
kL32:
	ldr	r11, [r9, #2424]
	movw	r0, #10
	str	r0, [r7, #-8]
	movw	r4, #1
kL34:
	cmp	r4, r11
	bge.w	kL35
kL132:
	addw	r1, r9, #2424
	ldr	r1, [r1]
	cmp	r4, r1
	bhs.w	kL36
	addw	r1, r9, #2428
	ldr	r1, [r1]
	lsl	r0, r4, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #8
	ldr	r3, [r0, #4]
	movw	r0, #0
kL37:
	cmp	r0, r3
	blo.w	kL38
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL39
	add	r0, #1
	mov	r2, r3
	b.w	kL43
kL38:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL39
	add	r0, #1
	b.w	kL37
kL39:
	mov	r1, r0
	addw	r3, r9, #8
	ldr	r3, [r3, #8]
	movw	r0, #0
kL40:
	cmp	r0, r1
	bhs.w	kL41
kL130:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo.w	kL130
kL41:
	addw	r2, r9, #8
	str	r0, [r2]
	b.w	kL42
kL36:
	movw	r0, #65535
	movt	r0, #65535
kL42:
	ldr	r1, [r9, #8]
	cmp	r1, #2
	blt.w	kL35
kL44:
	movw	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL47
kL46:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
kL45:
	bne.w	kL35
kL48:
	ldr	r1, [r9, #8]
	cmp	r1, #2
	bne.w	kL54
kL51:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL47
kL53:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #110
kL52:
	bne.w	kL54
kL49:
	adds	r1, r4, #1
	cmp	r1, r11
kL50:
	bge.w	kL54
	adds	r4, r4, #1
	addw	r1, r9, #2424
	ldr	r1, [r1]
	cmp	r4, r1
	bhs.w	kL55
	addw	r1, r9, #2428
	ldr	r1, [r1]
	lsl	r0, r4, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #8
	ldr	r3, [r0, #4]
	movw	r0, #0
kL56:
	cmp	r0, r3
	blo.w	kL57
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL58
	add	r0, #1
	mov	r2, r3
	b.w	kL43
kL57:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL58
	add	r0, #1
	b.w	kL56
kL58:
	mov	r1, r0
	addw	r3, r9, #8
	ldr	r3, [r3, #8]
	movw	r0, #0
kL59:
	cmp	r0, r1
	bhs.w	kL60
kL131:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo.w	kL131
kL60:
	addw	r2, r9, #8
	str	r0, [r2]
	b.w	kL61
kL55:
	movw	r0, #65535
	movt	r0, #65535
kL61:
	addw	r0, r9, #8
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	scan
	add	sp, #8
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	b.w	kL34
kL54:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL47
kL65:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #48
	blt.w	kL67
kL63:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL47
kL66:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #57
kL64:
	bgt.w	kL67
	addw	r0, r9, #8
	push	{r0}
	movw	r0, #1
	push	{r0}
	bl	scan
	add	sp, #8
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	b.w	kL34
kL67:
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2191
	push	{r0}
	movw	r0, #27
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #27
	bhi.w	kL70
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
	cmp	r4, r11
	blt.w	kL132
kL35:
	cmp	r4, r11
	blt.w	kL71
	movs	r0, #1
	b.w	kL72
kL71:
	ldr	r1, [r7, #-8]
	cmp	r1, #0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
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
	cmp	r0, #27
	bhi.w	kL70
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
	subs	r0, r11, r4
	str	r0, [r7, #-16]
	movw	r0, #0
	str	r0, [r7, #-20]
	movw	r0, #0
	str	r0, [r7, #-24]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-28]
	ldr	r0, [r9, #0]
	movw	r1, #2048
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL33
kL75:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL76:
	cmp	r1, r2
	bhs.w	kL77
kL133:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL133
kL77:
	str	r0, [r7, #-32]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL33
kL78:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL79:
	cmp	r1, r2
	bhs.w	kL80
kL134:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL134
kL80:
	subw	r1, r7, #36
	str	r0, [r1]
	mov	r10, r4
kL81:
	cmp	r10, r11
	bge.w	kL82
kL141:
	mov	r0, r10
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-36]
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
	movw	r0, #1
	str	r0, [r7, #-20]
	b.w	kL84
kL83:
	movw	r0, #1
	cmp	r0, #3
	bhs.w	kL86
kL85:
	ldr	r1, [r7, #-36]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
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
	movw	r0, #1
	str	r0, [r7, #-20]
	b.w	kL88
kL87:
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
	mov	r4, r0
	cmp	r4, #0
	bge.w	kL89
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
	movw	r0, #1
	str	r0, [r7, #-20]
	b.w	kL90
kL89:
	ldr	r1, [r7, #-16]
	cmp	r1, #1
	ble.w	kL91
	ldr	r0, [r7, #-24]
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
	movw	r0, #1
	str	r0, [r7, #-24]
	movw	r0, #0
	str	r0, [r7, #-48]
	movw	r0, #10
	str	r0, [r7, #-52]
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL94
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
	str	r0, [r7, #-56]
kL95:
	ldr	r1, [r7, #-56]
	cmp	r1, #0
	ble.w	kL96
kL136:
	movw	r0, #0
	str	r0, [r7, #-60]
kL97:
	ldr	r1, [r7, #-60]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	bge.w	kL98
kL135:
	ldr	r0, [r7, #-60]
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL100
kL99:
	ldr	r1, [r7, #-32]
	ldrb	r1, [r0, r1]
	cmp	r1, #10
	bne.w	kL101
	ldr	r1, [r7, #-48]
	adds	r0, r1, #1
	str	r0, [r7, #-48]
kL101:
	ldr	r1, [r7, #-60]
	adds	r0, r1, #1
	str	r0, [r7, #-60]
	ldr	r1, [r7, #-60]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	blt.w	kL135
kL98:
	ldr	r1, [r7, #-56]
	subs	r0, r1, #1
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL100
kL102:
	ldr	r1, [r7, #-32]
	ldrb	r0, [r0, r1]
	str	r0, [r7, #-52]
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL94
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
	str	r0, [r7, #-56]
	ldr	r1, [r7, #-56]
	cmp	r1, #0
	bgt.w	kL136
kL96:
	ldr	r1, [r7, #-52]
	cmp	r1, #10
	beq.w	kL104
	ldr	r1, [r7, #-48]
	adds	r0, r1, #1
	str	r0, [r7, #-48]
kL104:
	ldr	r1, [r7, #-48]
	ldr	r0, [r7, #-8]
	subs	r0, r1, r0
	str	r0, [r7, #-64]
	mov	r0, r4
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
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL94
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
	str	r0, [r7, #-56]
kL106:
	ldr	r1, [r7, #-56]
	cmp	r1, #0
	ble.w	kL107
kL140:
	movw	r0, #0
	str	r0, [r7, #-68]
kL108:
	ldr	r1, [r7, #-68]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	bge.w	kL109
kL137:
kL110:
	ldr	r1, [r7, #-64]
	cmp	r1, #0
kL111:
	ble.w	kL109
	ldr	r0, [r7, #-68]
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL100
kL112:
	ldr	r1, [r7, #-32]
	ldrb	r1, [r0, r1]
	cmp	r1, #10
	bne.w	kL113
	ldr	r1, [r7, #-64]
	subs	r0, r1, #1
	str	r0, [r7, #-64]
kL113:
	ldr	r1, [r7, #-68]
	adds	r0, r1, #1
	str	r0, [r7, #-68]
	ldr	r1, [r7, #-68]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	blt.w	kL137
kL109:
	ldr	r1, [r7, #-68]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	bge.w	kL114
	ldr	r1, [r7, #-68]
	cmp	r1, #0
	bne.w	kL115
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	ldr	r0, [r7, #-56]
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL94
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
	ldr	r0, [r7, #-68]
	str	r0, [r7, #-72]
kL118:
	ldr	r1, [r7, #-72]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	bge.w	kL119
kL139:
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
	blo.w	kL33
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
kL138:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL138
kL121:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL122:
	ldr	r0, [r7, #-72]
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL100
kL124:
	ldr	r1, [r7, #-32]
	ldrb	r0, [r0, r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-72]
	adds	r0, r1, #1
	str	r0, [r7, #-72]
	ldr	r1, [r7, #-72]
	ldr	r0, [r7, #-56]
	cmp	r1, r0
	blt.w	kL139
kL119:
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1044]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL43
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
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL94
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
	str	r0, [r7, #-56]
	ldr	r1, [r7, #-56]
	cmp	r1, #0
	bgt.w	kL140
kL107:
	mov	r0, r4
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
	adds	r10, r10, #1
	cmp	r10, r11
	blt.w	kL141
kL82:
	subw	r1, r7, #28
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	ldr	r0, [r7, #-20]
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
	pop	{r4, r10, r11, r7, pc}
kL86:
	push	{r0}
	addw	r0, r9, #2100
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3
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
