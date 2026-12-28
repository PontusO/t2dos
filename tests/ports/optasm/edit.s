	.syntax unified
	.thumb
	.text
	.global	print
print:
	push	{r7, lr}
	mov	r7, sp
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi	kL2
kL1:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL2:
	push	{r0}
	movw	r1, #8447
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
	.global	append_int
append_int:
	push	{r4, r5, r6, r7, r10, lr}
	mov	r7, sp
	ldr	r10, [r7, #24]
	ldr	r0, [r7, #28]
	ldr	r6, [r0]
	cmp	r10, #0
	bge	kL4
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL7
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL9
kL8:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL5:
	cmp	r1, #0
	beq	kL6
kL554:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL554
kL6:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL7:
	movs	r0, #45
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
kL4:
	mov	r5, r10
	cmp	r5, #0
	ble	kL10
	movs	r1, #0
	subs	r5, r1, r5
kL10:
	cmp	r5, #0
	bne	kL11
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL14
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL9
kL15:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL12:
	cmp	r1, #0
	beq	kL13
kL555:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL555
kL13:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL14:
	movs	r0, #48
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	b	kL16
kL11:
	movs	r0, #1
	negs	r0, r0
	mov	r4, r0
kL17:
	mov	r1, r5
	movs	r0, #10
	sdiv	r0, r1, r0
	cmp	r4, r0
	blt	kL18
	mov	r1, r4
	movs	r0, #10
	muls	r0, r1
	mov	r4, r0
	b	kL17
kL18:
kL19:
	cmp	r4, #0
	bge	kL20
kL557:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL23
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL9
kL24:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL21:
	cmp	r1, #0
	beq	kL22
kL556:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL556
kL22:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL23:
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
	blt	kL557
kL20:
kL16:
	ldr	r0, [r7, #28]
	ldr	r1, [r0]
	subs	r0, r1, r6
kL3:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL9:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	put_chunk
put_chunk:
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	ldr	r10, [r7, #32]
	movw	r11, #0
	movs	r6, #0
kL26:
	ldr	r0, [r7, #28]
	cmp	r6, r0
	bge	kL27
kL560:
	ldr	r1, [r7, #28]
	subs	r5, r1, r6
	movw	r0, #512
	cmp	r5, r0
	ble	kL28
	movw	r5, #512
kL28:
	addw	r0, r9, #8
	movs	r1, #0
	str	r1, [r0]
	movs	r4, #0
kL29:
	cmp	r4, r5
	bge	kL30
kL559:
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL33
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL35
kL34:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL31:
	cmp	r1, #0
	beq	kL32
kL558:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL558
kL32:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL33:
	adds	r1, r10, r6
	adds	r0, r1, r4
	addw	r1, r7, #40
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL37
kL36:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	ldr	r2, [r9, #8]
	ldr	r3, [r9, #16]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #8]
	adds	r4, r4, #1
	cmp	r4, r5
	blt	kL559
kL30:
	mov	r0, r11
	push	{r0}
	ldr	r0, [r7, #36]
	push	{r0}
	addw	r0, r9, #8
	ldr	r0, [r0, #8]
	push	{r0}
	mov	r0, r5
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r2, [r9, #8]
	cmp	r0, r2
	bhi	kL39
kL38:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	pop	{r1}
	adds	r11, r1, r0
	adds	r6, r6, r5
	ldr	r0, [r7, #28]
	cmp	r6, r0
	blt	kL560
kL27:
	mov	r0, r11
kL25:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
kL37:
	push	{r0}
	movw	r1, #8404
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
kL39:
	push	{r0}
	movw	r1, #8447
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
kL35:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	flush
flush:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1120]
	cmp	r1, #0
	beq	kL41
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #8]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1120]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi	kL43
kL42:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
kL41:
	movs	r0, #0
	str	r0, [r9, #1120]
	movs	r0, #0
kL40:
	mov	sp, r7
	pop	{r7, pc}
kL43:
	push	{r0}
	movw	r1, #8447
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
	.global	outc
outc:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1120]
	movw	r0, #4000
	cmp	r1, r0
	blt	kL45
	ldr	r0, [r7, #12]
	push	{r0}
	bl	flush
	add	sp, #4
kL45:
	ldr	r0, [r9, #1120]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL47
kL46:
	mov	r1, r0
	ldr	r0, [r7, #8]
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1120]
	adds	r0, r1, #1
	str	r0, [r9, #1120]
	movs	r0, #0
kL44:
	mov	sp, r7
	pop	{r7, pc}
kL47:
	push	{r0}
	movw	r1, #8404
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
	.global	out
out:
	push	{r4, r7, lr}
	mov	r7, sp
	movs	r4, #0
kL49:
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	bge	kL50
kL561:
	ldr	r0, [r7, #16]
	push	{r0}
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr0
kL51:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	push	{r0}
	bl	outc
	add	sp, #8
	adds	r4, r4, #1
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	blt	kL561
kL50:
	movs	r0, #0
kL48:
	mov	sp, r7
	pop	{r4, r7, pc}
kL52:
	push	{r0}
	movw	r1, #8404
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
	b	kL52
	.global	outn
outn:
	push	{r7, lr}
	mov	r7, sp
	movw	r0, #4240
	adds	r0, r9, r0
	movs	r1, #0
	str	r1, [r0]
	movw	r0, #4240
	adds	r0, r9, r0
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	append_int
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #4240
	adds	r0, r9, r0
	push	{r0}
	bl	out
	add	sp, #8
kL53:
	mov	sp, r7
	pop	{r7, pc}
	.global	csi
csi:
	push	{r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #12]
	push	{r0}
	movs	r0, #27
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movs	r0, #91
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	out
	add	sp, #8
kL54:
	mov	sp, r7
	pop	{r7, pc}
	.global	gotoxy
gotoxy:
	push	{r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #16]
	push	{r0}
	movs	r0, #27
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movs	r0, #91
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r1, [r7, #12]
	adds	r0, r1, #1
	push	{r0}
	bl	outn
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movs	r0, #59
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r1, [r7, #8]
	adds	r0, r1, #1
	push	{r0}
	bl	outn
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movs	r0, #72
	push	{r0}
	bl	outc
	add	sp, #8
	movs	r0, #0
kL55:
	mov	sp, r7
	pop	{r7, pc}
	.global	pushstr
pushstr:
	push	{r4, r7, lr}
	mov	r7, sp
	movs	r4, #0
kL57:
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	bge	kL58
kL563:
	addw	r1, r7, #16
	ldr	r1, [r1]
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
	blo	kL63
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
kL562:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL562
kL60:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL61:
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr1
kL64:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	blt	kL563
kL58:
	movs	r0, #0
kL56:
	mov	sp, r7
	pop	{r4, r7, pc}
kL65:
	push	{r0}
	movw	r1, #8404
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
kL63:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr1:
	mov	r0, r4
	b	kL65
	.global	msgstr
msgstr:
	push	{r7, lr}
	mov	r7, sp
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	pushstr
	add	sp, #8
kL66:
	mov	sp, r7
	pop	{r7, pc}
	.global	fnamestr
fnamestr:
	push	{r4, r7, lr}
	mov	r7, sp
	movs	r4, #0
kL68:
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	bge	kL69
kL565:
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL72
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL74
kL73:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL70:
	cmp	r1, #0
	beq	kL71
kL564:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL564
kL71:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL72:
	ldr	r2, [r9, #1132]
	cmp	r4, r2
	bhs	kLr2
kL75:
	ldr	r3, [r9, #1140]
	ldrb	r0, [r4, r3]
	ldr	r2, [r9, #2168]
	ldr	r3, [r9, #2176]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #2168]
	adds	r4, r4, #1
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	blt	kL565
kL69:
	movs	r0, #0
kL67:
	mov	sp, r7
	pop	{r4, r7, pc}
kL76:
	push	{r0}
	movw	r1, #8404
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
kL74:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr2:
	mov	r0, r4
	b	kL76
	.global	tlen
tlen:
	push	{r7, lr}
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1052]
	adds	r1, r1, r0
	ldr	r0, [r9, #1048]
	subs	r0, r1, r0
kL77:
	pop	{r7, pc}
	.global	at
at:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
	ldr	r0, [r9, #1044]
	cmp	r4, r0
	bge	kL79
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr3
kL80:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	b	kL78
kL79:
	ldr	r0, [r9, #1048]
	adds	r1, r4, r0
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL81
kL82:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
kL78:
	mov	sp, r7
	pop	{r4, r7, pc}
kL81:
	push	{r0}
	movw	r1, #8404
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
kLr3:
	mov	r0, r4
	b	kL81
	.global	gap_to
gap_to:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
kL84:
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	ble	kL85
kL566:
	ldr	r1, [r9, #1048]
	subs	r0, r1, #1
	str	r0, [r9, #1048]
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	str	r0, [r9, #1044]
	ldr	r0, [r9, #1048]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL87
kL86:
	push	{r0}
	ldr	r0, [r9, #1044]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL87
kL88:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	pop	{r1}
	addw	r2, r7, #16
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	bgt	kL566
kL85:
kL89:
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	bge	kL90
kL567:
	ldr	r0, [r9, #1044]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL87
kL91:
	push	{r0}
	ldr	r0, [r9, #1048]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL87
kL92:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	pop	{r1}
	addw	r2, r7, #16
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1044]
	adds	r0, r1, #1
	str	r0, [r9, #1044]
	ldr	r1, [r9, #1048]
	adds	r0, r1, #1
	str	r0, [r9, #1048]
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	blt	kL567
kL90:
	movs	r0, #0
kL83:
	mov	sp, r7
	pop	{r4, r7, pc}
kL87:
	push	{r0}
	movw	r1, #8404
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
	.global	ins
ins:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1048]
	cmp	r1, r0
	bne	kL94
	movw	r1, #9104
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8495
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL93
kL94:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	gap_to
	add	sp, #8
	ldr	r0, [r9, #1044]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL96
kL95:
	mov	r1, r0
	ldr	r0, [r7, #8]
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1044]
	adds	r0, r1, #1
	str	r0, [r9, #1044]
	ldr	r1, [r9, #1056]
	adds	r0, r1, #1
	str	r0, [r9, #1056]
	movs	r0, #1
	str	r0, [r9, #1084]
	movs	r0, #1
	negs	r0, r0
	str	r0, [r9, #1096]
	movs	r0, #1
kL93:
	mov	sp, r7
	pop	{r7, pc}
kL96:
	push	{r0}
	movw	r1, #8404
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
	.global	del
del:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
	cmp	r4, #0
	bge	kL98
	movs	r0, #0
	b	kL97
kL98:
	mov	r0, r4
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	blt	kL99
	movs	r0, #0
	b	kL97
kL99:
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	gap_to
	add	sp, #8
	ldr	r1, [r9, #1048]
	adds	r0, r1, #1
	str	r0, [r9, #1048]
	str	r4, [r9, #1056]
	movs	r0, #1
	str	r0, [r9, #1084]
	movs	r0, #1
	negs	r0, r0
	str	r0, [r9, #1096]
	movs	r0, #1
kL97:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	lstart
lstart:
	push	{r7, lr}
	mov	r7, sp
kL101:
	ldr	r1, [r7, #8]
	cmp	r1, #0
	ble	kL102
kL568:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r1, [r7, #8]
	subs	r0, r1, #1
	push	{r0}
	bl	at
	add	sp, #8
	cmp	r0, #10
	beq	kL102
kL103:
	ldr	r1, [r7, #8]
	subs	r0, r1, #1
	addw	r1, r7, #8
	str	r0, [r1]
	ldr	r1, [r7, #8]
	cmp	r1, #0
	bgt	kL568
kL102:
	ldr	r0, [r7, #8]
kL100:
	mov	sp, r7
	pop	{r7, pc}
	.global	lend
lend:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #8
	bl	tlen
	str	r0, [r7, #-4]
kL105:
	ldr	r1, [r7, #8]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge	kL106
kL569:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	at
	add	sp, #8
	cmp	r0, #10
	beq	kL106
kL107:
	ldr	r1, [r7, #8]
	adds	r0, r1, #1
	addw	r1, r7, #8
	str	r0, [r1]
	ldr	r1, [r7, #8]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt	kL569
kL106:
	ldr	r0, [r7, #8]
kL104:
	mov	sp, r7
	pop	{r7, pc}
	.global	cwidth
cwidth:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r7, #12]
	cmp	r1, #9
	bne	kL109
	movs	r3, #8
	ldr	r1, [r7, #8]
	movs	r0, #8
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	subs	r0, r3, r0
	b	kL108
kL109:
	movs	r0, #1
kL108:
	mov	sp, r7
	pop	{r7, pc}
	.global	col_of
col_of:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	ldr	r6, [r7, #20]
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	lstart
	add	sp, #8
	mov	r4, r0
	movs	r5, #0
kL111:
	cmp	r4, r6
	bge	kL112
kL570:
	mov	r0, r5
	push	{r0}
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	at
	add	sp, #8
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	adds	r5, r1, r0
	adds	r4, r4, #1
	cmp	r4, r6
	blt	kL570
kL112:
	mov	r0, r5
kL110:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	pos_at_col
pos_at_col:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	sub	sp, #16
	ldr	r6, [r7, #20]
	bl	tlen
	str	r0, [r7, #-4]
	movs	r4, #0
kL114:
	ldr	r1, [r7, #24]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge	kL115
kL571:
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #24]
	push	{r0}
	bl	at
	add	sp, #8
	mov	r5, r0
	cmp	r5, #10
	beq	kL115
kL116:
	mov	r0, r4
	push	{r0}
	mov	r0, r5
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	adds	r1, r1, r0
	cmp	r1, r6
	bgt	kL115
kL117:
	mov	r0, r4
	push	{r0}
	mov	r0, r5
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	cwidth
	add	sp, #8
	pop	{r1}
	adds	r4, r1, r0
	ldr	r1, [r7, #24]
	adds	r0, r1, #1
	addw	r1, r7, #24
	str	r0, [r1]
	ldr	r1, [r7, #24]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt	kL571
kL115:
	ldr	r0, [r7, #24]
kL113:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	up
up:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	mov	r4, r0
	cmp	r4, #0
	bne	kL119
	movs	r0, #0
	b	kL118
kL119:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #12]
	push	{r0}
	subs	r0, r4, #1
	push	{r0}
	bl	lstart
	add	sp, #8
	push	{r0}
	ldr	r0, [r9, #1060]
	push	{r0}
	bl	pos_at_col
	add	sp, #12
	str	r0, [r9, #1056]
	movs	r0, #1
kL118:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	down
down:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	mov	r4, r0
	mov	r0, r4
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	blt	kL121
	movs	r0, #0
	b	kL120
kL121:
	ldr	r0, [r7, #12]
	push	{r0}
	adds	r0, r4, #1
	push	{r0}
	ldr	r0, [r9, #1060]
	push	{r0}
	bl	pos_at_col
	add	sp, #12
	str	r0, [r9, #1056]
	movs	r0, #1
kL120:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	more_below
more_below:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	bl	tlen
	mov	r5, r0
	ldr	r0, [r9, #1064]
	str	r0, [r7, #-8]
	movs	r4, #0
kL123:
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	bge	kL124
kL572:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	lend
	add	sp, #8
	str	r0, [r7, #-8]
	ldr	r1, [r7, #-8]
	cmp	r1, r5
	blt	kL125
	movs	r0, #0
	b	kL122
kL125:
	ldr	r1, [r7, #-8]
	adds	r0, r1, #1
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	blt	kL572
kL124:
	movs	r0, #1
kL122:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	sels
sels:
	push	{r7, lr}
	ldr	r1, [r9, #1096]
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge	kL127
	ldr	r0, [r9, #1096]
	b	kL126
kL127:
	ldr	r0, [r9, #1056]
kL126:
	pop	{r7, pc}
	.global	sele
sele:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r9, #1096]
	ldr	r1, [r9, #1096]
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge	kL129
	ldr	r4, [r9, #1056]
kL129:
	mov	r0, r4
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge	kL130
	adds	r4, r4, #1
kL130:
	mov	r0, r4
kL128:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	tlineno
tlineno:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	movs	r5, #1
	movs	r4, #0
kL132:
	ldr	r0, [r9, #1056]
	cmp	r4, r0
	bge	kL133
kL573:
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	at
	add	sp, #8
	cmp	r0, #10
	bne	kL134
	adds	r5, r5, #1
kL134:
	adds	r4, r4, #1
	ldr	r0, [r9, #1056]
	cmp	r4, r0
	blt	kL573
kL133:
	mov	r0, r5
kL131:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	scroll
scroll:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	ldr	r1, [r9, #1056]
	ldr	r0, [r9, #1064]
	cmp	r1, r0
	bge	kL136
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	str	r0, [r9, #1064]
kL136:
	movs	r4, #0
	ldr	r0, [r9, #1064]
	str	r0, [r7, #-8]
kL137:
	movs	r1, #1
	cmp	r1, #0
	ble	kL138
kL574:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	lend
	add	sp, #8
	str	r0, [r7, #-8]
	ldr	r1, [r7, #-8]
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge	kL138
kL139:
	ldr	r1, [r7, #-8]
	adds	r0, r1, #1
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	movs	r1, #1
	cmp	r1, #0
	bgt	kL574
kL138:
kL140:
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	blt	kL141
kL575:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1064]
	push	{r0}
	bl	lend
	add	sp, #8
	adds	r0, r0, #1
	str	r0, [r9, #1064]
	subs	r4, r4, #1
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	bge	kL575
kL141:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	mov	r5, r0
	ldr	r0, [r9, #1068]
	cmp	r5, r0
	bge	kL142
	str	r5, [r9, #1068]
kL142:
	ldr	r1, [r9, #1068]
	ldr	r0, [r9, #1080]
	adds	r0, r1, r0
	cmp	r5, r0
	blt	kL143
	ldr	r0, [r9, #1080]
	subs	r1, r5, r0
	adds	r0, r1, #1
	str	r0, [r9, #1068]
kL143:
	mov	r0, r4
kL135:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	status
status:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1076]
	push	{r0}
	movs	r0, #0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9116
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8507
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	addw	r0, r9, #3204
	movs	r1, #0
	str	r1, [r0]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL147
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL149
kL148:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL145:
	cmp	r1, #0
	beq	kL146
kL576:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL576
kL146:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL147:
	movs	r0, #32
	ldr	r2, [r9, #3204]
	ldr	r3, [r9, #3212]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #3204]
	movs	r4, #0
kL150:
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	bge	kL151
kL578:
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL154
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL149
kL155:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL152:
	cmp	r1, #0
	beq	kL153
kL577:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL577
kL153:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL154:
	ldr	r2, [r9, #1132]
	cmp	r4, r2
	bhs	kLr4
kL156:
	ldr	r3, [r9, #1140]
	ldrb	r0, [r4, r3]
	ldr	r2, [r9, #3204]
	ldr	r3, [r9, #3212]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #3204]
	adds	r4, r4, #1
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	blt	kL578
kL151:
	ldr	r1, [r9, #1084]
	cmp	r1, #0
	beq	kL158
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9128
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8510
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
kL158:
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9140
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8522
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	bl	tlineno
	add	sp, #4
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9152
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8530
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	adds	r0, r0, #1
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9164
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8536
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	ldr	r0, [r9, #3204]
	str	r0, [r7, #-8]
	ldr	r1, [r9, #2168]
	cmp	r1, #0
	ble	kL159
	movs	r4, #0
kL160:
	ldr	r0, [r9, #2168]
	cmp	r4, r0
	bge	kL169
kL580:
kL162:
	ldr	r1, [r7, #-8]
	cmp	r1, #250
kL163:
	bge	kL169
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL166
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL149
kL167:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL164:
	cmp	r1, #0
	beq	kL165
kL579:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL579
kL165:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL166:
	ldr	r2, [r9, #2168]
	cmp	r4, r2
	bhs	kLr4
kL168:
	ldr	r3, [r9, #2176]
	ldrb	r0, [r4, r3]
	ldr	r2, [r9, #3204]
	ldr	r3, [r9, #3212]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #3204]
	ldr	r1, [r7, #-8]
	adds	r0, r1, #1
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	ldr	r0, [r9, #2168]
	cmp	r4, r0
	blt	kL580
kL161:
	b	kL169
kL159:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt	kL170
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9176
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8540
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	b	kL171
kL170:
	addw	r0, r9, #3204
	push	{r0}
	movw	r1, #9188
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8571
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
kL171:
	ldr	r0, [r9, #3204]
	str	r0, [r7, #-8]
kL169:
	movs	r4, #0
kL172:
	ldr	r1, [r9, #1080]
	subs	r0, r1, #1
	cmp	r4, r0
	bge	kL173
	ldr	r0, [r7, #-8]
	cmp	r4, r0
	bge	kL174
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r2, [r9, #3204]
	cmp	r4, r2
	bhs	kLr4
kL175:
	ldr	r3, [r9, #3212]
	ldrb	r0, [r4, r3]
	push	{r0}
	bl	outc
	add	sp, #8
	b	kL176
kL174:
	ldr	r0, [r7, #12]
	push	{r0}
	movs	r0, #32
	push	{r0}
	bl	outc
	add	sp, #8
kL176:
	adds	r4, r4, #1
	b	kL172
kL173:
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9200
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8634
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	movs	r0, #0
kL144:
	mov	sp, r7
	pop	{r4, r7, pc}
kL157:
	push	{r0}
	movw	r1, #8404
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
kL149:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr4:
	mov	r0, r4
	b	kL157
	.global	draw
draw:
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	sub	sp, #56
	ldr	r0, [r7, #32]
	push	{r0}
	bl	scroll
	add	sp, #4
	str	r0, [r7, #-4]
	movs	r0, #1
	negs	r0, r0
	str	r0, [r7, #-8]
	movs	r0, #1
	negs	r0, r0
	str	r0, [r7, #-12]
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt	kL178
	bl	sels
	str	r0, [r7, #-8]
	bl	sele
	str	r0, [r7, #-12]
kL178:
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9212
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8637
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	bl	tlen
	str	r0, [r7, #-16]
	ldr	r11, [r9, #1064]
	movs	r0, #1
	str	r0, [r7, #-24]
	movs	r0, #0
	str	r0, [r7, #-28]
kL179:
	ldr	r1, [r7, #-28]
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	bge	kL180
kL582:
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	movs	r0, #0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9224
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8642
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r1, [r7, #-24]
	cmp	r1, #0
	beq	kL181
	movs	r6, #0
	movs	r0, #0
	str	r0, [r7, #-36]
	movs	r5, #0
kL182:
	ldr	r0, [r7, #-16]
	cmp	r11, r0
	bge	kL183
kL581:
	ldr	r0, [r7, #32]
	push	{r0}
	mov	r0, r11
	push	{r0}
	bl	at
	add	sp, #8
	mov	r5, r0
	cmp	r5, #10
	beq	kL183
kL184:
	mov	r0, r5
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	cwidth
	add	sp, #8
	mov	r10, r0
	mov	r4, r6
	movs	r0, #0
	str	r0, [r7, #-52]
	ldr	r0, [r7, #-8]
	cmp	r11, r0
	blt	kL187
kL185:
	ldr	r0, [r7, #-12]
	cmp	r11, r0
kL186:
	bge	kL187
	movs	r0, #1
	str	r0, [r7, #-52]
kL187:
	ldr	r1, [r7, #-52]
	ldr	r0, [r7, #-36]
	cmp	r1, r0
	beq	kL188
	ldr	r1, [r7, #-52]
	cmp	r1, #0
	beq	kL189
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9236
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8644
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	b	kL190
kL189:
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9248
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8647
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
kL190:
	ldr	r0, [r7, #-52]
	str	r0, [r7, #-36]
kL188:
kL191:
	adds	r0, r6, r10
	cmp	r4, r0
	bge	kL192
	ldr	r0, [r9, #1068]
	cmp	r4, r0
	blt	kL195
kL193:
	ldr	r1, [r9, #1068]
	ldr	r0, [r9, #1080]
	adds	r0, r1, r0
	cmp	r4, r0
kL194:
	bge	kL195
	cmp	r5, #9
	bne	kL196
	ldr	r0, [r7, #28]
	push	{r0}
	movs	r0, #32
	push	{r0}
	bl	outc
	add	sp, #8
	b	kL197
kL196:
	cmp	r5, #32
	bge	kL198
	movs	r0, #1
	b	kL199
kL198:
	cmp	r5, #127
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL199:
	cmp	r0, #0
	beq	kL200
	ldr	r0, [r7, #28]
	push	{r0}
	movs	r0, #63
	push	{r0}
	bl	outc
	add	sp, #8
	b	kL201
kL200:
	ldr	r0, [r7, #28]
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	outc
	add	sp, #8
kL201:
kL197:
kL195:
	adds	r4, r4, #1
	b	kL191
kL192:
	adds	r6, r6, r10
	adds	r11, r11, #1
	ldr	r0, [r7, #-16]
	cmp	r11, r0
	blt	kL581
kL183:
	ldr	r1, [r7, #-36]
	cmp	r1, #0
	beq	kL202
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9260
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8650
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
kL202:
	ldr	r0, [r7, #-16]
	cmp	r11, r0
	blt	kL203
	movs	r0, #0
	str	r0, [r7, #-24]
	b	kL205
kL203:
	adds	r11, r11, #1
kL204:
	b	kL205
kL181:
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9272
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8653
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #28]
	push	{r0}
	movs	r0, #126
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9284
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8656
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
kL205:
	ldr	r1, [r7, #-28]
	adds	r0, r1, #1
	str	r0, [r7, #-28]
	ldr	r1, [r7, #-28]
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	blt	kL582
kL180:
	ldr	r0, [r7, #32]
	push	{r0}
	ldr	r0, [r7, #28]
	push	{r0}
	bl	status
	add	sp, #8
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #-4]
	push	{r0}
	ldr	r0, [r7, #32]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	mov	r1, r0
	ldr	r0, [r9, #1068]
	subs	r0, r1, r0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r1, #9296
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8659
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #28]
	push	{r0}
	bl	flush
	add	sp, #4
	movs	r0, #0
kL177:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
	.global	waitkey
waitkey:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r5, [r7, #16]
	mov	r2, sp
	movs	r1, #0
	movs	r0, #2
	bl	kLsys
	mov	r4, r0
kL207:
	mov	r2, sp
	movs	r1, #0
	movs	r0, #18
	bl	kLsys
	cmp	r0, #0
	bne	kL208
	mov	r2, sp
	movs	r1, #0
	movs	r0, #2
	bl	kLsys
	subs	r1, r0, r4
	cmp	r1, r5
	ble	kL207
	movs	r0, #1
	negs	r0, r0
	b	kL206
kL209:
	b	kL207
kL208:
	mov	r2, sp
	movs	r1, #0
	movs	r0, #17
	bl	kLsys
kL206:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	letterkey
letterkey:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
	cmp	r4, #65
	bne	kL211
	movw	r0, #1000
	b	kL210
kL211:
	cmp	r4, #66
	bne	kL212
	movw	r0, #1001
	b	kL210
kL212:
	cmp	r4, #67
	bne	kL213
	movw	r0, #1002
	b	kL210
kL213:
	cmp	r4, #68
	bne	kL214
	movw	r0, #1003
	b	kL210
kL214:
	cmp	r4, #72
	bne	kL215
	movw	r0, #1004
	b	kL210
kL215:
	cmp	r4, #70
	bne	kL216
	movw	r0, #1005
	b	kL210
kL216:
	movw	r0, #1009
kL210:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	getkey
getkey:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	movs	r4, #0
	movs	r5, #0
kL218:
	mov	r2, sp
	movs	r1, #0
	movs	r0, #18
	bl	kLsys
	cmp	r0, #0
	bne	kL219
	movs	r0, #5
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #4
	bl	kLsys
	add	sp, #4
	mov	r1, r0
	ldr	r0, [r9, #1092]
	cmp	r1, r0
	beq	kL220
	movw	r0, #1010
	b	kL217
kL220:
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #3
	bl	kLsys
	add	sp, #4
	b	kL218
kL219:
	mov	r2, sp
	movs	r1, #0
	movs	r0, #17
	bl	kLsys
	mov	r4, r0
	cmp	r4, #27
	beq	kL221
	mov	r0, r4
	b	kL217
kL221:
	movs	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	cmp	r4, #0
	bge	kL222
	movs	r0, #27
	b	kL217
kL222:
	cmp	r4, #91
	beq	kL225
kL223:
	cmp	r4, #79
kL224:
	beq	kL225
	movw	r0, #1009
	b	kL217
kL225:
	movs	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	cmp	r4, #48
	bge	kL226
	movs	r0, #1
	b	kL227
kL226:
	cmp	r4, #57
	ite	gt
	movgt	r0, #1
	movle	r0, #0
kL227:
	cmp	r0, #0
	beq	kL228
	mov	r0, r4
	push	{r0}
	bl	letterkey
	add	sp, #4
	b	kL217
kL228:
	movs	r5, #0
kL229:
	cmp	r4, #48
	blt	kL230
kL583:
kL231:
	cmp	r4, #57
kL232:
	bgt	kL230
	mov	r1, r5
	movs	r0, #10
	muls	r0, r1
	adds	r1, r0, r4
	subs	r5, r1, #48
	movs	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	cmp	r4, #48
	bge	kL583
kL230:
kL233:
	cmp	r4, #59
	bne	kL235
	movs	r0, #1
	b	kL236
kL235:
	cmp	r4, #48
	bge	kL237
	movs	r0, #0
	b	kL238
kL237:
	cmp	r4, #57
	ite	le
	movle	r0, #1
	movgt	r0, #0
kL238:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL236:
	cmp	r0, #0
	beq	kL234
	movs	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	b	kL233
kL234:
	cmp	r4, #126
	beq	kL239
	mov	r0, r4
	push	{r0}
	bl	letterkey
	add	sp, #4
	b	kL217
kL239:
	cmp	r5, #1
	bne	kL240
	movs	r0, #1
	b	kL241
kL240:
	cmp	r5, #7
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL241:
	cmp	r0, #0
	beq	kL242
	movw	r0, #1004
	b	kL217
kL242:
	cmp	r5, #4
	bne	kL243
	movs	r0, #1
	b	kL244
kL243:
	cmp	r5, #8
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL244:
	cmp	r0, #0
	beq	kL245
	movw	r0, #1005
	b	kL217
kL245:
	cmp	r5, #3
	bne	kL246
	movw	r0, #1008
	b	kL217
kL246:
	cmp	r5, #5
	bne	kL247
	movw	r0, #1006
	b	kL217
kL247:
	cmp	r5, #6
	bne	kL248
	movw	r0, #1007
	b	kL217
kL248:
	movw	r0, #1009
kL217:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	term_size
term_size:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movs	r0, #0
	str	r0, [r7, #-4]
	movs	r5, #0
	movs	r0, #5
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #4
	bl	kLsys
	add	sp, #4
	mov	r4, r0
	str	r4, [r9, #1092]
	mov	r1, r4
	movw	r0, #65535
	ands	r0, r1, r0
	str	r0, [r9, #1080]
	mov	r1, r4
	movs	r0, #16
	asr.w	r0, r1, r0
	str	r0, [r9, #1072]
	ldr	r1, [r9, #1080]
	cmp	r1, #20
	bge	kL250
	movs	r0, #80
	str	r0, [r9, #1080]
kL250:
	ldr	r1, [r9, #1072]
	cmp	r1, #4
	bge	kL251
	movs	r0, #24
	str	r0, [r9, #1072]
kL251:
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r1, #9308
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8664
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r1, #9320
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8673
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	bl	flush
	add	sp, #4
	movw	r0, #500
	push	{r0}
	bl	waitkey
	add	sp, #4
	cmp	r0, #27
	beq	kL252
	movs	r0, #0
	b	kL249
kL252:
	movs	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	cmp	r0, #91
	beq	kL253
	movs	r0, #0
	b	kL249
kL253:
	movs	r5, #0
	movs	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
kL254:
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	blt	kL255
kL584:
kL256:
	ldr	r1, [r7, #-4]
	cmp	r1, #57
kL257:
	bgt	kL255
	mov	r1, r5
	movs	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r1, r1, r0
	subs	r5, r1, #48
	movs	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	bge	kL584
kL255:
	ldr	r1, [r7, #-4]
	cmp	r1, #59
	beq	kL258
	movs	r0, #0
	b	kL249
kL258:
	movs	r4, #0
	movs	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
kL259:
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	blt	kL260
kL585:
kL261:
	ldr	r1, [r7, #-4]
	cmp	r1, #57
kL262:
	bgt	kL260
	mov	r1, r4
	movs	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r1, r1, r0
	subs	r4, r1, #48
	movs	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	bge	kL585
kL260:
	ldr	r1, [r7, #-4]
	cmp	r1, #82
	bne	kL267
kL265:
	cmp	r5, #4
kL266:
	blt	kL267
kL263:
	cmp	r4, #20
kL264:
	blt	kL267
	str	r5, [r9, #1072]
	str	r4, [r9, #1080]
kL267:
	movs	r0, #0
kL249:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	resized
resized:
	push	{r7, lr}
	mov	r7, sp
	movs	r0, #5
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #4
	bl	kLsys
	add	sp, #4
	str	r0, [r9, #1092]
	ldr	r1, [r9, #1092]
	movw	r0, #65535
	ands	r0, r1, r0
	str	r0, [r9, #1080]
	ldr	r1, [r9, #1092]
	movs	r0, #16
	asr.w	r0, r1, r0
	str	r0, [r9, #1072]
	ldr	r1, [r9, #1080]
	cmp	r1, #20
	bge	kL269
	movs	r0, #80
	str	r0, [r9, #1080]
kL269:
	ldr	r1, [r9, #1072]
	cmp	r1, #4
	bge	kL270
	movs	r0, #24
	str	r0, [r9, #1072]
kL270:
	ldr	r1, [r9, #1072]
	subs	r0, r1, #1
	str	r0, [r9, #1076]
	movs	r0, #0
	str	r0, [r9, #1068]
	movs	r0, #0
kL268:
	mov	sp, r7
	pop	{r7, pc}
	.global	save
save:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #32
	bl	kLsys
	add	sp, #8
	mov	r5, r0
	cmp	r5, #0
	bge	kL272
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9332
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8676
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	bl	fnamestr
	movs	r0, #0
	b	kL271
kL272:
	movs	r4, #0
	bl	tlen
	mov	r6, r0
	ldr	r1, [r9, #1044]
	cmp	r1, #0
	ble	kL273
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	mov	r0, r5
	push	{r0}
	movs	r0, #0
	push	{r0}
	ldr	r0, [r9, #1044]
	push	{r0}
	bl	put_chunk
	add	sp, #16
	pop	{r1}
	adds	r4, r1, r0
kL273:
	ldr	r1, [r9, #1052]
	ldr	r0, [r9, #1048]
	cmp	r1, r0
	ble	kL274
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	mov	r0, r5
	push	{r0}
	ldr	r0, [r9, #1048]
	push	{r0}
	ldr	r1, [r9, #1052]
	ldr	r0, [r9, #1048]
	subs	r0, r1, r0
	push	{r0}
	bl	put_chunk
	add	sp, #16
	pop	{r1}
	adds	r4, r1, r0
kL274:
	mov	r0, r5
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	bge	kL275
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9344
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8690
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	bl	fnamestr
	movs	r0, #0
	b	kL271
kL275:
	cmp	r4, r6
	beq	kL276
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9356
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8703
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9368
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8717
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9380
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8722
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movs	r0, #0
	b	kL271
kL276:
	movs	r0, #0
	str	r0, [r9, #1084]
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9392
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8729
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9404
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8736
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movs	r0, #1
kL271:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	isbas
isbas:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1108]
	cmp	r1, #4
	bge	kL278
	movs	r0, #0
	b	kL277
kL278:
	ldr	r1, [r9, #1108]
	subs	r5, r1, #4
	ldr	r2, [r9, #1132]
	cmp	r5, r2
	bhs	kLr5
kL279:
	ldr	r3, [r9, #1140]
	ldrb	r1, [r5, r3]
	cmp	r1, #46
	beq	kL281
	movs	r0, #0
	b	kL277
kL281:
	adds	r0, r5, #1
	ldr	r2, [r9, #1132]
	cmp	r0, r2
	bhs	kL280
kL282:
	ldr	r3, [r9, #1140]
	ldrb	r4, [r0, r3]
	cmp	r4, #98
	beq	kL285
kL283:
	cmp	r4, #66
kL284:
	beq	kL285
	movs	r0, #0
	b	kL277
kL285:
	adds	r0, r5, #2
	ldr	r2, [r9, #1132]
	cmp	r0, r2
	bhs	kL280
kL286:
	ldr	r3, [r9, #1140]
	ldrb	r4, [r0, r3]
	cmp	r4, #97
	beq	kL289
kL287:
	cmp	r4, #65
kL288:
	beq	kL289
	movs	r0, #0
	b	kL277
kL289:
	adds	r0, r5, #3
	ldr	r2, [r9, #1132]
	cmp	r0, r2
	bhs	kL280
kL290:
	ldr	r3, [r9, #1140]
	ldrb	r4, [r0, r3]
	cmp	r4, #115
	beq	kL293
kL291:
	cmp	r4, #83
kL292:
	beq	kL293
	movs	r0, #0
	b	kL277
kL293:
	movs	r0, #1
kL277:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL280:
	push	{r0}
	movw	r1, #8404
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
kLr5:
	mov	r0, r5
	b	kL280
	.global	runbas
runbas:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #16]
	push	{r0}
	bl	save
	add	sp, #4
	cmp	r0, #0
	bne	kL295
	movs	r0, #0
	b	kL294
kL295:
	bl	isbas
	cmp	r0, #0
	bne	kL296
	movw	r1, #9416
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8743
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL294
kL296:
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9428
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8762
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9440
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8765
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9452
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8767
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	bl	flush
	add	sp, #4
	movw	r1, #8787
	adds	r0, r9, r1
	movw	r1, #9848
	str	r0, [r9, r1]
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	movw	r1, #9852
	str	r0, [r9, r1]
	movw	r1, #8772
	adds	r0, r9, r1
	push	{r0}
	movs	r0, #2
	push	{r0}
	movw	r0, #9848
	adds	r0, r9, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #1
	bl	kLsys
	add	sp, #12
	mov	r4, r0
	movs	r0, #2
	push	{r0}
	movs	r0, #7
	push	{r0}
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #19
	bl	kLsys
	add	sp, #12
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9464
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8793
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	out
	add	sp, #8
	cmp	r4, #0
	beq	kL297
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9476
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8809
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	out
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	outn
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #9488
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8817
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	out
	add	sp, #8
kL297:
	ldr	r0, [r7, #12]
	push	{r0}
	bl	flush
	add	sp, #4
kL298:
	bl	getkey
	mov	r1, r0
	movw	r0, #1010
	cmp	r1, r0
	bne	kL299
	bl	resized
	b	kL298
kL299:
	movs	r0, #1
kL294:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	lineend
lineend:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	mov	r4, r0
	mov	r0, r4
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge	kL301
	adds	r4, r4, #1
kL301:
	mov	r0, r4
kL300:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	clipput
clipput:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r1, [r7, #12]
	cmp	r1, #0
	bne	kL303
	movs	r0, #0
	str	r0, [r9, #1124]
kL303:
	ldr	r1, [r9, #1124]
	ldr	r0, [r7, #16]
	adds	r1, r1, r0
	ldr	r0, [r7, #20]
	subs	r4, r1, r0
	movw	r0, #5276
	ldr	r0, [r9, r0]
	cmp	r4, r0
	ble	kL304
	mov	r0, r4
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL308
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL310
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL310
kL307:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL305:
	cmp	r2, #0
	beq	kL306
kL586:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL586
kL306:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL308:
kL309:
kL304:
kL311:
	ldr	r1, [r7, #20]
	ldr	r0, [r7, #16]
	cmp	r1, r0
	bge	kL312
kL588:
	ldr	r2, [r9, #1124]
	movw	r0, #5276
	ldr	r0, [r9, r0]
	cmp	r2, r0
	bne	kL313
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL316
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL310
kL317:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL314:
	cmp	r1, #0
	beq	kL315
kL587:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL587
kL315:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL316:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	at
	add	sp, #8
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	b	kL318
kL313:
	ldr	r0, [r9, #1124]
	movw	r1, #5276
	ldr	r2, [r9, r1]
	cmp	r0, r2
	bhs	kL320
kL319:
	push	{r0}
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	at
	add	sp, #8
	pop	{r1}
	movw	r2, #5276
	adds	r2, r9, r2
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
kL318:
	ldr	r1, [r9, #1124]
	adds	r0, r1, #1
	str	r0, [r9, #1124]
	ldr	r1, [r7, #20]
	adds	r0, r1, #1
	addw	r1, r7, #20
	str	r0, [r1]
	ldr	r1, [r7, #20]
	ldr	r0, [r7, #16]
	cmp	r1, r0
	blt	kL588
kL312:
	movs	r0, #1
kL302:
	mov	sp, r7
	pop	{r4, r7, pc}
kL320:
	push	{r0}
	movw	r1, #8404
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
kL310:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	cutk
cutk:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	movs	r4, #0
	movs	r5, #0
	ldr	r6, [r7, #20]
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	bge	kL322
	movs	r0, #1
	str	r0, [r9, #1100]
	b	kL323
kL322:
	movs	r0, #0
	str	r0, [r9, #1100]
kL323:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt	kL324
	bl	sels
	mov	r4, r0
	bl	sele
	mov	r5, r0
	movs	r6, #0
	b	kL325
kL324:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	mov	r4, r0
	ldr	r0, [r7, #24]
	push	{r0}
	bl	lineend
	add	sp, #4
	mov	r5, r0
kL325:
	cmp	r4, r5
	bne	kL326
	movw	r1, #9500
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8819
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL321
kL326:
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r4
	push	{r0}
	mov	r0, r5
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	clipput
	add	sp, #16
	cmp	r0, #0
	bne	kL327
	movs	r0, #0
	b	kL321
kL327:
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	gap_to
	add	sp, #8
	ldr	r1, [r9, #1048]
	subs	r0, r5, r4
	adds	r0, r1, r0
	str	r0, [r9, #1048]
	str	r4, [r9, #1056]
	movs	r0, #1
	str	r0, [r9, #1084]
	movs	r0, #1
	negs	r0, r0
	str	r0, [r9, #1096]
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9512
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8834
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r9, #1124]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9524
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8839
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movs	r0, #1
kL321:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	copyk
copyk:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	movs	r5, #0
	movs	r4, #0
	ldr	r6, [r7, #20]
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	bge	kL329
	movs	r0, #1
	str	r0, [r9, #1100]
	b	kL330
kL329:
	movs	r0, #0
	str	r0, [r9, #1100]
kL330:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt	kL331
	bl	sels
	mov	r5, r0
	bl	sele
	mov	r4, r0
	movs	r6, #0
	b	kL332
kL331:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	mov	r5, r0
	ldr	r0, [r7, #24]
	push	{r0}
	bl	lineend
	add	sp, #4
	mov	r4, r0
kL332:
	cmp	r5, r4
	bne	kL333
	movw	r1, #9536
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8846
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL328
kL333:
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r5
	push	{r0}
	mov	r0, r4
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	clipput
	add	sp, #16
	cmp	r0, #0
	bne	kL334
	movs	r0, #0
	b	kL328
kL334:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt	kL335
	movs	r0, #1
	negs	r0, r0
	str	r0, [r9, #1096]
	b	kL336
kL335:
	str	r4, [r9, #1056]
kL336:
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9548
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8862
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	ldr	r0, [r9, #1124]
	push	{r0}
	bl	append_int
	add	sp, #8
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9560
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8870
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movs	r0, #1
kL328:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	pastek
pastek:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1124]
	cmp	r1, #0
	bne	kL338
	movw	r1, #9572
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8877
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL337
kL338:
	ldr	r2, [r9, #1124]
	ldr	r1, [r9, #1048]
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	cmp	r2, r0
	ble	kL339
	movw	r1, #9584
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8894
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL337
kL339:
	movs	r4, #0
kL340:
	ldr	r0, [r9, #1124]
	cmp	r4, r0
	bge	kL341
kL589:
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr6
kL342:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	push	{r0}
	bl	ins
	add	sp, #8
	adds	r4, r4, #1
	ldr	r0, [r9, #1124]
	cmp	r4, r0
	blt	kL589
kL341:
	movs	r0, #1
kL337:
	mov	sp, r7
	pop	{r4, r7, pc}
kL343:
	push	{r0}
	movw	r1, #8404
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
kLr6:
	mov	r0, r4
	b	kL343
	.global	promptk
promptk:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	movs	r5, #0
	movs	r4, #0
kL345:
	movs	r1, #1
	cmp	r1, #0
	ble	kL346
kL592:
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r9, #1076]
	push	{r0}
	movs	r0, #0
	push	{r0}
	bl	gotoxy
	add	sp, #12
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #9596
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8906
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #9608
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8909
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	bl	out
	add	sp, #8
	movs	r4, #0
kL347:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bge	kL348
kL590:
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr7
kL349:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	push	{r0}
	bl	outc
	add	sp, #8
	adds	r4, r4, #1
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	blt	kL590
kL348:
	ldr	r0, [r7, #20]
	push	{r0}
	bl	flush
	add	sp, #4
	bl	getkey
	mov	r5, r0
	movw	r0, #1010
	cmp	r5, r0
	bne	kL351
	bl	resized
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #9620
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8911
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	draw
	add	sp, #8
	b	kL345
kL351:
	cmp	r5, #13
	bne	kL352
	movs	r0, #1
	b	kL353
kL352:
	cmp	r5, #10
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL353:
	cmp	r0, #0
	beq	kL354
	movs	r0, #1
	b	kL344
kL354:
	cmp	r5, #27
	bne	kL359
	movs	r0, #1
	b	kL360
kL359:
	cmp	r5, #3
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL360:
	cmp	r0, #0
	beq	kL357
	movs	r0, #1
	b	kL358
kL357:
	cmp	r5, #24
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL358:
	cmp	r0, #0
	beq	kL355
	movs	r0, #1
	b	kL356
kL355:
	cmp	r5, #7
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL356:
	cmp	r0, #0
	beq	kL361
	movs	r0, #0
	b	kL344
kL361:
	cmp	r5, #127
	bne	kL362
	movs	r0, #1
	b	kL363
kL362:
	cmp	r5, #8
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL363:
	cmp	r0, #0
	beq	kL364
	ldr	r1, [r9, #1128]
	cmp	r1, #0
	ble	kL345
	ldr	r1, [r9, #1128]
	subs	r0, r1, #1
	str	r0, [r9, #1128]
kL365:
	b	kL345
kL364:
	cmp	r5, #32
	blt	kL345
kL369:
	cmp	r5, #127
kL370:
	bge	kL345
kL367:
	ldr	r1, [r9, #1128]
	cmp	r1, #62
kL368:
	bge	kL345
	ldr	r2, [r9, #1128]
	movw	r0, #6312
	ldr	r0, [r9, r0]
	cmp	r2, r0
	bne	kL372
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL375
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL377
kL376:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL373:
	cmp	r1, #0
	beq	kL374
kL591:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL591
kL374:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL375:
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r5, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	b	kL378
kL372:
	ldr	r0, [r9, #1128]
	movw	r1, #6312
	ldr	r2, [r9, r1]
	cmp	r0, r2
	bhs	kL350
kL379:
	movw	r2, #6312
	adds	r2, r9, r2
	ldr	r3, [r2, #8]
	strb	r5, [r3, r0]
kL378:
	ldr	r1, [r9, #1128]
	adds	r0, r1, #1
	str	r0, [r9, #1128]
kL371:
kL366:
	movs	r1, #1
	cmp	r1, #0
	bgt	kL592
kL346:
	movs	r0, #0
kL344:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL350:
	push	{r0}
	movw	r1, #8404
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
kL377:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr7:
	mov	r0, r4
	b	kL350
	.global	findfrom
findfrom:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	bl	tlen
	str	r0, [r7, #-4]
	ldr	r1, [r9, #1128]
	cmp	r1, #0
	bne	kL381
	movs	r0, #1
	negs	r0, r0
	b	kL380
kL381:
	ldr	r5, [r7, #16]
kL382:
	ldr	r0, [r9, #1128]
	adds	r1, r5, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bgt	kL383
	movs	r4, #0
kL384:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bge	kL385
kL593:
	ldr	r0, [r7, #20]
	push	{r0}
	adds	r0, r5, r4
	push	{r0}
	bl	at
	add	sp, #8
	push	{r0}
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr8
kL386:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	pop	{r1}
	cmp	r1, r0
	bne	kL385
kL388:
	adds	r4, r4, #1
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	blt	kL593
kL385:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bne	kL389
	mov	r0, r5
	b	kL380
kL389:
	adds	r5, r5, #1
	b	kL382
kL383:
	movs	r0, #1
	negs	r0, r0
kL380:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL387:
	push	{r0}
	movw	r1, #8404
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
kLr8:
	mov	r0, r4
	b	kL387
	.global	findk
findk:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r1, #9632
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8914
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	promptk
	add	sp, #12
	cmp	r0, #0
	bne	kL391
	movw	r1, #9644
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8921
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #0
	b	kL390
kL391:
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r1, [r9, #1056]
	adds	r0, r1, #1
	push	{r0}
	bl	findfrom
	add	sp, #8
	mov	r5, r0
	cmp	r5, #0
	bge	kL392
	ldr	r0, [r7, #20]
	push	{r0}
	movs	r0, #0
	push	{r0}
	bl	findfrom
	add	sp, #8
	mov	r5, r0
kL392:
	cmp	r5, #0
	bge	kL393
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	addw	r0, r9, #2168
	push	{r0}
	movw	r1, #9656
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8931
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	pushstr
	add	sp, #8
	movs	r4, #0
kL394:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bge	kL395
kL595:
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL398
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL400
kL399:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL396:
	cmp	r1, #0
	beq	kL397
kL594:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL594
kL397:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL398:
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr9
kL401:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	ldr	r2, [r9, #2168]
	ldr	r3, [r9, #2176]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #2168]
	adds	r4, r4, #1
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	blt	kL595
kL395:
	movs	r0, #0
	b	kL390
kL393:
	str	r5, [r9, #1056]
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
	movs	r0, #1
kL390:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL402:
	push	{r0}
	movw	r1, #8404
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
kL400:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr9:
	mov	r0, r4
	b	kL402
	.global	newline
newline:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	str	r0, [r7, #-4]
	movs	r4, #0
	movw	r0, #7348
	adds	r0, r9, r0
	movs	r1, #0
	str	r1, [r0]
	mov	r2, sp
	movs	r1, #0
	movs	r0, #18
	bl	kLsys
	cmp	r0, #0
	bne	kL404
kL405:
	ldr	r1, [r7, #-4]
	adds	r1, r1, r4
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge	kL406
	cmp	r4, #63
	bge	kL406
kL407:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r1, [r7, #-4]
	adds	r0, r1, r4
	push	{r0}
	bl	at
	add	sp, #8
	str	r0, [r7, #-12]
	ldr	r1, [r7, #-12]
	cmp	r1, #32
	bne	kL408
	movs	r0, #1
	b	kL409
kL408:
	ldr	r1, [r7, #-12]
	cmp	r1, #9
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL409:
	cmp	r0, #0
	beq	kL406
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL413
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL415
kL414:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL411:
	cmp	r1, #0
	beq	kL412
kL596:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL596
kL412:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL413:
	ldr	r0, [r7, #-12]
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	b	kL405
kL410:
	b	kL406
kL416:
	b	kL405
kL406:
kL404:
	ldr	r0, [r7, #16]
	push	{r0}
	movs	r0, #10
	push	{r0}
	bl	ins
	add	sp, #8
	cmp	r0, #0
	bne	kL417
	movs	r0, #0
	b	kL403
kL417:
	movs	r5, #0
kL418:
	cmp	r5, r4
	bge	kL419
kL597:
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r5, r2
	bhs	kLr10
kL420:
	ldr	r3, [r1, #8]
	ldrb	r0, [r5, r3]
	push	{r0}
	bl	ins
	add	sp, #8
	adds	r5, r5, #1
	cmp	r5, r4
	blt	kL597
kL419:
	movs	r0, #1
kL403:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL421:
	push	{r0}
	movw	r1, #8404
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
kL415:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr10:
	mov	r0, r5
	b	kL421
	.global	dispatch
dispatch:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #16]
	movw	r0, #1010
	cmp	r4, r0
	bne	kL423
	bl	resized
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r1, #9668
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8943
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	movs	r0, #0
	b	kL422
kL423:
	cmp	r4, #24
	beq	kL426
kL424:
	cmp	r4, #17
kL425:
	beq	kL426
	movs	r0, #0
	str	r0, [r9, #1088]
kL426:
	movw	r0, #1009
	cmp	r4, r0
	beq	kL427
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
kL427:
	cmp	r4, #24
	bne	kL428
	movs	r0, #1
	b	kL429
kL428:
	cmp	r4, #17
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL429:
	cmp	r0, #0
	beq	kL430
	ldr	r1, [r9, #1084]
	cmp	r1, #0
	beq	kL433
kL431:
	ldr	r1, [r9, #1088]
	cmp	r1, #0
kL432:
	bne	kL433
	movw	r1, #9680
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8946
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	movs	r0, #1
	str	r0, [r9, #1088]
	b	kL434
kL433:
	movs	r0, #1
	b	kL422
kL434:
kL430:
	cmp	r4, #15
	bne	kL435
	movs	r0, #1
	b	kL436
kL435:
	cmp	r4, #19
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL436:
	cmp	r0, #0
	beq	kL437
	ldr	r0, [r7, #24]
	push	{r0}
	bl	save
	add	sp, #4
kL437:
	cmp	r4, #18
	bne	kL438
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	runbas
	add	sp, #8
kL438:
	cmp	r4, #6
	bne	kL439
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	findk
	add	sp, #8
kL439:
	cmp	r4, #2
	bne	kL440
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt	kL441
	movs	r0, #1
	negs	r0, r0
	str	r0, [r9, #1096]
	movw	r1, #9692
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8983
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
	b	kL442
kL441:
	ldr	r0, [r9, #1056]
	str	r0, [r9, #1096]
	movw	r1, #9704
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #8996
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
kL442:
kL440:
	cmp	r4, #11
	bne	kL443
	movs	r5, #0
	ldr	r1, [r9, #1116]
	cmp	r1, #11
	bne	kL444
	ldr	r1, [r9, #1100]
	cmp	r1, #0
	beq	kL445
	movs	r5, #1
kL445:
kL444:
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	cutk
	add	sp, #8
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL443:
	cmp	r4, #3
	bne	kL446
	movs	r5, #0
	ldr	r1, [r9, #1116]
	cmp	r1, #3
	bne	kL447
	ldr	r1, [r9, #1100]
	cmp	r1, #0
	beq	kL448
	movs	r5, #1
kL448:
kL447:
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r5
	push	{r0}
	bl	copyk
	add	sp, #8
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL446:
	cmp	r4, #21
	bne	kL449
	ldr	r0, [r7, #24]
	push	{r0}
	bl	pastek
	add	sp, #4
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL449:
	cmp	r4, #13
	bne	kL450
	ldr	r0, [r7, #24]
	push	{r0}
	bl	newline
	add	sp, #4
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL450:
	cmp	r4, #10
	bne	kL451
	ldr	r1, [r9, #1112]
	cmp	r1, #0
	bne	kL452
	ldr	r0, [r7, #24]
	push	{r0}
	bl	newline
	add	sp, #4
kL452:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL451:
	cmp	r4, #127
	bne	kL453
	movs	r0, #1
	b	kL454
kL453:
	cmp	r4, #8
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL454:
	cmp	r0, #0
	beq	kL455
	ldr	r1, [r9, #1056]
	cmp	r1, #0
	ble	kL456
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r1, [r9, #1056]
	subs	r0, r1, #1
	push	{r0}
	bl	del
	add	sp, #8
kL456:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL455:
	movw	r0, #1008
	cmp	r4, r0
	bne	kL457
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	del
	add	sp, #8
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL457:
	cmp	r4, #9
	bne	kL460
	movs	r0, #1
	b	kL461
kL460:
	cmp	r4, #32
	bge	kL462
	movs	r0, #0
	b	kL463
kL462:
	cmp	r4, #127
	ite	lt
	movlt	r0, #1
	movge	r0, #0
kL463:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL461:
	cmp	r0, #0
	beq	kL458
	movs	r0, #1
	b	kL459
kL458:
	cmp	r4, #128
	bge	kL464
	movs	r0, #0
	b	kL465
kL464:
	movw	r0, #256
	cmp	r4, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
kL465:
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL459:
	cmp	r0, #0
	beq	kL466
	ldr	r0, [r7, #24]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	ins
	add	sp, #8
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL466:
	movw	r0, #1003
	cmp	r4, r0
	bne	kL467
	ldr	r1, [r9, #1056]
	cmp	r1, #0
	ble	kL468
	ldr	r1, [r9, #1056]
	subs	r0, r1, #1
	str	r0, [r9, #1056]
kL468:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL467:
	movw	r0, #1002
	cmp	r4, r0
	bne	kL469
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge	kL470
	ldr	r1, [r9, #1056]
	adds	r0, r1, #1
	str	r0, [r9, #1056]
kL470:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL469:
	movw	r0, #1000
	cmp	r4, r0
	bne	kL471
	ldr	r0, [r7, #24]
	push	{r0}
	bl	up
	add	sp, #4
kL471:
	movw	r0, #1001
	cmp	r4, r0
	bne	kL472
	ldr	r0, [r7, #24]
	push	{r0}
	bl	down
	add	sp, #4
kL472:
	movw	r0, #1004
	cmp	r4, r0
	bne	kL473
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	str	r0, [r9, #1056]
	movs	r0, #0
	str	r0, [r9, #1060]
kL473:
	movw	r0, #1005
	cmp	r4, r0
	bne	kL474
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	str	r0, [r9, #1056]
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	str	r0, [r9, #1060]
kL474:
	movw	r0, #1006
	cmp	r4, r0
	bne	kL475
	movs	r5, #1
kL476:
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	bge	kL477
kL598:
	ldr	r0, [r7, #24]
	push	{r0}
	bl	up
	add	sp, #4
	cmp	r0, #0
	beq	kL477
kL478:
	ldr	r1, [r9, #1064]
	cmp	r1, #0
	ble	kL479
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r1, [r9, #1064]
	subs	r0, r1, #1
	push	{r0}
	bl	lstart
	add	sp, #8
	str	r0, [r9, #1064]
kL479:
	adds	r5, r5, #1
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	blt	kL598
kL477:
kL475:
	movw	r0, #1007
	cmp	r4, r0
	bne	kL480
	movs	r5, #1
kL481:
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	bge	kL482
kL599:
	ldr	r0, [r7, #24]
	push	{r0}
	bl	down
	add	sp, #4
	cmp	r0, #0
	beq	kL482
kL483:
	ldr	r0, [r7, #24]
	push	{r0}
	bl	more_below
	add	sp, #4
	cmp	r0, #0
	beq	kL484
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1064]
	push	{r0}
	bl	lend
	add	sp, #8
	adds	r0, r0, #1
	str	r0, [r9, #1064]
kL484:
	adds	r5, r5, #1
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	blt	kL599
kL482:
kL480:
	cmp	r4, #13
	bne	kL485
	movs	r0, #1
	str	r0, [r9, #1112]
	b	kL486
kL485:
	movs	r0, #0
	str	r0, [r9, #1112]
kL486:
	movw	r0, #1009
	cmp	r4, r0
	beq	kL487
	str	r4, [r9, #1116]
kL487:
	movs	r0, #0
kL422:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	movw	r3, #9856
	str	r1, [r9, r3]
	movw	r3, #9860
	str	r2, [r9, r3]
	push	{r4, r5, r6, r7, r10, lr}
	mov	r7, sp
	movw	r1, #48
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
	bne	kL488
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kL488:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	movw	r2, #9864
	str	r0, [r9, r2]
	movw	r1, #0
	movt	r1, #16
	movw	r2, #9868
	str	r1, [r9, r2]
	movw	r0, #1024
	str	r0, [r9, #12]
	addw	r0, r9, #20
	str	r0, [r9, #16]
	movw	r0, #1024
	str	r0, [r9, #1136]
	addw	r0, r9, #1144
	str	r0, [r9, #1140]
	movw	r0, #1024
	str	r0, [r9, #2172]
	addw	r0, r9, #2180
	str	r0, [r9, #2176]
	movw	r0, #1024
	str	r0, [r9, #3208]
	addw	r0, r9, #3216
	str	r0, [r9, #3212]
	movw	r1, #4240
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #4252
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r1, #5276
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #5288
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r1, #6312
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #6324
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movw	r1, #7348
	adds	r1, r9, r1
	movw	r0, #1024
	str	r0, [r1, #4]
	movw	r0, #7360
	adds	r0, r9, r0
	str	r0, [r1, #8]
	movs	r0, #4
	push	{r0}
	movs	r0, #0
	push	{r0}
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #19
	bl	kLsys
	add	sp, #12
	movw	r0, #9856
	ldr	r1, [r9, r0]
	cmp	r1, #2
	bge	kL490
	movw	r1, #9716
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9005
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL490:
	movs	r0, #1
	movw	r1, #9856
	ldr	r1, [r9, r1]
	cmp	r0, r1
	bhs	kL491
	movw	r1, #9860
	ldr	r1, [r9, r1]
	lsl	r0, r0, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #1132
	ldr	r3, [r0, #4]
	movs	r0, #0
kL492:
	cmp	r0, r3
	bhs	kL493
kL600:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL494
	add	r0, #1
	cmp	r0, r3
	blo	kL600
kL493:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq	kL494
	add	r0, #1
	mov	r2, r3
	b	kL498
kL494:
	mov	r1, r0
	addw	r3, r9, #1132
	ldr	r3, [r3, #8]
	movs	r0, #0
kL495:
	cmp	r0, r1
	bhs	kL496
kL601:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo	kL601
kL496:
	str	r0, [r9, #1132]
	b	kL497
kL491:
	movw	r0, #65535
	movt	r0, #65535
kL497:
	str	r0, [r9, #1108]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL501
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL503
kL502:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL499:
	cmp	r1, #0
	beq	kL500
kL602:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL602
kL500:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL501:
	movs	r0, #0
	ldr	r2, [r9, #1132]
	ldr	r3, [r9, #1140]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r9, #1132]
	movs	r0, #0
	str	r0, [r9, #1104]
	addw	r0, r9, #2168
	movs	r1, #0
	str	r1, [r0]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL503
kL504:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL505:
	cmp	r1, r2
	bhs	kL506
kL603:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL603
kL506:
	str	r0, [r7, #-8]
	addw	r0, r9, #1132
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
	bne	kL507
	movs	r0, #1
	cmp	r0, #3
	bhs	kL509
kL508:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
	beq	kL510
	movw	r1, #9728
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9023
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1108]
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r2, [r9, #1132]
	cmp	r0, r2
	bhi	kL498
kL511:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movw	r1, #9740
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9030
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL510:
	movs	r0, #0
	cmp	r0, #3
	bhs	kL509
kL512:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r0, [r0, r1]
	str	r0, [r9, #1104]
	b	kL513
kL507:
	movw	r1, #9752
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9047
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	msgstr
	add	sp, #4
kL513:
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	ldr	r1, [r9, #1104]
	movw	r0, #0
	movt	r0, #4
	adds	r1, r1, r0
	movw	r0, #0
	movt	r0, #1
	adds	r0, r1, r0
	ldr	r1, [r9, #0]
	movw	r2, #9864
	ldr	r2, [r9, r2]
	cmp	r1, r2
	bne	kL514
	ldr	r1, [r9, #4]
	movw	r2, #9864
	ldr	r2, [r9, r2]
	movw	r3, #9868
	ldr	r3, [r9, r3]
	adds	r2, r2, r3
	cmp	r1, r2
	bne	kL514
	push	{r0}
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #64
	bl	kLsys
	add	sp, #4
	cmp	r0, #0
	beq	kL515
	pop	{r1}
	adds	r0, r0, #7
	bic.w	r0, r0, #7
	adds	r2, r0, r1
	str	r0, [r9, #0]
	movw	r3, #9864
	str	r0, [r9, r3]
	movw	r3, #9868
	str	r1, [r9, r3]
	str	r2, [r9, #4]
	b	kL516
kL514:
	movs	r0, #2
	push	{r0}
	movw	r1, #9872
	adds	r0, r9, r1
	push	{r0}
	movs	r0, #44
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
kL515:
	movs	r0, #2
	push	{r0}
	movw	r1, #9916
	adds	r0, r9, r1
	push	{r0}
	movs	r0, #43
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
kL516:
	ldr	r0, [r9, #0]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL503
kL517:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL518:
	cmp	r1, r2
	bhs	kL519
kL604:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL604
kL519:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-16]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL503
kL520:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL521:
	cmp	r1, r2
	bhs	kL522
kL605:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL605
kL522:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-20]
	ldr	r1, [r9, #1104]
	movw	r0, #0
	movt	r0, #4
	adds	r0, r1, r0
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL526
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL503
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL503
kL525:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL523:
	cmp	r2, #0
	beq	kL524
kL606:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL606
kL524:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b	kL527
kL526:
	mov	r0, r2
kL527:
	str	r0, [r9, #1052]
	movw	r0, #4096
	ldr	r1, [r7, #-20]
	ldr	r2, [r1]
	cmp	r0, r2
	ble	kL531
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	blo	kL503
	ldr	r3, [r9, #0]
	cmp	r1, r3
	blo	kL503
kL530:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL528:
	cmp	r2, #0
	beq	kL529
kL607:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne	kL607
kL529:
	ldr	r2, [r9, #4]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL531:
kL532:
	movs	r0, #0
	str	r0, [r9, #1044]
	ldr	r1, [r9, #1104]
	cmp	r1, #0
	ble	kL533
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #2
	movs	r0, #32
	bl	kLsys
	add	sp, #8
	mov	r10, r0
	cmp	r10, #0
	bge	kL534
	movw	r1, #9764
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9056
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1108]
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r2, [r9, #1132]
	cmp	r0, r2
	bhi	kL498
kL535:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movw	r1, #9776
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9075
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	print
	add	sp, #4
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL534:
	ldr	r0, [r9, #0]
	str	r0, [r7, #-28]
	ldr	r0, [r9, #0]
	movw	r1, #512
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL503
kL536:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL537:
	cmp	r1, r2
	bhs	kL538
kL608:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL608
kL538:
	subw	r1, r7, #32
	str	r0, [r1]
kL539:
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1104]
	cmp	r1, r0
	bge	kL540
kL610:
	ldr	r1, [r9, #1104]
	ldr	r0, [r9, #1044]
	subs	r6, r1, r0
	movw	r0, #512
	cmp	r6, r0
	ble	kL541
	movw	r6, #512
kL541:
	mov	r0, r10
	push	{r0}
	ldr	r0, [r7, #-32]
	push	{r0}
	mov	r0, r6
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #512
	cmp	r0, r1
	bhi	kL543
kL542:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #34
	bl	kLsys
	add	sp, #12
	mov	r5, r0
	cmp	r5, #1
	blt	kL540
kL544:
	movs	r4, #0
kL545:
	cmp	r4, r5
	bge	kL539
kL609:
	ldr	r0, [r9, #1044]
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL548
kL547:
	mov	r2, r0
	movw	r1, #512
	cmp	r4, r1
	bhs	kLr11
kL549:
	ldr	r1, [r7, #-32]
	ldrb	r0, [r4, r1]
	mov	r1, r2
	ldr	r2, [r7, #-16]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1044]
	adds	r0, r1, #1
	str	r0, [r9, #1044]
	adds	r4, r4, #1
	cmp	r4, r5
	blt	kL609
kL546:
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1104]
	cmp	r1, r0
	blt	kL610
kL540:
	subw	r1, r7, #28
	ldr	r1, [r1]
	str	r1, [r9, #0]
	mov	r0, r10
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #33
	bl	kLsys
	add	sp, #4
kL533:
	ldr	r0, [r9, #1052]
	str	r0, [r9, #1048]
	movs	r0, #0
	str	r0, [r9, #1056]
	movs	r0, #0
	str	r0, [r9, #1060]
	movs	r0, #0
	str	r0, [r9, #1064]
	movs	r0, #0
	str	r0, [r9, #1068]
	movs	r0, #0
	str	r0, [r9, #1084]
	movs	r0, #0
	str	r0, [r9, #1088]
	movs	r0, #0
	str	r0, [r9, #1112]
	movs	r0, #0
	str	r0, [r9, #1116]
	movs	r0, #1
	negs	r0, r0
	str	r0, [r9, #1096]
	movs	r0, #0
	str	r0, [r9, #1124]
	movs	r0, #0
	str	r0, [r9, #1100]
	movs	r0, #0
	str	r0, [r9, #1128]
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9788
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9077
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	term_size
	add	sp, #4
	ldr	r1, [r9, #1072]
	subs	r0, r1, #1
	str	r0, [r9, #1076]
kL551:
	movs	r1, #1
	cmp	r1, #0
	ble	kL552
kL611:
	ldr	r0, [r7, #-16]
	push	{r0}
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	draw
	add	sp, #8
	bl	getkey
	str	r0, [r7, #-48]
	ldr	r0, [r7, #-16]
	push	{r0}
	ldr	r0, [r7, #-20]
	push	{r0}
	ldr	r0, [r7, #-48]
	push	{r0}
	bl	dispatch
	add	sp, #12
	cmp	r0, #0
	bne	kL552
kL553:
	movs	r1, #1
	cmp	r1, #0
	bgt	kL611
kL552:
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9800
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9084
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9812
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9087
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9824
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9089
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	movw	r1, #9836
	adds	r1, r9, r1
	push	{r1}
	movw	r1, #9096
	adds	r0, r9, r1
	pop	{r1}
	str	r0, [r1, #8]
	mov	r0, r1
	push	{r0}
	bl	csi
	add	sp, #8
	ldr	r0, [r7, #-20]
	push	{r0}
	bl	flush
	add	sp, #4
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
	subw	r1, r7, #12
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
kL489:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL509:
	push	{r0}
	movw	r1, #8404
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
kL550:
	push	{r0}
	movw	r1, #8404
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #512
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
kL548:
	push	{r0}
	movw	r1, #8404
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
kL543:
	push	{r0}
	movw	r1, #8447
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #512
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
kL498:
	push	{r0}
	movw	r1, #8447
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
kL503:
	movs	r0, #2
	push	{r0}
	movw	r1, #8384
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
kLr11:
	mov	r0, r4
	b	kL550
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
	.byte	98, 117, 102, 102, 101, 114, 32, 102, 117, 108, 108, 0
	.byte	55, 109, 0
	.byte	32, 91, 109, 111, 100, 105, 102, 105, 101, 100, 93, 0
	.byte	32, 32, 108, 105, 110, 101, 32, 0
	.byte	32, 99, 111, 108, 32, 0
	.byte	32, 32, 32, 0
	.byte	94, 75, 32, 99, 117, 116, 32, 32, 94, 67, 32, 99, 111, 112, 121, 32
	.byte	32, 94, 66, 32, 99, 108, 101, 97, 114, 32, 109, 97, 114, 107, 0
	.byte	94, 79, 32, 115, 97, 118, 101, 32, 94, 88, 32, 113, 117, 105, 116, 32
	.byte	94, 82, 32, 114, 117, 110, 32, 94, 70, 32, 102, 105, 110, 100, 32, 94
	.byte	66, 32, 109, 97, 114, 107, 32, 94, 75, 32, 99, 117, 116, 32, 94, 67
	.byte	32, 99, 111, 112, 121, 32, 94, 85, 32, 112, 97, 115, 116, 101, 0
	.byte	48, 109, 0
	.byte	63, 50, 53, 108, 0
	.byte	75, 0
	.byte	55, 109, 0
	.byte	48, 109, 0
	.byte	48, 109, 0
	.byte	50, 109, 0
	.byte	48, 109, 0
	.byte	63, 50, 53, 104, 0
	.byte	57, 57, 57, 59, 57, 57, 57, 72, 0
	.byte	54, 110, 0
	.byte	99, 97, 110, 110, 111, 116, 32, 119, 114, 105, 116, 101, 32, 0
	.byte	99, 97, 110, 110, 111, 116, 32, 115, 97, 118, 101, 32, 0
	.byte	119, 114, 105, 116, 101, 32, 101, 114, 114, 111, 114, 58, 32, 0
	.byte	32, 111, 102, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	115, 97, 118, 101, 100, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	94, 82, 32, 114, 117, 110, 115, 32, 46, 98, 97, 115, 32, 102, 105, 108
	.byte	101, 115, 0
	.byte	50, 74, 0
	.byte	72, 0
	.byte	63, 50, 53, 104, 0
	.byte	47, 98, 105, 110, 47, 98, 97, 115, 105, 99, 46, 98, 105, 110, 0
	.byte	98, 97, 115, 105, 99, 0
	.byte	13, 10, 80, 114, 101, 115, 115, 32, 97, 110, 121, 32, 107, 101, 121, 0
	.byte	32, 40, 101, 120, 105, 116, 32, 0
	.byte	41, 0
	.byte	110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 99, 117, 116, 0
	.byte	99, 117, 116, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 99, 111, 112, 121, 0
	.byte	99, 111, 112, 105, 101, 100, 32, 0
	.byte	32, 98, 121, 116, 101, 115, 0
	.byte	110, 111, 116, 104, 105, 110, 103, 32, 116, 111, 32, 112, 97, 115, 116, 101
	.byte	0
	.byte	98, 117, 102, 102, 101, 114, 32, 102, 117, 108, 108, 0
	.byte	48, 109, 0
	.byte	75, 0
	.byte	50, 74, 0
	.byte	102, 105, 110, 100, 58, 32, 0
	.byte	99, 97, 110, 99, 101, 108, 108, 101, 100, 0
	.byte	110, 111, 116, 32, 102, 111, 117, 110, 100, 58, 32, 0
	.byte	50, 74, 0
	.byte	117, 110, 115, 97, 118, 101, 100, 32, 99, 104, 97, 110, 103, 101, 115, 44
	.byte	32, 112, 114, 101, 115, 115, 32, 97, 103, 97, 105, 110, 32, 116, 111, 32
	.byte	113, 117, 105, 116, 0
	.byte	109, 97, 114, 107, 32, 99, 108, 101, 97, 114, 101, 100, 0
	.byte	109, 97, 114, 107, 32, 115, 101, 116, 0
	.byte	117, 115, 97, 103, 101, 58, 32, 101, 100, 105, 116, 32, 102, 105, 108, 101
	.byte	10, 0
	.byte	101, 100, 105, 116, 58, 32, 0
	.byte	32, 105, 115, 32, 97, 32, 100, 105, 114, 101, 99, 116, 111, 114, 121, 10
	.byte	0
	.byte	110, 101, 119, 32, 102, 105, 108, 101, 0
	.byte	101, 100, 105, 116, 58, 32, 99, 97, 110, 110, 111, 116, 32, 114, 101, 97
	.byte	100, 32, 0
	.byte	10, 0
	.byte	63, 49, 48, 52, 57, 104, 0
	.byte	50, 74, 0
	.byte	72, 0
	.byte	63, 49, 48, 52, 57, 108, 0
	.byte	63, 50, 53, 104, 0
	.byte	0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	5, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
	.byte	3, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0
	.byte	30, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 0
	.byte	62, 0, 0, 0, 62, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	13, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	18, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	15, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	14, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	15, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0
	.byte	7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	16, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	9, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0
	.byte	11, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	36, 0, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0
	.byte	12, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	17, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	16, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
	.byte	8, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
	.byte	18, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	2, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0
	.byte	1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0
	.byte	6, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
	.byte	4, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 112, 111, 111, 108, 40, 41, 32, 109, 117, 115
	.byte	116, 32, 114, 117, 110, 32, 98, 101, 102, 111, 114, 101, 32, 97, 110, 121
	.byte	32, 97, 108, 108, 111, 99, 97, 116, 105, 111, 110, 10
	.byte	107, 105, 108, 110, 58, 32, 116, 104, 101, 32, 112, 111, 111, 108, 32, 114
	.byte	101, 113, 117, 101, 115, 116, 32, 100, 111, 101, 115, 32, 110, 111, 116, 32
	.byte	102, 105, 116, 32, 109, 101, 109, 111, 114, 121, 10
