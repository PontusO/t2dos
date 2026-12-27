	.syntax unified
	.thumb
	.text
	.global	argz
	.global	rec
	.global	msg
	.global	scmp
scmp:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #16]
	ldr	r1, [r0]
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r1, r0
	beq	kL1
	movs	r0, #0
	b	kL0
kL1:
	movs	r4, #0
kL2:
	ldr	r0, [r7, #16]
	ldr	r0, [r0]
	cmp	r4, r0
	bge	kL3
kL125:
	mov	r0, r4
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL5
kL4:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	mov	r0, r4
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL5
kL6:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	pop	{r1}
	cmp	r1, r0
	beq	kL7
	movs	r0, #0
	b	kL0
kL7:
	adds	r4, r4, #1
	ldr	r0, [r7, #16]
	ldr	r0, [r0]
	cmp	r4, r0
	blt	kL125
kL3:
	movs	r0, #1
kL0:
	mov	sp, r7
	pop	{r4, r7, pc}
kL5:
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
	.global	cpys
cpys:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #16]
	movs	r1, #0
	str	r1, [r0]
	movs	r4, #0
kL9:
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq	kL10
	addw	r1, r7, #16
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
	blo	kL15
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
kL126:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL126
kL12:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL13:
	mov	r0, r4
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL17
kL16:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	b	kL9
kL10:
kL8:
	mov	sp, r7
	pop	{r4, r7, pc}
kL17:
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
	.global	joinf
joinf:
	push	{r4, r5, r10, r7, lr}
	mov	r7, sp
	sub	sp, #16
	ldr	r0, [r7, #24]
	ldr	r1, [r0]
	subs	r4, r1, #1
	ldr	r0, [r7, #20]
	ldr	r1, [r0]
	subs	r10, r1, #1
	adds	r1, r4, r10
	adds	r1, r1, #2
	cmp	r1, #200
	ble	kL19
	addw	r1, r9, #1304
	push	{r1}
	addw	r0, r9, #1155
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #19
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-12]
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-12]
	addw	r1, r9, #1316
	push	{r1}
	addw	r0, r9, #1175
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-12]
	ldr	r0, [r7, #20]
	push	{r0}
	mov	r0, r10
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-12]
	addw	r1, r9, #1328
	push	{r1}
	addw	r0, r9, #1177
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	bl	rec
	add	sp, #12
	movs	r0, #1
	negs	r0, r0
	b	kL18
kL19:
	ldr	r0, [r7, #28]
	movs	r1, #0
	str	r1, [r0]
	movs	r5, #0
kL20:
	cmp	r5, r4
	bge	kL21
kL128:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL24
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL25:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL22:
	cmp	r1, #0
	beq	kL23
kL127:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL127
kL23:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL24:
	mov	r0, r5
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL27:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r5, r5, #1
	cmp	r5, r4
	blt	kL128
kL21:
	cmp	r4, #0
	bne	kL29
	movs	r0, #1
	b	kL30
kL29:
	subs	r0, r4, #1
	addw	r1, r7, #24
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL31:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #47
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL30:
	cmp	r0, #0
	beq	kL32
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL35
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL36:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL33:
	cmp	r1, #0
	beq	kL34
kL129:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL129
kL34:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL35:
	movs	r0, #47
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
kL32:
	movs	r5, #0
kL37:
	cmp	r5, r10
	bge	kL38
kL131:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL41
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL42:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL39:
	cmp	r1, #0
	beq	kL40
kL130:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL130
kL40:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL41:
	mov	r0, r5
	addw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL28
kL43:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r5, r5, #1
	cmp	r5, r10
	blt	kL131
kL38:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL46
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL26
kL47:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL44:
	cmp	r1, #0
	beq	kL45
kL132:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL132
kL45:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL46:
	movs	r0, #0
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movs	r0, #0
kL18:
	mov	sp, r7
	pop	{r4, r5, r10, r7, pc}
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
kL26:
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
	.global	rm1
rm1:
	push	{r4, r10, r11, r7, lr}
	mov	r7, sp
	sub	sp, #48
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL50
kL49:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL51:
	cmp	r1, r2
	bhs	kL52
kL133:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL133
kL52:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL50
kL53:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL54:
	cmp	r1, r2
	bhs	kL55
kL134:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL134
kL55:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL50
kL56:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL57:
	cmp	r1, r2
	bhs	kL58
kL135:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL135
kL58:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-16]
	ldr	r0, [r9, #0]
	adds	r2, r0, #80
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL50
kL59:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL60:
	cmp	r1, r2
	bhs	kL61
kL136:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL136
kL61:
	str	r0, [r7, #-20]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL50
kL62:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL63:
	cmp	r1, r2
	bhs	kL64
kL137:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL137
kL64:
	str	r0, [r7, #-24]
	ldr	r0, [r7, #28]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-24]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	bge	kL65
	ldr	r0, [r7, #24]
	cmp	r0, #0
	beq	kL66
	movs	r0, #0
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL66:
	addw	r1, r9, #1340
	push	{r1}
	addw	r0, r9, #1179
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	addw	r1, r9, #1352
	push	{r1}
	addw	r0, r9, #1184
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL65:
	movs	r0, #1
kL67:
	ldr	r1, [r7, #-24]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
	bne	kL69
	ldr	r0, [r7, #28]
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #38
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL70
	addw	r1, r9, #1364
	push	{r1}
	addw	r0, r9, #1193
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	addw	r1, r9, #1376
	push	{r1}
	addw	r0, r9, #1198
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL70:
	movs	r0, #0
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL69:
	ldr	r0, [r7, #20]
	cmp	r0, #0
	bne	kL71
	addw	r1, r9, #1388
	push	{r1}
	addw	r0, r9, #1207
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	addw	r1, r9, #1400
	push	{r1}
	addw	r0, r9, #1212
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL71:
	movw	r11, #0
	movs	r0, #0
	str	r0, [r7, #-32]
	movs	r0, #0
	str	r0, [r7, #-36]
kL72:
	movs	r0, #1
	cmp	r0, #0
	beq	kL73
kL142:
	ldr	r0, [r7, #28]
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #42
	bl	kLsys
	add	sp, #4
	mov	r11, r0
	cmp	r11, #0
	bge	kL74
	addw	r1, r9, #1412
	push	{r1}
	addw	r0, r9, #1229
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	addw	r1, r9, #1424
	push	{r1}
	addw	r0, r9, #1234
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL74:
	mov	r0, r11
	push	{r0}
	ldr	r0, [r7, #-20]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #43
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	bne	kL75
	mov	r0, r11
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #44
	bl	kLsys
	add	sp, #4
	b	kL73
kL75:
	mov	r0, r11
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #44
	bl	kLsys
	add	sp, #4
	movs	r0, #0
	str	r0, [r7, #-32]
	ldr	r1, [r7, #-20]
	adds	r10, r0, r1
kL76:
	ldr	r1, [r7, #-32]
	cmp	r1, #64
	bge	kL77
kL138:
kL78:
	ldr	r0, [r7, #-32]
	cmp	r0, #76
	bhs	kL81
kL80:
	ldrb	r1, [r10]
	cmp	r1, #0
kL79:
	beq	kL77
	ldr	r1, [r7, #-32]
	adds	r0, r1, #1
	str	r0, [r7, #-32]
	adds	r10, r10, #1
	ldr	r1, [r7, #-32]
	cmp	r1, #64
	blt	kL138
kL77:
	ldr	r0, [r7, #-16]
	movs	r1, #0
	str	r1, [r0]
	movs	r0, #0
	str	r0, [r7, #-36]
	ldr	r1, [r7, #-20]
	adds	r4, r0, r1
kL82:
	ldr	r1, [r7, #-36]
	ldr	r0, [r7, #-32]
	cmp	r1, r0
	bge	kL83
kL140:
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL86
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL50
kL87:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL84:
	cmp	r1, #0
	beq	kL85
kL139:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL139
kL85:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL86:
	ldr	r0, [r7, #-36]
	cmp	r0, #76
	bhs	kL81
kL88:
	ldrb	r0, [r4]
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-36]
	adds	r0, r1, #1
	str	r0, [r7, #-36]
	adds	r4, r4, #1
	ldr	r1, [r7, #-36]
	ldr	r0, [r7, #-32]
	cmp	r1, r0
	blt	kL140
kL83:
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL91
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL50
kL92:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL89:
	cmp	r1, #0
	beq	kL90
kL141:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL141
kL90:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL91:
	movs	r0, #0
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r7, #-12]
	ldr	r1, [r0]
	cmp	r1, #0
	ble	kL95
kL93:
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	scmp
	add	sp, #8
	cmp	r0, #0
kL94:
	beq	kL95
	addw	r1, r9, #1436
	push	{r1}
	addw	r0, r9, #1243
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #4
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-40]
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #28]
	ldr	r1, [r0]
	subs	r0, r1, #1
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-40]
	addw	r1, r9, #1448
	push	{r1}
	addw	r0, r9, #1248
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #11
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-40]
	ldr	r0, [r7, #-16]
	push	{r0}
	ldr	r0, [r7, #-16]
	ldr	r1, [r0]
	subs	r0, r1, #1
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-40]
	addw	r1, r9, #1460
	push	{r1}
	addw	r0, r9, #1260
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	bl	rec
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL95:
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	cpys
	add	sp, #8
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	joinf
	add	sp, #12
	cmp	r0, #0
	bge	kL96
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL96:
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	rm1
	add	sp, #12
	cmp	r0, #0
	beq	kL72
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL97:
	movs	r0, #1
	cmp	r0, #0
	bne	kL142
kL73:
	ldr	r0, [r7, #28]
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #41
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL98
	addw	r1, r9, #1472
	push	{r1}
	addw	r0, r9, #1262
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	addw	r1, r9, #1484
	push	{r1}
	addw	r0, r9, #1267
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	b	kL48
kL98:
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
kL48:
	mov	sp, r7
	pop	{r4, r10, r11, r7, pc}
kL68:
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
kL81:
	push	{r0}
	addw	r0, r9, #1064
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #76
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
kL50:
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
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	str	r1, [r9, #1508]
	str	r2, [r9, #1512]
	push	{r4, r10, r11, r7, lr}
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
	bne	kL99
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
kL99:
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
	ble	kL104
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL106
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL106
kL103:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL101:
	cmp	r2, #0
	beq	kL102
kL143:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL143
kL102:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL104:
kL105:
	ldr	r0, [r9, #1508]
	str	r0, [r7, #-4]
	movs	r0, #0
	str	r0, [r7, #-8]
	movw	r10, #0
	movs	r4, #0
	movw	r11, #1
kL107:
	ldr	r0, [r7, #-4]
	cmp	r11, r0
	bge	kL108
kL144:
	mov	r0, r11
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	bl	argz
	add	sp, #8
	movs	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL112
kL111:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
	bne	kL113
kL109:
	ldr	r1, [r9, #8]
	cmp	r1, #2
kL110:
	ble	kL113
	movs	r0, #0
	str	r0, [r7, #-24]
	movs	r0, #1
	str	r0, [r7, #-28]
kL114:
	ldr	r2, [r7, #-28]
	ldr	r1, [r9, #8]
	subs	r0, r1, #1
	cmp	r2, r0
	bge	kL115
	ldr	r0, [r7, #-28]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL112
kL116:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #114
	bne	kL117
	movs	r4, #1
	b	kL118
kL117:
	ldr	r0, [r7, #-28]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL112
kL119:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #102
	bne	kL120
	movw	r10, #1
	b	kL121
kL120:
	movs	r0, #1
	str	r0, [r7, #-24]
kL121:
kL118:
	ldr	r1, [r7, #-28]
	adds	r0, r1, #1
	str	r0, [r7, #-28]
	b	kL114
kL115:
	ldr	r0, [r7, #-24]
	cmp	r0, #0
	beq	kL123
	addw	r1, r9, #1496
	push	{r1}
	addw	r0, r9, #1276
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movs	r0, #24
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
kL122:
	b	kL123
kL113:
	addw	r0, r9, #8
	push	{r0}
	mov	r0, r10
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rm1
	add	sp, #12
	cmp	r0, #0
	beq	kL124
	movs	r0, #1
	str	r0, [r7, #-8]
kL124:
kL123:
	adds	r11, r11, #1
	ldr	r0, [r7, #-4]
	cmp	r11, r0
	blt	kL144
kL108:
	ldr	r0, [r7, #-8]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL100:
	mov	sp, r7
	pop	{r4, r10, r11, r7, pc}
kL112:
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
kL106:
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
	.byte	114, 109, 58, 32, 112, 97, 116, 104, 32, 116, 111, 111, 32, 108, 111, 110
	.byte	103, 58, 32, 0
	.byte	47, 0
	.byte	10, 0
	.byte	114, 109, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	114, 109, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	114, 109, 58, 32, 0
	.byte	32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121, 10
	.byte	0
	.byte	114, 109, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	114, 109, 58, 32, 0
	.byte	58, 32, 115, 116, 117, 99, 107, 32, 111, 110, 32, 0
	.byte	10, 0
	.byte	114, 109, 58, 32, 0
	.byte	32, 102, 97, 105, 108, 101, 100, 10, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 114, 109, 32, 91, 45, 114, 102, 93, 32
	.byte	102, 105, 108, 101, 46, 46, 46, 10, 0
	.byte	0, 0, 0
	.byte	19, 0, 0, 0, 19, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	16, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	24, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
# KOPTFIRE 19 rm1 e stride 1 step 1
# KOPTFIRE 19 rm1 e stride 1 step 1
