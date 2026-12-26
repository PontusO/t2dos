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
	bge.w	kL1
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL4
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL6
kL5:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL2:
	cmp	r1, #0
	beq.w	kL3
kL122:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL122
kL3:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL4:
	movw	r0, #45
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
	ble.w	kL7
	movw	r1, #0
	subs	r5, r1, r5
kL7:
	cmp	r5, #0
	bne.w	kL8
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL11
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL6
kL12:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL9:
	cmp	r1, #0
	beq.w	kL10
kL123:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL123
kL10:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL11:
	movw	r0, #48
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	b.w	kL13
kL8:
	movw	r0, #1
	negs	r0, r0
	mov	r4, r0
kL14:
	mov	r1, r5
	movw	r0, #10
	sdiv	r0, r1, r0
	cmp	r4, r0
	blt.w	kL15
	mov	r1, r4
	movw	r0, #10
	muls	r0, r1
	mov	r4, r0
	b.w	kL14
kL15:
kL16:
	cmp	r4, #0
	bge.w	kL17
kL125:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL20
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL6
kL21:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL18:
	cmp	r1, #0
	beq.w	kL19
kL124:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL124
kL19:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL20:
	movw	r1, #48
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
	movw	r0, #10
	sdiv	r0, r1, r0
	mov	r4, r0
	cmp	r4, #0
	blt.w	kL125
kL17:
kL13:
	ldr	r0, [r7, #28]
	ldr	r1, [r0]
	subs	r0, r1, r6
kL0:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL6:
	movw	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
	.global	argz
	.global	rec
	.global	msg
	.global	open_file
open_file:
	push	{r4, r10, r7, lr}
	mov	r7, sp
	sub	sp, #16
	ldr	r10, [r7, #16]
	movw	r0, #0
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL24
kL23:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL25:
	cmp	r1, r2
	bhs.w	kL26
kL126:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL126
kL26:
	str	r0, [r7, #-12]
	ldr	r0, [r7, #20]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-12]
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
	beq.w	kL27
	cmp	r10, #0
	bne.w	kL28
	movw	r1, #4472
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4263
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #4484
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4269
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
kL28:
	movw	r0, #1
	str	r0, [r7, #-4]
kL27:
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	bne.w	kL33
kL29:
	movw	r0, #1
kL31:
	ldr	r1, [r7, #-12]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
kL30:
	beq.w	kL33
	cmp	r10, #0
	bne.w	kL34
	movw	r1, #4496
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4282
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #4508
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4288
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
kL34:
	movw	r0, #1
	str	r0, [r7, #-4]
kL33:
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	ldr	r0, [r7, #-4]
	cmp	r0, #0
	beq.w	kL35
	movw	r0, #1
	negs	r0, r0
	b.w	kL22
kL35:
	ldr	r0, [r7, #20]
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
	bge.w	kL38
kL36:
	cmp	r10, #0
kL37:
	bne.w	kL38
	movw	r1, #4520
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4306
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #4532
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4312
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
kL38:
	mov	r0, r4
kL22:
	mov	sp, r7
	pop	{r4, r10, r7, pc}
kL32:
	push	{r0}
	movw	r1, #4172
	adds	r0, r9, r1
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
kL24:
	movw	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	movw	r3, #4700
	str	r1, [r9, r3]
	movw	r3, #4704
	str	r2, [r9, r3]
	push	{r4, r5, r10, r7, r11, lr}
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
	bne.w	kL39
	movw	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
kL39:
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
	addw	r1, r9, #2080
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #2092
	str	r0, [r1, #8]
	addw	r1, r9, #3116
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #3128
	str	r0, [r1, #8]
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL44
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL46
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL46
kL43:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL41:
	cmp	r2, #0
	beq.w	kL42
kL127:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL127
kL42:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL44:
kL45:
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL50
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL46
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL46
kL49:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL47:
	cmp	r2, #0
	beq.w	kL48
kL128:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL128
kL48:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL50:
kL51:
	movw	r0, #0
	movt	r0, #2
	addw	r1, r9, #2080
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL55
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL46
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL46
kL54:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL52:
	cmp	r2, #0
	beq.w	kL53
kL129:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL129
kL53:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL55:
kL56:
	movw	r0, #4700
	ldr	r5, [r9, r0]
	movw	r0, #0
	str	r0, [r7, #-8]
	movw	r4, #1
	cmp	r5, #1
	ble.w	kL57
	movw	r0, #1
	movw	r1, #4700
	ldr	r1, [r9, r1]
	cmp	r0, r1
	bhs.w	kL58
	movw	r1, #4704
	ldr	r1, [r9, r1]
	lsl	r0, r0, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #8
	ldr	r3, [r0, #4]
	movw	r0, #0
kL59:
	cmp	r0, r3
	blo.w	kL60
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL61
	add	r0, #1
	mov	r2, r3
	b.w	kL65
kL60:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL61
	add	r0, #1
	b.w	kL59
kL61:
	mov	r1, r0
	addw	r3, r9, #8
	ldr	r3, [r3, #8]
	movw	r0, #0
kL62:
	cmp	r0, r1
	bhs.w	kL63
kL130:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo.w	kL130
kL63:
	addw	r2, r9, #8
	str	r0, [r2]
	b.w	kL64
kL58:
	movw	r0, #65535
	movt	r0, #65535
kL64:
	ldr	r1, [r9, #8]
	cmp	r1, #2
	bne.w	kL73
kL68:
	movw	r0, #0
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL71
kL70:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #45
kL69:
	bne.w	kL73
kL66:
	movw	r0, #1
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL71
kL72:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #115
kL67:
	bne.w	kL73
	movw	r0, #1
	str	r0, [r7, #-8]
	movw	r4, #2
	subs	r5, r5, #1
kL73:
kL57:
	cmp	r5, #3
	beq.w	kL74
	movw	r0, #1
	push	{r0}
	movw	r1, #4327
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #20
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #20
	bhi.w	kL76
kL75:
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
	movw	r0, #2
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
kL74:
	mov	r0, r4
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	adds	r0, r4, #1
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	bl	argz
	add	sp, #8
	addw	r0, r9, #1044
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	open_file
	add	sp, #8
	str	r0, [r7, #-16]
	ldr	r1, [r7, #-16]
	cmp	r1, #0
	bge.w	kL77
	movw	r0, #2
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
kL77:
	addw	r0, r9, #2080
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	open_file
	add	sp, #8
	str	r0, [r7, #-20]
	ldr	r1, [r7, #-20]
	cmp	r1, #0
	bge.w	kL78
	ldr	r0, [r7, #-16]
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
	movw	r0, #2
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
	bhi.w	kL46
kL79:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL80:
	cmp	r1, r2
	bhs.w	kL81
kL131:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL131
kL81:
	str	r0, [r7, #-32]
	ldr	r0, [r9, #0]
	movw	r1, #2048
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL46
kL82:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL83:
	cmp	r1, r2
	bhs.w	kL84
kL132:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL132
kL84:
	subw	r1, r7, #36
	str	r0, [r1]
	movw	r0, #0
	str	r0, [r7, #-40]
	movw	r0, #0
	str	r0, [r7, #-44]
	movw	r10, #0
	movw	r11, #0
	movw	r0, #0
	str	r0, [r7, #-56]
	movw	r0, #1
	str	r0, [r7, #-60]
kL85:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL86
kL134:
	ldr	r0, [r7, #-40]
	cmp	r10, r0
	bne.w	kL87
	ldr	r0, [r7, #-16]
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL89
kL88:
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
	str	r0, [r7, #-40]
	movw	r10, #0
	ldr	r1, [r7, #-40]
	cmp	r1, #0
	bge.w	kL90
	ldr	r0, [r7, #-8]
	cmp	r0, #0
	bne.w	kL91
	movw	r1, #4544
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4348
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	movw	r1, #4556
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4354
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
kL91:
	movw	r0, #2
	str	r0, [r7, #-24]
kL90:
kL87:
	ldr	r1, [r7, #-24]
	cmp	r1, #0
	bne.w	kL94
kL92:
	ldr	r0, [r7, #-44]
	cmp	r11, r0
kL93:
	bne.w	kL94
	ldr	r0, [r7, #-20]
	push	{r0}
	ldr	r0, [r7, #-36]
	push	{r0}
	movw	r0, #2048
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #2048
	cmp	r0, r1
	bhi.w	kL89
kL95:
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
	str	r0, [r7, #-44]
	movw	r11, #0
	ldr	r1, [r7, #-44]
	cmp	r1, #0
	bge.w	kL96
	ldr	r0, [r7, #-8]
	cmp	r0, #0
	bne.w	kL97
	movw	r1, #4568
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4368
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	addw	r0, r9, #2080
	push	{r0}
	movw	r1, #4580
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4374
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
kL97:
	movw	r0, #2
	str	r0, [r7, #-24]
kL96:
kL94:
	ldr	r1, [r7, #-24]
	cmp	r1, #0
	bne.w	kL86
kL98:
	ldr	r1, [r7, #-40]
	cmp	r1, #0
	beq.w	kL99
	movs	r0, #0
	b.w	kL100
kL99:
	ldr	r1, [r7, #-44]
	cmp	r1, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL100:
	cmp	r0, #0
	bne.w	kL86
kL101:
	ldr	r1, [r7, #-40]
	cmp	r1, #0
	bne.w	kL102
	movs	r0, #1
	b.w	kL103
kL102:
	ldr	r1, [r7, #-44]
	cmp	r1, #0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL103:
	cmp	r0, #0
	beq.w	kL104
	ldr	r0, [r7, #-8]
	cmp	r0, #0
	bne.w	kL105
	movw	r1, #4592
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4388
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #12
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
	ldr	r1, [r7, #-40]
	cmp	r1, #0
	bne.w	kL106
	addw	r0, r9, #1044
	push	{r0}
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
	b.w	kL107
kL106:
	addw	r0, r9, #2080
	push	{r0}
	ldr	r1, [r9, #2080]
	subs	r0, r1, #1
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
kL107:
	ldr	r1, [r7, #-56]
	cmp	r1, #0
	bne.w	kL108
	movw	r1, #4604
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4401
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #16
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	b.w	kL109
kL108:
	movw	r1, #4616
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4418
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #12
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
	addw	r0, r9, #3116
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r7, #-56]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r9, #3116]
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
	movw	r1, #4628
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4431
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #10
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
	addw	r0, r9, #3116
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r7, #-60]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r9, #3116]
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-64]
	movw	r1, #4640
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4442
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-64]
	push	{r0}
	bl	rec
	add	sp, #12
kL109:
kL105:
	movw	r0, #1
	str	r0, [r7, #-24]
	b.w	kL86
kL104:
kL110:
	ldr	r0, [r7, #-40]
	cmp	r10, r0
	bge.w	kL111
kL133:
kL112:
	ldr	r0, [r7, #-44]
	cmp	r11, r0
kL113:
	bge.w	kL111
	mov	r0, r10
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL115
kL114:
	ldr	r1, [r7, #-32]
	ldrb	r2, [r0, r1]
	mov	r0, r11
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL115
kL116:
	ldr	r1, [r7, #-36]
	ldrb	r0, [r0, r1]
	cmp	r2, r0
	beq.w	kL117
	ldr	r0, [r7, #-8]
	cmp	r0, #0
	bne.w	kL118
	addw	r0, r9, #1044
	push	{r0}
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	movw	r1, #4652
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4444
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	addw	r0, r9, #2080
	push	{r0}
	ldr	r1, [r9, #2080]
	subs	r0, r1, #1
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	movw	r1, #4664
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4446
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #14
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	addw	r0, r9, #3116
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #3116
	push	{r0}
	ldr	r1, [r7, #-56]
	adds	r0, r1, #1
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r9, #3116]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	movw	r1, #4676
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4461
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #7
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	addw	r0, r9, #3116
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r7, #-60]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3116
	push	{r0}
	ldr	r0, [r9, #3116]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r4, r0
	movw	r1, #4688
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #4469
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	rec
	add	sp, #12
kL118:
	movw	r0, #1
	str	r0, [r7, #-24]
	b.w	kL111
kL117:
	mov	r0, r10
	movw	r1, #2048
	cmp	r0, r1
	bhs.w	kL115
kL119:
	ldr	r1, [r7, #-32]
	ldrb	r1, [r0, r1]
	cmp	r1, #10
	bne.w	kL120
	ldr	r1, [r7, #-60]
	adds	r0, r1, #1
	str	r0, [r7, #-60]
kL120:
	adds	r10, r10, #1
	adds	r11, r11, #1
	ldr	r1, [r7, #-56]
	adds	r0, r1, #1
	str	r0, [r7, #-56]
	ldr	r0, [r7, #-40]
	cmp	r10, r0
	blt.w	kL133
kL111:
	ldr	r1, [r7, #-24]
	cmp	r1, #0
	bne.w	kL86
kL121:
	movw	r0, #1
	cmp	r0, #0
	bne.w	kL134
kL86:
	subw	r1, r7, #28
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	ldr	r0, [r7, #-16]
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
	ldr	r0, [r7, #-20]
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
	ldr	r0, [r7, #-24]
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
	mov	sp, r7
	pop	{r4, r5, r10, r7, r11, pc}
kL115:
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
kL71:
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
kL76:
	push	{r0}
	movw	r1, #4215
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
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
kL89:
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
kL65:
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
	movw	r0, #2
	push	{r0}
	movw	r1, #4152
	adds	r0, r9, r1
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
	.byte	99, 109, 112, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	99, 109, 112, 58, 32, 0
	.byte	58, 32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121
	.byte	10, 0
	.byte	99, 109, 112, 58, 32, 0
	.byte	58, 32, 99, 97, 110, 110, 111, 116, 32, 111, 112, 101, 110, 10, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 99, 109, 112, 32, 91, 45, 115, 93, 32
	.byte	97, 32, 98, 10, 0
	.byte	99, 109, 112, 58, 32, 0
	.byte	58, 32, 114, 101, 97, 100, 32, 101, 114, 114, 111, 114, 10, 0
	.byte	99, 109, 112, 58, 32, 0
	.byte	58, 32, 114, 101, 97, 100, 32, 101, 114, 114, 111, 114, 10, 0
	.byte	99, 109, 112, 58, 32, 69, 79, 70, 32, 111, 110, 32, 0
	.byte	32, 119, 104, 105, 99, 104, 32, 105, 115, 32, 101, 109, 112, 116, 121, 10
	.byte	0
	.byte	32, 97, 102, 116, 101, 114, 32, 98, 121, 116, 101, 32, 0
	.byte	44, 32, 105, 110, 32, 108, 105, 110, 101, 32, 0
	.byte	10, 0
	.byte	32, 0
	.byte	32, 100, 105, 102, 102, 101, 114, 58, 32, 98, 121, 116, 101, 32, 0
	.byte	44, 32, 108, 105, 110, 101, 32, 0
	.byte	10, 0
	.byte	0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	16, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	10, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
