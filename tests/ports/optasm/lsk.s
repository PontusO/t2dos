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
kL130:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL130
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
kL131:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL131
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
kL133:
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
kL132:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL132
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
	blt.w	kL133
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
	.global	put_int
put_int:
	push	{r7, lr}
	mov	r7, sp
	addw	r0, r9, #8
	movw	r1, #0
	str	r1, [r0]
	addw	r0, r9, #8
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	append_int
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #8]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL24
kL23:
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
kL22:
	mov	sp, r7
	pop	{r7, pc}
kL24:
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
	.global	argz
	.global	rec
	.global	msg
	.global	digits
	.global	pad
	.global	zpad
zpad:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #20]
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	digits
	add	sp, #4
	pop	{r1}
	subs	r5, r1, r0
kL26:
	cmp	r5, #0
	ble.w	kL27
kL134:
	movw	r0, #48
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
	subs	r5, r5, #1
	cmp	r5, #0
	bgt.w	kL134
kL27:
	mov	r0, r4
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #0
kL25:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	stamp
stamp:
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	ldr	r1, [r7, #28]
	movw	r0, #42496
	movt	r0, #4814
	cmp	r1, r0
	bgt.w	kL29
	movs	r0, #1
	b.w	kL30
kL29:
	ldr	r1, [r7, #28]
	movw	r0, #65535
	movt	r0, #32767
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
kL30:
	cmp	r0, #0
	beq.w	kL31
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2191
	push	{r0}
	movw	r0, #12
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #12
	bhi.w	kL33
kL32:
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
	movw	r0, #0
	b.w	kL28
kL31:
	ldr	r10, [r7, #28]
	mov	r1, r10
	movw	r0, #20864
	movt	r0, #1
	sdiv	r0, r1, r0
	mov	r4, r0
	movw	r0, #64108
	movt	r0, #10
	adds	r4, r4, r0
	cmp	r4, #0
	blt.w	kL34
	mov	r1, r4
	movw	r0, #15025
	movt	r0, #2
	sdiv	r0, r1, r0
	mov	r6, r0
	b.w	kL35
kL34:
	movw	r0, #15024
	movt	r0, #2
	subs	r1, r4, r0
	movw	r0, #15025
	movt	r0, #2
	sdiv	r0, r1, r0
	mov	r6, r0
kL35:
	mov	r1, r6
	movw	r0, #15025
	movt	r0, #2
	muls	r0, r1
	subs	r4, r4, r0
	mov	r1, r4
	movw	r0, #1460
	sdiv	r0, r1, r0
	subs	r2, r4, r0
	mov	r1, r4
	movw	r0, #36524
	sdiv	r0, r1, r0
	adds	r2, r2, r0
	mov	r1, r4
	movw	r0, #15024
	movt	r0, #2
	sdiv	r0, r1, r0
	subs	r1, r2, r0
	movw	r0, #365
	sdiv	r0, r1, r0
	mov	r5, r0
	mov	r1, r6
	movw	r0, #400
	muls	r0, r1
	adds	r6, r5, r0
	movw	r1, #365
	mov	r0, r5
	muls	r0, r1
	mov	r2, r0
	mov	r1, r5
	movw	r0, #4
	sdiv	r0, r1, r0
	adds	r2, r2, r0
	mov	r1, r5
	movw	r0, #100
	sdiv	r0, r1, r0
	subs	r0, r2, r0
	subs	r5, r4, r0
	movw	r1, #5
	mov	r0, r5
	muls	r0, r1
	adds	r1, r0, #2
	movw	r0, #153
	sdiv	r0, r1, r0
	mov	r4, r0
	movw	r1, #153
	mov	r0, r4
	muls	r0, r1
	adds	r1, r0, #2
	movw	r0, #5
	sdiv	r0, r1, r0
	subs	r1, r5, r0
	adds	r11, r1, #1
	cmp	r4, #10
	bge.w	kL36
	adds	r5, r4, #3
	b.w	kL37
kL36:
	subs	r5, r4, #9
kL37:
	cmp	r5, #2
	bgt.w	kL38
	adds	r6, r6, #1
kL38:
	mov	r0, r6
	push	{r0}
	movw	r0, #4
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2204
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #1
	bhi.w	kL40
kL39:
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
	mov	r0, r5
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2206
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #1
	bhi.w	kL40
kL41:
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
	mov	r0, r11
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2208
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #1
	bhi.w	kL40
kL42:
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
	mov	r1, r10
	movw	r0, #3600
	sdiv	r0, r1, r0
	mov	r1, r0
	movw	r0, #24
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2210
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #1
	bhi.w	kL40
kL43:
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
	mov	r1, r10
	movw	r0, #60
	sdiv	r0, r1, r0
	mov	r1, r0
	movw	r0, #60
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	zpad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2212
	push	{r0}
	movw	r0, #2
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #2
	bhi.w	kL45
kL44:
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
	movw	r0, #0
kL28:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
kL33:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #12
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
kL40:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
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
kL45:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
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
	.global	file_line
file_line:
	push	{r4, r5, r10, r7, lr}
	mov	r7, sp
	ldr	r10, [r7, #24]
	mov	r0, r10
	push	{r0}
	bl	digits
	add	sp, #4
	mov	r4, r0
	cmp	r4, #8
	bge.w	kL47
	movw	r4, #8
kL47:
	mov	r0, r10
	push	{r0}
	movw	r0, #8
	push	{r0}
	bl	pad
	add	sp, #8
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2215
	push	{r0}
	movw	r0, #2
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #2
	bhi.w	kL49
kL48:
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
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r7, #20]
	ldr	r1, [r0]
	subs	r0, r1, #1
	push	{r0}
	movw	r1, #1023
	subs	r1, r1, r4
	subs	r0, r1, #2
	push	{r0}
	bl	rec
	add	sp, #12
	mov	r5, r0
	cmp	r5, #0
	ble.w	kL50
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
kL50:
	movw	r0, #0
kL46:
	mov	sp, r7
	pop	{r4, r5, r10, r7, pc}
kL49:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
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
	.global	dir_line
dir_line:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #8
	addw	r1, r9, #2272
	push	{r1}
	addw	r0, r9, #2218
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #10
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-4]
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r1, [r0]
	subs	r0, r1, #1
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-4]
	addw	r1, r9, #2284
	push	{r1}
	addw	r0, r9, #2229
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-4]
	addw	r1, r9, #2296
	push	{r1}
	addw	r0, r9, #2231
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	bl	rec
	add	sp, #12
	movw	r0, #0
kL51:
	mov	sp, r7
	pop	{r7, pc}
	.global	list
list:
	push	{r4, r10, r11, r7, lr}
	mov	r7, sp
	sub	sp, #56
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL54
kL53:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL55:
	cmp	r1, r2
	bhs.w	kL56
kL135:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL135
kL56:
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #80
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL54
kL57:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL58:
	cmp	r1, r2
	bhs.w	kL59
kL136:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL136
kL59:
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL54
kL60:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL61:
	cmp	r1, r2
	bhs.w	kL62
kL137:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL137
kL62:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-16]
	ldr	r0, [r7, #20]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #-8]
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
	bne.w	kL67
kL63:
	movw	r0, #1
kL65:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
kL64:
	bne.w	kL67
	movw	r0, #2
kL68:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r0, [r0, r1]
	push	{r0}
	bl	stamp
	add	sp, #4
	movw	r0, #0
kL69:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r0, [r0, r1]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	file_line
	add	sp, #8
	movw	r0, #0
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	b.w	kL52
kL67:
	ldr	r0, [r7, #20]
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #42
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	str	r0, [r7, #-20]
	ldr	r1, [r7, #-20]
	cmp	r1, #0
	bge.w	kL70
	addw	r1, r9, #2308
	push	{r1}
	addw	r0, r9, #2233
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	addw	r1, r9, #2320
	push	{r1}
	addw	r0, r9, #2238
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msg
	add	sp, #12
	movw	r0, #1
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	b.w	kL52
kL70:
	movw	r0, #0
	str	r0, [r7, #-24]
	movw	r0, #0
	str	r0, [r7, #-28]
kL71:
	movw	r0, #1
	cmp	r0, #0
	beq.w	kL72
kL142:
	ldr	r0, [r7, #-20]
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
	movs	r0, #43
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #8
	cmp	r0, #0
	beq.w	kL72
kL73:
	movw	r0, #0
	str	r0, [r7, #-32]
	ldr	r1, [r7, #-12]
	adds	r10, r0, r1
kL74:
	ldr	r1, [r7, #-32]
	cmp	r1, #64
	bge.w	kL75
kL138:
kL76:
	ldr	r0, [r7, #-32]
	cmp	r0, #76
	bhs.w	kL79
kL78:
	ldrb	r1, [r10]
	cmp	r1, #0
kL77:
	beq.w	kL75
	ldr	r1, [r7, #-32]
	adds	r0, r1, #1
	str	r0, [r7, #-32]
	adds	r10, r10, #1
	ldr	r1, [r7, #-32]
	cmp	r1, #64
	blt.w	kL138
kL75:
	ldr	r0, [r7, #-16]
	movw	r1, #0
	str	r1, [r0]
	movw	r0, #0
	str	r0, [r7, #-36]
	ldr	r1, [r7, #-12]
	adds	r4, r0, r1
kL80:
	ldr	r1, [r7, #-36]
	ldr	r0, [r7, #-32]
	cmp	r1, r0
	bge.w	kL81
kL140:
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL84
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL54
kL85:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL82:
	cmp	r1, #0
	beq.w	kL83
kL139:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL139
kL83:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL84:
	ldr	r0, [r7, #-36]
	cmp	r0, #76
	bhs.w	kL79
kL86:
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
	blt.w	kL140
kL81:
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL89
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL54
kL90:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL87:
	cmp	r1, #0
	beq.w	kL88
kL141:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL141
kL88:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL89:
	movw	r0, #0
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movw	r0, #68
kL91:
	ldr	r1, [r7, #-12]
	ldrb	r2, [r0, r1]
	movw	r0, #69
kL92:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #256
	muls	r0, r1
	adds	r2, r2, r0
	movw	r0, #70
kL93:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #1
	muls	r0, r1
	adds	r2, r2, r0
	movw	r0, #71
kL94:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #256
	muls	r0, r1
	adds	r0, r2, r0
	str	r0, [r7, #-40]
	ldr	r1, [r7, #-40]
	cmp	r1, #0
	beq.w	kL95
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	dir_line
	add	sp, #4
	b.w	kL71
kL95:
	movw	r0, #64
kL97:
	ldr	r1, [r7, #-12]
	ldrb	r2, [r0, r1]
	movw	r0, #65
kL98:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #256
	muls	r0, r1
	adds	r2, r2, r0
	movw	r0, #66
kL99:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #1
	muls	r0, r1
	adds	r2, r2, r0
	movw	r0, #67
kL100:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #256
	muls	r0, r1
	adds	r11, r2, r0
	movw	r0, #72
kL101:
	ldr	r1, [r7, #-12]
	ldrb	r2, [r0, r1]
	movw	r0, #73
kL102:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #256
	muls	r0, r1
	adds	r2, r2, r0
	movw	r0, #74
kL103:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #1
	muls	r0, r1
	adds	r2, r2, r0
	movw	r0, #75
kL104:
	ldr	r1, [r7, #-12]
	ldrb	r1, [r0, r1]
	movw	r0, #0
	movt	r0, #256
	muls	r0, r1
	adds	r0, r2, r0
	str	r0, [r7, #-48]
	push	{r0}
	bl	stamp
	add	sp, #4
	mov	r0, r11
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	file_line
	add	sp, #8
	ldr	r1, [r7, #-24]
	adds	r0, r1, #1
	str	r0, [r7, #-24]
	ldr	r1, [r7, #-28]
	adds	r0, r1, r11
	str	r0, [r7, #-28]
kL96:
	movw	r0, #1
	cmp	r0, #0
	bne.w	kL142
kL72:
	ldr	r0, [r7, #-20]
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #44
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	ldr	r0, [r7, #-24]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2251
	push	{r0}
	movw	r0, #8
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #8
	bhi.w	kL106
kL105:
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
	ldr	r0, [r7, #-28]
	push	{r0}
	bl	put_int
	add	sp, #4
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #2260
	push	{r0}
	movw	r0, #7
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #7
	bhi.w	kL108
kL107:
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
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	movw	r0, #0
kL52:
	mov	sp, r7
	pop	{r4, r10, r11, r7, pc}
kL66:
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
kL79:
	push	{r0}
	addw	r0, r9, #2100
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #76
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
kL106:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #8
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
kL108:
	push	{r0}
	addw	r0, r9, #2143
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #7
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
kL54:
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
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	addw	r3, r9, #2344
	str	r1, [r3]
	addw	r3, r9, #2348
	str	r2, [r3]
	push	{r4, r10, r7, lr}
	mov	r7, sp
	movw	r1, #16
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
	bne.w	kL109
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
kL109:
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
	addw	r1, r9, #1044
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL114
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL116
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL116
kL113:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL111:
	cmp	r2, #0
	beq.w	kL112
kL143:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL143
kL112:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL114:
kL115:
	ldr	r10, [r9, #2344]
	cmp	r10, #2
	bge.w	kL117
	addw	r0, r9, #1044
	movw	r1, #0
	str	r1, [r0]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL120
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL116
kL121:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL118:
	cmp	r1, #0
	beq.w	kL119
kL144:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL144
kL119:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL120:
	movw	r0, #46
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL124
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL116
kL125:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL122:
	cmp	r1, #0
	beq.w	kL123
kL145:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL145
kL123:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL124:
	movw	r0, #0
	addw	r1, r9, #1044
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	addw	r0, r9, #1044
	push	{r0}
	bl	list
	add	sp, #4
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
kL117:
	movw	r0, #0
	str	r0, [r7, #-8]
	movw	r4, #1
kL126:
	cmp	r4, r10
	bge.w	kL127
kL146:
	mov	r0, r4
	push	{r0}
	addw	r0, r9, #1044
	push	{r0}
	bl	argz
	add	sp, #8
	cmp	r10, #2
	ble.w	kL128
	addw	r0, r9, #1044
	push	{r0}
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	push	{r0}
	movw	r0, #1023
	push	{r0}
	bl	rec
	add	sp, #12
	str	r0, [r7, #-16]
	addw	r1, r9, #2332
	push	{r1}
	addw	r0, r9, #2268
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	movw	r0, #2
	push	{r0}
	ldr	r0, [r7, #-16]
	push	{r0}
	bl	rec
	add	sp, #12
kL128:
	addw	r0, r9, #1044
	push	{r0}
	bl	list
	add	sp, #4
	cmp	r0, #0
	beq.w	kL129
	movw	r0, #1
	str	r0, [r7, #-8]
kL129:
	adds	r4, r4, #1
	cmp	r4, r10
	blt.w	kL146
kL127:
	ldr	r0, [r7, #-8]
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
kL110:
	mov	sp, r7
	pop	{r4, r10, r7, pc}
kL116:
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
	.byte	45, 45, 45, 45, 45, 45, 45, 45, 45, 45, 32, 32, 0
	.byte	45, 0
	.byte	45, 0
	.byte	32, 0
	.byte	58, 0
	.byte	32, 32, 0
	.byte	32, 32, 0
	.byte	32, 32, 32, 60, 100, 105, 114, 62, 32, 32, 0
	.byte	47, 0
	.byte	10, 0
	.byte	108, 115, 58, 32, 0
	.byte	58, 32, 110, 111, 116, 32, 102, 111, 117, 110, 100, 10, 0
	.byte	32, 102, 105, 108, 101, 115, 44, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 10, 0
	.byte	58, 10, 0
	.byte	0
	.byte	10, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
# KOPTFIRE 19 list e stride 1 step 1
# KOPTFIRE 19 list e stride 1 step 1
