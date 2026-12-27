	.syntax unified
	.thumb
	.text
	.global	append_int
append_int:
	push	{r4, r5, r6, r7, r10, lr}
	mov	r7, sp
	ldr	r10, [r7, #24]
	ldr	r0, [r7, #28]
	ldr	r6, [r0]
	cmp	r10, #0
	bge	kL1
	addw	r1, r7, #28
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
kL64:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL64
kL3:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL4:
	movs	r0, #45
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
kL1:
	mov	r5, r10
	cmp	r5, #0
	ble	kL7
	movs	r1, #0
	subs	r5, r1, r5
kL7:
	cmp	r5, #0
	bne	kL8
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL11
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL6
kL12:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL9:
	cmp	r1, #0
	beq	kL10
kL65:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL65
kL10:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL11:
	movs	r0, #48
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	b	kL13
kL8:
	movs	r0, #1
	negs	r0, r0
	mov	r4, r0
kL14:
	mov	r1, r5
	movs	r0, #10
	sdiv	r0, r1, r0
	cmp	r4, r0
	blt	kL15
	mov	r1, r4
	movs	r0, #10
	muls	r0, r1
	mov	r4, r0
	b	kL14
kL15:
kL16:
	cmp	r4, #0
	bge	kL17
kL67:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL20
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL6
kL21:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL18:
	cmp	r1, #0
	beq	kL19
kL66:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL66
kL19:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL20:
	movs	r1, #48
	mov	r2, r5
	mov	r0, r4
	sdiv	r0, r2, r0
	adds	r0, r1, r0
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	mov	r1, r5
	mov	r0, r4
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	mov	r5, r0
	mov	r1, r4
	movs	r0, #10
	sdiv	r0, r1, r0
	mov	r4, r0
	cmp	r4, #0
	blt	kL67
kL17:
kL13:
	ldr	r0, [r7, #28]
	ldr	r1, [r0]
	subs	r0, r1, r6
kL0:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL6:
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
	.global	put_int
put_int:
	push	{r7, lr}
	mov	r7, sp
	addw	r0, r9, #8
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #8
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	append_int
	add	sp, #8
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #8]
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r2, [r9, #8]
	cmp	r0, r2
	bhi	kL24
kL23:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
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
	.global	main
main:
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	sub	sp, #56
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
	bne	kL25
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
kL25:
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
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL28
kL27:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL29:
	cmp	r1, r2
	bhs	kL30
kL68:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL68
kL30:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #80
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL28
kL31:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL32:
	cmp	r1, r2
	bhs	kL33
kL69:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL69
kL33:
	str	r0, [r7, #-12]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL36
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL28
kL37:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL34:
	cmp	r1, #0
	beq	kL35
kL70:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL70
kL35:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL36:
	movs	r0, #104
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL40
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL28
kL41:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL38:
	cmp	r1, #0
	beq	kL39
kL71:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL71
kL39:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL40:
	movs	r0, #101
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL44
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL28
kL45:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL42:
	cmp	r1, #0
	beq	kL43
kL72:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL72
kL43:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL44:
	movs	r0, #121
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-8]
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
	blo	kL28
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
kL73:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL73
kL47:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL48:
	movs	r0, #10
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r0, r9, #1155
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #40
	bl	kLsys
	add	sp, #4
	str	r0, [r7, #-16]
	addw	r0, r9, #1180
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #40
	bl	kLsys
	add	sp, #4
	mov	r11, r0
	addw	r0, r9, #1210
	push	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #32
	bl	kLsys
	add	sp, #8
	mov	r4, r0
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-8]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi	kL51
kL50:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	mov	r0, r4
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	addw	r0, r9, #1241
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #41
	bl	kLsys
	add	sp, #4
	mov	r10, r0
	addw	r0, r9, #1271
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #42
	bl	kLsys
	add	sp, #4
	mov	r5, r0
	mov	r0, r5
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #43
	bl	kLsys
	add	sp, #8
	str	r0, [r7, #-36]
kL52:
	ldr	r1, [r7, #-36]
	cmp	r1, #1
	bne	kL53
kL74:
	movs	r0, #0
	str	r0, [r7, #-40]
	ldr	r1, [r7, #-12]
	adds	r4, r0, r1
kL54:
	ldr	r0, [r7, #-40]
	cmp	r0, #76
	bhs	kL57
kL56:
	ldrb	r1, [r4]
	cmp	r1, #0
	beq	kL55
	ldr	r1, [r7, #-40]
	adds	r0, r1, #1
	str	r0, [r7, #-40]
	adds	r4, r4, #1
	b	kL54
kL55:
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r7, #-40]
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #76
	bhi	kL59
kL58:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #64
	cmp	r0, #76
	bhs	kL57
kL60:
	ldr	r1, [r7, #-12]
	ldrb	r2, [r0, r1]
	movs	r0, #65
	cmp	r0, #76
	bhs	kL57
kL61:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #256
	muls	r0, r1
	adds	r2, r2, r0
	movs	r0, #66
	cmp	r0, #76
	bhs	kL57
kL62:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #1
	muls	r0, r1
	adds	r2, r2, r0
	movs	r0, #67
	cmp	r0, #76
	bhs	kL57
kL63:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #256
	muls	r0, r1
	adds	r0, r2, r0
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	mov	r0, r5
	push	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #43
	bl	kLsys
	add	sp, #8
	str	r0, [r7, #-36]
	ldr	r1, [r7, #-36]
	cmp	r1, #1
	beq	kL74
kL53:
	mov	r0, r5
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #44
	bl	kLsys
	add	sp, #4
	addw	r0, r9, #1296
	push	{r0}
	addw	r0, r9, #1327
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #39
	bl	kLsys
	add	sp, #8
	mov	r6, r0
	addw	r0, r9, #1358
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #38
	bl	kLsys
	add	sp, #4
	mov	r5, r0
	addw	r0, r9, #1389
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #41
	bl	kLsys
	add	sp, #4
	mov	r4, r0
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	mov	r0, r11
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	mov	r0, r10
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	mov	r0, r6
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	mov	r0, r5
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	mov	r0, r4
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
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
kL26:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
kL57:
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
kL59:
	push	{r0}
	addw	r0, r9, #1107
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
kL51:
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
kL28:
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
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 47, 110, 101, 115, 116, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 47, 104, 101, 108, 108, 111, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 47, 110, 101, 115, 116, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 47, 104, 101, 108, 108, 111, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 47, 119, 111, 114, 108, 100, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 47, 119, 111, 114, 108, 100, 0
	.byte	47, 116, 109, 112, 47, 107, 105, 108, 110, 116, 101, 115, 116, 47, 102, 115
	.byte	112, 97, 116, 104, 114, 116, 95, 97, 0
# KOPTFIRE 19 main arr stride 1 step 1
