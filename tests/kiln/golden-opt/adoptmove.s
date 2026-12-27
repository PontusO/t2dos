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
kL74:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL74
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
kL75:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL75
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
kL77:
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
kL76:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL76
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
	blt	kL77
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
	.global	mk
mk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL27
kL26:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL28:
	cmp	r1, r2
	bhs	kL29
kL78:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL78
kL29:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	movs	r1, #2
	str	r1, [r0]
	push	{r0}
	addw	r1, r9, #1155
	adds	r2, r1, #2
	ldr	r0, [sp]
	add	r0, #12
kL30:
	cmp	r1, r2
	bhs	kL31
kL79:
	ldrb	r3, [r1]
	strb	r3, [r0]
	add	r1, #1
	add	r0, #1
	cmp	r1, r2
	blo	kL79
kL31:
	pop	{r0}
	str	r0, [r7, #-8]
	ldr	r0, [r7, #-12]
	push	{r0}
	movs	r0, #2
	ldr	r1, [sp]
	str	r0, [r1, #0]
	ldr	r0, [r7, #-8]
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	ldr	r0, [r7, #-12]
	push	{r0}
	ldr	r1, [sp]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, #0
	bne	kL32
	cmp	r3, #0
	beq	kL33
kL32:
	adds	r0, r3, #3
	bic.w	r0, r0, #3
	addw	r0, r0, #12
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r0, [r9, #0]
	cmp	r2, r0
	blo	kL27
kL34:
	str	r2, [r9, #4]
	ldr	r0, [r1]
	str	r0, [r2]
	ldr	r0, [r1, #4]
	str	r0, [r2, #4]
	addw	r0, r2, #12
	str	r0, [r2, #8]
	push	{r2}
	ldr	r0, [r1]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	addw	r1, r2, #12
	adds	r2, r1, r0
kL35:
	cmp	r1, r2
	bhs	kL36
kL80:
	ldr	r0, [r3]
	str	r0, [r1]
	add	r3, #4
	add	r1, #4
	cmp	r1, r2
	blo	kL80
kL36:
	pop	{r2}
	ldr	r1, [sp]
	addw	r1, r1, #4
	str	r2, [r1]
kL33:
	add	sp, #4
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
kL25:
	mov	sp, r7
	pop	{r7, pc}
kL27:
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
	.global	takep
takep:
	push	{r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
kL37:
	mov	sp, r7
	pop	{r7, pc}
	.global	keep
keep:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r1, [r7, #-8]
	ldr	r0, [r7, #12]
	movs	r2, #8
kL39:
	ldr	r3, [r0]
	str	r3, [r1]
	add	r0, #4
	add	r1, #4
	subs	r2, #4
	bne	kL39
	ldr	r0, [r7, #-8]
	push	{r0}
	ldr	r1, [sp]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, #0
	bne	kL40
	cmp	r3, #0
	beq	kL41
kL40:
	adds	r0, r3, #3
	bic.w	r0, r0, #3
	addw	r0, r0, #12
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r0, [r9, #0]
	cmp	r2, r0
	blo	kL45
kL42:
	str	r2, [r9, #4]
	ldr	r0, [r1]
	str	r0, [r2]
	ldr	r0, [r1, #4]
	str	r0, [r2, #4]
	addw	r0, r2, #12
	str	r0, [r2, #8]
	push	{r2}
	ldr	r0, [r1]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	addw	r1, r2, #12
	adds	r2, r1, r0
kL43:
	cmp	r1, r2
	bhs	kL44
kL81:
	ldr	r0, [r3]
	str	r0, [r1]
	add	r3, #4
	add	r1, #4
	cmp	r1, r2
	blo	kL81
kL44:
	pop	{r2}
	ldr	r1, [sp]
	addw	r1, r1, #4
	str	r2, [r1]
kL41:
	add	sp, #4
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
kL38:
	mov	sp, r7
	pop	{r7, pc}
kL45:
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
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #24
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
	bne	kL46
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
kL46:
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
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL48:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL50:
	cmp	r1, r2
	bhs	kL51
kL82:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL82
kL51:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL52:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL53:
	cmp	r1, r2
	bhs	kL54
kL83:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL83
kL54:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	bl	mk
	ldr	r0, [sp]
	add	sp, #4
	str	r0, [r7, #-8]
	push	{r0}
	bl	takep
	add	sp, #4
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
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL55:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL56:
	cmp	r1, r2
	bhs	kL57
kL84:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL84
kL57:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL58:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL59:
	cmp	r1, r2
	bhs	kL60
kL85:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL85
kL60:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	bl	mk
	ldr	r0, [sp]
	add	sp, #4
	str	r0, [r7, #-12]
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL61:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL62:
	cmp	r1, r2
	bhs	kL63
kL86:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL86
kL63:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL64:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL65:
	cmp	r1, r2
	bhs	kL66
kL87:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL87
kL66:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	bl	keep
	ldr	r0, [sp]
	add	sp, #8
	str	r0, [r7, #-16]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL49
kL67:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL68:
	cmp	r1, r2
	bhs	kL69
kL88:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL88
kL69:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	movs	r1, #9
	str	r1, [r0]
	push	{r0}
	addw	r1, r9, #1158
	adds	r2, r1, #9
	ldr	r0, [sp]
	add	r0, #12
kL70:
	cmp	r1, r2
	bhs	kL71
kL89:
	ldrb	r3, [r1]
	strb	r3, [r0]
	add	r1, #1
	add	r0, #1
	cmp	r1, r2
	blo	kL89
kL71:
	pop	{r0}
	str	r0, [r7, #-20]
	ldr	r0, [r7, #-16]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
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
	movs	r0, #1
	ldr	r1, [r7, #-16]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL73
kL72:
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
kL47:
	mov	sp, r7
	pop	{r7, pc}
kL73:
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
kL49:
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
	.byte	72, 105, 0
	.byte	77, 85, 68, 77, 85, 68, 77, 85, 68, 0
