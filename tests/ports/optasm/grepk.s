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
kL184:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL184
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
kL185:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL185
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
kL187:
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
kL186:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL186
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
	blt	kL187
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
	movw	r1, #4152
	adds	r0, r9, r1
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
	movw	r1, #4215
	adds	r0, r9, r1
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
	.global	argz
	.global	rec
	.global	msg
	.global	low
low:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
	cmp	r4, #65
	blt	kL28
kL26:
	cmp	r4, #90
kL27:
	bgt	kL28
	adds	r0, r4, #32
	b	kL25
kL28:
	mov	r0, r4
kL25:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	same
same:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r5, [r7, #20]
	ldr	r4, [r7, #24]
	cmp	r4, #46
	bne	kL30
	movs	r0, #1
	b	kL29
kL30:
	ldr	r0, [r7, #16]
	cmp	r0, #0
	beq	kL31
	mov	r0, r4
	push	{r0}
	bl	low
	add	sp, #4
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	low
	add	sp, #4
	pop	{r1}
	cmp	r1, r0
	bne	kL32
	movs	r0, #1
	b	kL29
kL32:
	movs	r0, #0
	b	kL29
kL31:
	cmp	r4, r5
	bne	kL33
	movs	r0, #1
	b	kL29
kL33:
	movs	r0, #0
kL29:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	mh
mh:
	push	{r4, r10, r11, r7, lr}
	mov	r7, sp
	ldr	r11, [r7, #24]
	ldr	r10, [r7, #28]
	ldr	r4, [r7, #36]
	ldr	r0, [r7, #40]
	ldr	r0, [r0]
	cmp	r4, r0
	bne	kL35
	movs	r0, #1
	b	kL34
kL35:
	adds	r1, r4, #1
	ldr	r0, [r7, #40]
	ldr	r0, [r0]
	cmp	r1, r0
	bge	kL40
kL36:
	adds	r0, r4, #1
	addw	r1, r7, #40
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL39
kL38:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #42
kL37:
	bne	kL40
	ldr	r0, [r7, #40]
	push	{r0}
	adds	r0, r4, #2
	push	{r0}
	ldr	r0, [r7, #32]
	push	{r0}
	mov	r0, r10
	push	{r0}
	mov	r0, r11
	push	{r0}
	addw	r1, r7, #40
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr0
kL41:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	ms
	add	sp, #28
	b	kL34
kL40:
	addw	r1, r7, #40
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr0
kL44:
	ldr	r3, [r1, #8]
	ldrb	r1, [r4, r3]
	cmp	r1, #36
	bne	kL45
kL42:
	adds	r1, r4, #1
	ldr	r0, [r7, #40]
	ldr	r0, [r0]
	cmp	r1, r0
kL43:
	bne	kL45
	cmp	r10, r11
	bne	kL46
	movs	r0, #1
	b	kL34
kL46:
	movs	r0, #0
	b	kL34
kL45:
	cmp	r10, r11
	bge	kL51
kL47:
	addw	r1, r7, #40
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr0
kL49:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	push	{r0}
	addw	r1, r7, #32
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r10, r2
	bhs	kLr1
kL50:
	ldr	r3, [r1, #8]
	ldrb	r0, [r10, r3]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	same
	add	sp, #12
	cmp	r0, #0
kL48:
	beq	kL51
	ldr	r0, [r7, #40]
	push	{r0}
	adds	r0, r4, #1
	push	{r0}
	ldr	r0, [r7, #32]
	push	{r0}
	adds	r0, r10, #1
	push	{r0}
	mov	r0, r11
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	mh
	add	sp, #24
	b	kL34
kL51:
	movs	r0, #0
kL34:
	mov	sp, r7
	pop	{r4, r10, r11, r7, pc}
kL39:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kLr0:
	mov	r0, r4
	b	kL39
kLr1:
	mov	r0, r10
	b	kL39
	.global	ms
ms:
	push	{r4, r5, r6, r7, r10, lr}
	mov	r7, sp
	ldr	r5, [r7, #24]
	ldr	r10, [r7, #28]
	ldr	r6, [r7, #32]
	ldr	r4, [r7, #36]
kL53:
	movs	r0, #1
	cmp	r0, #0
	beq	kL54
kL188:
	ldr	r0, [r7, #48]
	push	{r0}
	ldr	r0, [r7, #44]
	push	{r0}
	ldr	r0, [r7, #40]
	push	{r0}
	mov	r0, r4
	push	{r0}
	mov	r0, r6
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	mh
	add	sp, #24
	cmp	r0, #0
	beq	kL55
	movs	r0, #1
	b	kL52
kL55:
	cmp	r4, r6
	blt	kL56
	movs	r0, #0
	b	kL52
kL56:
	mov	r0, r10
	push	{r0}
	addw	r1, r7, #40
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr2
kL57:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	same
	add	sp, #12
	cmp	r0, #0
	bne	kL59
	movs	r0, #0
	b	kL52
kL59:
	adds	r4, r4, #1
	movs	r0, #1
	cmp	r0, #0
	bne	kL188
kL54:
	movs	r0, #0
kL52:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL58:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kLr2:
	mov	r0, r4
	b	kL58
	.global	mch
mch:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	ldr	r6, [r7, #20]
	ldr	r5, [r7, #24]
	ldr	r0, [r7, #32]
	ldr	r1, [r0]
	cmp	r1, #0
	ble	kL65
kL61:
	movs	r0, #0
	addw	r1, r7, #32
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL64
kL63:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #94
kL62:
	bne	kL65
	ldr	r0, [r7, #32]
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	movs	r0, #0
	push	{r0}
	mov	r0, r5
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	mh
	add	sp, #24
	b	kL60
kL65:
	movs	r4, #0
kL66:
	movs	r0, #1
	cmp	r0, #0
	beq	kL67
kL189:
	ldr	r0, [r7, #32]
	push	{r0}
	movs	r0, #0
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	mov	r0, r4
	push	{r0}
	mov	r0, r5
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	mh
	add	sp, #24
	cmp	r0, #0
	beq	kL68
	movs	r0, #1
	b	kL60
kL68:
	cmp	r4, r5
	bne	kL69
	movs	r0, #0
	b	kL60
kL69:
	adds	r4, r4, #1
	movs	r0, #1
	cmp	r0, #0
	bne	kL189
kL67:
	movs	r0, #0
kL60:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
kL64:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	movw	r3, #4520
	str	r1, [r9, r3]
	movw	r3, #4524
	str	r2, [r9, r3]
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	movw	r1, #112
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
	bne	kL70
	movs	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
kL70:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	movw	r0, #1024
	str	r0, [r9, #12]
	addw	r0, r9, #20
	str	r0, [r9, #16]
	movw	r0, #1024
	str	r0, [r9, #1048]
	addw	r0, r9, #1056
	str	r0, [r9, #1052]
	movw	r0, #1024
	str	r0, [r9, #2084]
	addw	r0, r9, #2092
	str	r0, [r9, #2088]
	movw	r0, #1024
	str	r0, [r9, #3120]
	addw	r0, r9, #3128
	str	r0, [r9, #3124]
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL75
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL77
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL77
kL74:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL72:
	cmp	r2, #0
	beq	kL73
kL190:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL190
kL73:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL75:
kL76:
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #2080
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL81
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL77
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL77
kL80:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL78:
	cmp	r2, #0
	beq	kL79
kL191:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL191
kL79:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL81:
kL82:
	movw	r0, #4520
	ldr	r0, [r9, r0]
	str	r0, [r7, #-4]
	movs	r0, #0
	str	r0, [r7, #-8]
	movs	r0, #0
	str	r0, [r7, #-12]
	movs	r0, #0
	str	r0, [r7, #-16]
	movs	r0, #0
	str	r0, [r7, #-20]
	movs	r4, #1
kL83:
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	bge	kL84
kL195:
	movw	r1, #4520
	ldr	r1, [r9, r1]
	cmp	r4, r1
	bhs	kL85
	movw	r1, #4524
	ldr	r1, [r9, r1]
	lsl	r0, r4, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #1044
	ldr	r3, [r0, #4]
	movs	r0, #0
kL86:
	cmp	r0, r3
	bhs	kL87
kL192:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL88
	add	r0, #1
	cmp	r0, r3
	blo	kL192
kL87:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL88
	add	r0, #1
	mov	r2, r3
	b	kL92
kL88:
	mov	r1, r0
	addw	r3, r9, #1044
	ldr	r3, [r3, #8]
	movs	r0, #0
kL89:
	cmp	r0, r1
	bhs	kL90
kL193:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo	kL193
kL90:
	str	r0, [r9, #1044]
	b	kL91
kL85:
	movw	r0, #65535
	movt	r0, #65535
kL91:
	ldr	r1, [r9, #1044]
	cmp	r1, #2
	blt	kL84
kL93:
	movs	r0, #0
	ldr	r2, [r9, #1044]
	cmp	r0, r2
	bhs	kL96
kL95:
	ldr	r3, [r9, #1052]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
kL94:
	bne	kL84
kL97:
	movs	r6, #1
kL98:
	ldr	r0, [r9, #1044]
	cmp	r6, r0
	bge	kL99
kL194:
	ldr	r2, [r9, #1044]
	cmp	r6, r2
	bhs	kLr3
kL100:
	ldr	r3, [r9, #1052]
	ldrb	r5, [r6, r3]
	cmp	r5, #105
	bne	kL101
	movs	r0, #1
	str	r0, [r7, #-8]
	b	kL102
kL101:
	cmp	r5, #118
	bne	kL103
	movs	r0, #1
	str	r0, [r7, #-12]
	b	kL104
kL103:
	cmp	r5, #110
	bne	kL105
	movs	r0, #1
	str	r0, [r7, #-16]
	b	kL106
kL105:
	cmp	r5, #99
	bne	kL107
	movs	r0, #1
	str	r0, [r7, #-20]
	b	kL108
kL107:
	movs	r0, #1
	push	{r0}
	movw	r1, #4263
	adds	r0, r9, r1
	push	{r0}
	movs	r0, #22
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #22
	bhi	kL110
kL109:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	mov	r0, r5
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
	movs	r0, #2
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL108:
kL106:
kL104:
kL102:
	adds	r6, r6, #1
	ldr	r0, [r9, #1044]
	cmp	r6, r0
	blt	kL194
kL99:
	adds	r4, r4, #1
	ldr	r0, [r7, #-4]
	cmp	r4, r0
	blt	kL195
kL84:
	ldr	r1, [r7, #-4]
	subs	r1, r1, r4
	cmp	r1, #2
	bge	kL111
	movs	r0, #1
	push	{r0}
	movw	r1, #4286
	adds	r0, r9, r1
	push	{r0}
	movs	r0, #48
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #48
	bhi	kL113
kL112:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #2
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL111:
	movw	r1, #4520
	ldr	r1, [r9, r1]
	cmp	r4, r1
	bhs	kL114
	movw	r1, #4524
	ldr	r1, [r9, r1]
	lsl	r0, r4, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #2080
	ldr	r3, [r0, #4]
	movs	r0, #0
kL115:
	cmp	r0, r3
	bhs	kL116
kL196:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL117
	add	r0, #1
	cmp	r0, r3
	blo	kL196
kL116:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL117
	add	r0, #1
	mov	r2, r3
	b	kL92
kL117:
	mov	r1, r0
	addw	r3, r9, #2080
	ldr	r3, [r3, #8]
	movs	r0, #0
kL118:
	cmp	r0, r1
	bhs	kL119
kL197:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo	kL197
kL119:
	str	r0, [r9, #2080]
	b	kL120
kL114:
	movw	r0, #65535
	movt	r0, #65535
kL120:
	adds	r4, r4, #1
	ldr	r1, [r7, #-4]
	subs	r0, r1, r4
	str	r0, [r7, #-36]
	movs	r0, #0
	str	r0, [r7, #-40]
	movs	r0, #0
	str	r0, [r7, #-44]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-48]
	ldr	r0, [r9, #0]
	movw	r1, #2048
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL77
kL121:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL122:
	cmp	r1, r2
	bhs	kL123
kL198:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL198
kL123:
	str	r0, [r7, #-52]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL77
kL124:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL125:
	cmp	r1, r2
	bhs	kL126
kL199:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL199
kL126:
	subw	r1, r7, #56
	str	r0, [r1]
	str	r4, [r7, #-60]
kL127:
	ldr	r1, [r7, #-60]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge	kL128
kL203:
	ldr	r0, [r7, #-60]
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-56]
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #37
	bl	kLsys
	add	sp, #8
	cmp	r0, #0
	beq	kL129
	movw	r1, #4424
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4335
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4436
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4342
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	str	r0, [r7, #-44]
	b	kL130
kL129:
	movs	r0, #1
	cmp	r0, #3
	bhs	kL132
kL131:
	ldr	r1, [r7, #-56]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
	beq	kL133
	movw	r1, #4448
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4355
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4460
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4362
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	str	r0, [r7, #-44]
	b	kL134
kL133:
	addw	r0, r9, #1044
	ldr	r0, [r0, #8]
	push	{r0}
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #32
	bl	kLsys
	add	sp, #8
	str	r0, [r7, #-64]
	ldr	r1, [r7, #-64]
	cmp	r1, #0
	bge	kL135
	movw	r1, #4472
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4380
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4484
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4387
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	str	r0, [r7, #-44]
	b	kL136
kL135:
	addw	r0, r9, #3116
	movs	r1, #0
	str	r1, [r0]
	movw	r11, #0
	movs	r0, #0
	str	r0, [r7, #-72]
	ldr	r0, [r7, #-64]
	push	{r0}
	ldr	r0, [r7, #-52]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi	kL138
kL137:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #34
	bl	kLsys
	add	sp, #12
	mov	r10, r0
	movs	r0, #0
	str	r0, [r7, #-80]
kL139:
	ldr	r1, [r7, #-80]
	cmp	r1, #0
	bne	kL140
kL202:
	cmp	r10, #0
	bge	kL141
	movw	r1, #4496
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4402
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4508
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4409
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movs	r0, #1
	str	r0, [r7, #-44]
	movs	r0, #1
	str	r0, [r7, #-80]
	b	kL142
kL141:
	movs	r0, #0
	str	r0, [r7, #-84]
kL143:
	ldr	r1, [r7, #-84]
	cmp	r1, r10
	bge	kL145
	movs	r0, #1
	b	kL146
kL145:
	cmp	r10, #0
	beq	kL147
	movs	r0, #0
	b	kL148
kL147:
	ldr	r1, [r9, #3116]
	cmp	r1, #0
	ite	gt
	movgt	r0, #1
	movle	r0, #0
kL148:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL146:
	cmp	r0, #0
	beq	kL144
	movs	r0, #10
	str	r0, [r7, #-88]
	cmp	r10, #0
	ble	kL149
	ldr	r0, [r7, #-84]
	movw	r1, #2048
	cmp	r0, r1
	bhs	kL151
kL150:
	ldr	r1, [r7, #-52]
	ldrb	r0, [r0, r1]
	str	r0, [r7, #-88]
kL149:
	ldr	r1, [r7, #-84]
	adds	r0, r1, #1
	str	r0, [r7, #-84]
	ldr	r1, [r7, #-88]
	cmp	r1, #13
	beq	kL143
kL152:
	ldr	r1, [r7, #-88]
	cmp	r1, #10
	beq	kL156
kL154:
	ldr	r1, [r9, #3116]
	movw	r0, #1023
	cmp	r1, r0
kL155:
	bge	kL156
	addw	r1, r9, #3116
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL159
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL77
kL160:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL157:
	cmp	r1, #0
	beq	kL158
kL200:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL200
kL158:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL159:
	ldr	r0, [r7, #-88]
	ldr	r2, [r9, #3116]
	ldr	r3, [r9, #3124]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #3116]
	b	kL143
kL156:
	ldr	r1, [r7, #-88]
	cmp	r1, #10
	bne	kL143
	adds	r11, r11, #1
	movs	r4, #0
kL163:
	ldr	r0, [r9, #3116]
	cmp	r4, r0
	bge	kL164
kL201:
kL165:
	ldr	r2, [r9, #3116]
	cmp	r4, r2
	bhs	kLr4
kL167:
	ldr	r3, [r9, #3124]
	ldrb	r1, [r4, r3]
	cmp	r1, #0
kL166:
	beq	kL164
	adds	r4, r4, #1
	ldr	r0, [r9, #3116]
	cmp	r4, r0
	blt	kL201
kL164:
	addw	r0, r9, #2080
	push	{r0}
	addw	r0, r9, #3116
	push	{r0}
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	mch
	add	sp, #16
	str	r0, [r7, #-96]
	ldr	r1, [r7, #-96]
	ldr	r0, [r7, #-12]
	cmp	r1, r0
	beq	kL168
	ldr	r1, [r7, #-72]
	adds	r0, r1, #1
	str	r0, [r7, #-72]
	ldr	r0, [r7, #-20]
	cmp	r0, #0
	bne	kL169
	ldr	r1, [r7, #-36]
	cmp	r1, #1
	ble	kL170
	addw	r0, r9, #1044
	push	{r0}
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-100]
	ldr	r1, [r7, #-100]
	cmp	r1, #0
	ble	kL171
	movs	r0, #58
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL171:
kL170:
	ldr	r0, [r7, #-16]
	cmp	r0, #0
	beq	kL172
	mov	r0, r11
	push	{r0}
	bl	put_int
	add	sp, #4
	movs	r0, #58
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL172:
	addw	r0, r9, #3116
	push	{r0}
	mov	r0, r4
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-104]
	ldr	r1, [r7, #-104]
	cmp	r1, #0
	ble	kL173
	movs	r0, #10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL173:
kL169:
kL168:
	addw	r0, r9, #3116
	movs	r1, #0
	str	r1, [r0]
	cmp	r10, #0
	beq	kL144
kL174:
kL162:
kL161:
kL153:
	b	kL143
kL144:
	cmp	r10, #0
	bne	kL175
	movs	r0, #1
	str	r0, [r7, #-80]
kL175:
kL142:
	ldr	r1, [r7, #-80]
	cmp	r1, #0
	bne	kL139
	ldr	r0, [r7, #-64]
	push	{r0}
	ldr	r0, [r7, #-52]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi	kL138
kL177:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #34
	bl	kLsys
	add	sp, #12
	mov	r10, r0
kL176:
	ldr	r1, [r7, #-80]
	cmp	r1, #0
	beq	kL202
kL140:
	ldr	r0, [r7, #-64]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	ldr	r0, [r7, #-20]
	cmp	r0, #0
	beq	kL178
	ldr	r1, [r7, #-36]
	cmp	r1, #1
	ble	kL179
	addw	r0, r9, #1044
	push	{r0}
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-108]
	ldr	r1, [r7, #-108]
	cmp	r1, #0
	ble	kL180
	movs	r0, #58
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL180:
kL179:
	ldr	r0, [r7, #-72]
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
kL178:
	ldr	r1, [r7, #-72]
	cmp	r1, #0
	ble	kL181
	movs	r0, #1
	str	r0, [r7, #-40]
kL181:
kL136:
kL134:
kL130:
	ldr	r1, [r7, #-60]
	adds	r0, r1, #1
	str	r0, [r7, #-60]
	ldr	r1, [r7, #-60]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt	kL203
kL128:
	subw	r1, r7, #48
	ldr	r1, [r1]
	str	r1, [r9, #0]
	ldr	r1, [r7, #-44]
	cmp	r1, #0
	beq	kL182
	movs	r0, #2
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL182:
	ldr	r1, [r7, #-40]
	cmp	r1, #0
	beq	kL183
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL183:
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL71:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
kL132:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL151:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL96:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL110:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #22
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
kL113:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #48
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
kL138:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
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
kL92:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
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
kL77:
	movs	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
kLr3:
	mov	r0, r6
	b	kL96
kLr4:
	mov	r0, r4
	b	kL96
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
	.byte	103, 114, 101, 112, 58, 32, 117, 110, 107, 110, 111, 119, 110, 32, 111, 112
	.byte	116, 105, 111, 110, 32, 45, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 103, 114, 101, 112, 32, 91, 45, 105, 93
	.byte	32, 91, 45, 118, 93, 32, 91, 45, 110, 93, 32, 91, 45, 99, 93, 32
	.byte	112, 97, 116, 116, 101, 114, 110, 32, 102, 105, 108, 101, 46, 46, 46, 10
	.byte	0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121
	.byte	10, 0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 99, 97, 110, 110, 111, 116, 32, 111, 112, 101, 110, 10, 0
	.byte	103, 114, 101, 112, 58, 32, 0
	.byte	58, 32, 114, 101, 97, 100, 32, 101, 114, 114, 111, 114, 10, 0
	.byte	0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
