	.syntax unified
	.thumb
	.text
	.global	print
print:
	push	{r7, lr}
	mov	r7, sp
	movw	r0, #1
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
	bhi.w	kL2
kL1:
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
	.global	append_int
append_int:
	push	{r4, r5, r6, r7, r10, lr}
	mov	r7, sp
	ldr	r10, [r7, #24]
	ldr	r0, [r7, #28]
	ldr	r6, [r0]
	cmp	r10, #0
	bge.w	kL4
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL7
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL9
kL8:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL5:
	cmp	r1, #0
	beq.w	kL6
kL554:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL554
kL6:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL7:
	movw	r0, #45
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
	ble.w	kL10
	movw	r1, #0
	subs	r5, r1, r5
kL10:
	cmp	r5, #0
	bne.w	kL11
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL14
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL9
kL15:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL12:
	cmp	r1, #0
	beq.w	kL13
kL555:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL555
kL13:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL14:
	movw	r0, #48
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	b.w	kL16
kL11:
	movw	r0, #1
	negs	r0, r0
	mov	r4, r0
kL17:
	mov	r1, r5
	movw	r0, #10
	sdiv	r0, r1, r0
	cmp	r4, r0
	blt.w	kL18
	mov	r1, r4
	movw	r0, #10
	muls	r0, r1
	mov	r4, r0
	b.w	kL17
kL18:
kL19:
	cmp	r4, #0
	bge.w	kL20
kL557:
	addw	r1, r7, #28
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL23
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL9
kL24:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL21:
	cmp	r1, #0
	beq.w	kL22
kL556:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL556
kL22:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL23:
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
	blt.w	kL557
kL20:
kL16:
	ldr	r0, [r7, #28]
	ldr	r1, [r0]
	subs	r0, r1, r6
kL3:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
kL9:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	put_chunk
put_chunk:
	push	{r4, r5, r6, r7, r10, r11, lr}
	mov	r7, sp
	ldr	r10, [r7, #32]
	movw	r11, #0
	movw	r6, #0
kL26:
	ldr	r0, [r7, #28]
	cmp	r6, r0
	bge.w	kL27
kL560:
	ldr	r1, [r7, #28]
	subs	r5, r1, r6
	movw	r0, #512
	cmp	r5, r0
	ble.w	kL28
	movw	r5, #512
kL28:
	addw	r0, r9, #8
	movw	r1, #0
	str	r1, [r0]
	movw	r4, #0
kL29:
	cmp	r4, r5
	bge.w	kL30
kL559:
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL33
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL35
kL34:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL31:
	cmp	r1, #0
	beq.w	kL32
kL558:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL558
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
	bhs.w	kL37
kL36:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #8
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	cmp	r4, r5
	blt.w	kL559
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
	addw	r1, r9, #8
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL39
kL38:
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
	pop	{r1}
	adds	r11, r1, r0
	adds	r6, r6, r5
	ldr	r0, [r7, #28]
	cmp	r6, r0
	blt.w	kL560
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
kL35:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	flush
flush:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1120]
	cmp	r1, #0
	beq.w	kL41
	movw	r0, #1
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
	bhi.w	kL43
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
kL41:
	movw	r0, #0
	addw	r1, r9, #1120
	str	r0, [r1]
	movw	r0, #0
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
	.global	outc
outc:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1120]
	movw	r0, #4000
	cmp	r1, r0
	blt.w	kL45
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
	bhs.w	kL47
kL46:
	mov	r1, r0
	ldr	r0, [r7, #8]
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1120]
	adds	r0, r1, #1
	addw	r1, r9, #1120
	str	r0, [r1]
	movw	r0, #0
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
	.global	out
out:
	push	{r4, r7, lr}
	mov	r7, sp
	movw	r4, #0
kL49:
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	bge.w	kL50
kL561:
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r4
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL52
kL51:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	bl	outc
	add	sp, #8
	adds	r4, r4, #1
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	blt.w	kL561
kL50:
	movw	r0, #0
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
	.global	outn
outn:
	push	{r7, lr}
	mov	r7, sp
	movw	r0, #4240
	adds	r0, r9, r0
	movw	r1, #0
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
	movw	r0, #27
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #91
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
	movw	r0, #27
	push	{r0}
	bl	outc
	add	sp, #8
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r0, #91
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
	movw	r0, #59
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
	movw	r0, #72
	push	{r0}
	bl	outc
	add	sp, #8
	movw	r0, #0
kL55:
	mov	sp, r7
	pop	{r7, pc}
	.global	pushstr
pushstr:
	push	{r4, r7, lr}
	mov	r7, sp
	movw	r4, #0
kL57:
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	bge.w	kL58
kL563:
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL61
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL63
kL62:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL59:
	cmp	r1, #0
	beq.w	kL60
kL562:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL562
kL60:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL61:
	mov	r0, r4
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL65
kL64:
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
	ldr	r0, [r7, #12]
	ldr	r0, [r0]
	cmp	r4, r0
	blt.w	kL563
kL58:
	movw	r0, #0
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
kL63:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	msgstr
msgstr:
	push	{r7, lr}
	mov	r7, sp
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r4, #0
kL68:
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	bge.w	kL69
kL565:
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL72
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL74
kL73:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL70:
	cmp	r1, #0
	beq.w	kL71
kL564:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL564
kL71:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL72:
	mov	r0, r4
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL76
kL75:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	blt.w	kL565
kL69:
	movw	r0, #0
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
kL74:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	bge.w	kL79
	mov	r0, r4
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL81
kL80:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	b.w	kL78
kL79:
	ldr	r0, [r9, #1048]
	adds	r1, r4, r0
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL81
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
	.global	gap_to
gap_to:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
kL84:
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	ble.w	kL85
kL566:
	ldr	r1, [r9, #1048]
	subs	r0, r1, #1
	addw	r1, r9, #1048
	str	r0, [r1]
	ldr	r1, [r9, #1044]
	subs	r0, r1, #1
	addw	r1, r9, #1044
	str	r0, [r1]
	ldr	r0, [r9, #1048]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
kL86:
	push	{r0}
	ldr	r0, [r9, #1044]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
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
	bgt.w	kL566
kL85:
kL89:
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	bge.w	kL90
kL567:
	ldr	r0, [r9, #1044]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
kL91:
	push	{r0}
	ldr	r0, [r9, #1048]
	addw	r1, r7, #16
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL87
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
	addw	r1, r9, #1044
	str	r0, [r1]
	ldr	r1, [r9, #1048]
	adds	r0, r1, #1
	addw	r1, r9, #1048
	str	r0, [r1]
	ldr	r1, [r9, #1044]
	cmp	r1, r4
	blt.w	kL567
kL90:
	movw	r0, #0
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
	.global	ins
ins:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1048]
	cmp	r1, r0
	bne.w	kL94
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
	movw	r0, #0
	b.w	kL93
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
	bhs.w	kL96
kL95:
	mov	r1, r0
	ldr	r0, [r7, #8]
	addw	r2, r7, #12
	ldr	r2, [r2]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1044]
	adds	r0, r1, #1
	addw	r1, r9, #1044
	str	r0, [r1]
	ldr	r1, [r9, #1056]
	adds	r0, r1, #1
	addw	r1, r9, #1056
	str	r0, [r1]
	movw	r0, #1
	addw	r1, r9, #1084
	str	r0, [r1]
	movw	r0, #1
	negs	r0, r0
	addw	r1, r9, #1096
	str	r0, [r1]
	movw	r0, #1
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
	.global	del
del:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
	cmp	r4, #0
	bge.w	kL98
	movw	r0, #0
	b.w	kL97
kL98:
	mov	r0, r4
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	blt.w	kL99
	movw	r0, #0
	b.w	kL97
kL99:
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	gap_to
	add	sp, #8
	ldr	r1, [r9, #1048]
	adds	r0, r1, #1
	addw	r1, r9, #1048
	str	r0, [r1]
	addw	r1, r9, #1056
	str	r4, [r1]
	movw	r0, #1
	addw	r1, r9, #1084
	str	r0, [r1]
	movw	r0, #1
	negs	r0, r0
	addw	r1, r9, #1096
	str	r0, [r1]
	movw	r0, #1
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
	ble.w	kL102
kL568:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r1, [r7, #8]
	subs	r0, r1, #1
	push	{r0}
	bl	at
	add	sp, #8
	cmp	r0, #10
	beq.w	kL102
kL103:
	ldr	r1, [r7, #8]
	subs	r0, r1, #1
	addw	r1, r7, #8
	str	r0, [r1]
	ldr	r1, [r7, #8]
	cmp	r1, #0
	bgt.w	kL568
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
	bge.w	kL106
kL569:
	ldr	r0, [r7, #12]
	push	{r0}
	ldr	r0, [r7, #8]
	push	{r0}
	bl	at
	add	sp, #8
	cmp	r0, #10
	beq.w	kL106
kL107:
	ldr	r1, [r7, #8]
	adds	r0, r1, #1
	addw	r1, r7, #8
	str	r0, [r1]
	ldr	r1, [r7, #8]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	blt.w	kL569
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
	bne.w	kL109
	movw	r3, #8
	ldr	r1, [r7, #8]
	movw	r0, #8
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	subs	r0, r3, r0
	b.w	kL108
kL109:
	movw	r0, #1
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
	movw	r5, #0
kL111:
	cmp	r4, r6
	bge.w	kL112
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
	blt.w	kL570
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
	movw	r4, #0
kL114:
	ldr	r1, [r7, #24]
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bge.w	kL115
kL571:
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #24]
	push	{r0}
	bl	at
	add	sp, #8
	mov	r5, r0
	cmp	r5, #10
	beq.w	kL115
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
	bgt.w	kL115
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
	blt.w	kL571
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
	bne.w	kL119
	movw	r0, #0
	b.w	kL118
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
	addw	r1, r9, #1056
	str	r0, [r1]
	movw	r0, #1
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
	blt.w	kL121
	movw	r0, #0
	b.w	kL120
kL121:
	ldr	r0, [r7, #12]
	push	{r0}
	adds	r0, r4, #1
	push	{r0}
	ldr	r0, [r9, #1060]
	push	{r0}
	bl	pos_at_col
	add	sp, #12
	addw	r1, r9, #1056
	str	r0, [r1]
	movw	r0, #1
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
	movw	r4, #0
kL123:
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	bge.w	kL124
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
	blt.w	kL125
	movw	r0, #0
	b.w	kL122
kL125:
	ldr	r1, [r7, #-8]
	adds	r0, r1, #1
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	blt.w	kL572
kL124:
	movw	r0, #1
kL122:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	sels
sels:
	push	{r7, lr}
	ldr	r1, [r9, #1096]
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge.w	kL127
	ldr	r0, [r9, #1096]
	b.w	kL126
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
	bge.w	kL129
	ldr	r4, [r9, #1056]
kL129:
	mov	r0, r4
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge.w	kL130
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
	movw	r5, #1
	movw	r4, #0
kL132:
	ldr	r0, [r9, #1056]
	cmp	r4, r0
	bge.w	kL133
kL573:
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r4
	push	{r0}
	bl	at
	add	sp, #8
	cmp	r0, #10
	bne.w	kL134
	adds	r5, r5, #1
kL134:
	adds	r4, r4, #1
	ldr	r0, [r9, #1056]
	cmp	r4, r0
	blt.w	kL573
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
	bge.w	kL136
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	addw	r1, r9, #1064
	str	r0, [r1]
kL136:
	movw	r4, #0
	ldr	r0, [r9, #1064]
	str	r0, [r7, #-8]
kL137:
	movw	r1, #1
	cmp	r1, #0
	ble.w	kL138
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
	bge.w	kL138
kL139:
	ldr	r1, [r7, #-8]
	adds	r0, r1, #1
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	movw	r1, #1
	cmp	r1, #0
	bgt.w	kL574
kL138:
kL140:
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	blt.w	kL141
kL575:
	ldr	r0, [r7, #16]
	push	{r0}
	ldr	r0, [r9, #1064]
	push	{r0}
	bl	lend
	add	sp, #8
	adds	r0, r0, #1
	addw	r1, r9, #1064
	str	r0, [r1]
	subs	r4, r4, #1
	ldr	r0, [r9, #1076]
	cmp	r4, r0
	bge.w	kL575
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
	bge.w	kL142
	addw	r1, r9, #1068
	str	r5, [r1]
kL142:
	ldr	r1, [r9, #1068]
	ldr	r0, [r9, #1080]
	adds	r0, r1, r0
	cmp	r5, r0
	blt.w	kL143
	ldr	r0, [r9, #1080]
	subs	r1, r5, r0
	adds	r0, r1, #1
	addw	r1, r9, #1068
	str	r0, [r1]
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
	movw	r0, #0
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
	movw	r1, #0
	str	r1, [r0]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL147
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL149
kL148:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL145:
	cmp	r1, #0
	beq.w	kL146
kL576:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL576
kL146:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL147:
	movw	r0, #32
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movw	r4, #0
kL150:
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	bge.w	kL151
kL578:
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL154
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL149
kL155:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL152:
	cmp	r1, #0
	beq.w	kL153
kL577:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL577
kL153:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL154:
	mov	r0, r4
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL157
kL156:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	ldr	r0, [r9, #1108]
	cmp	r4, r0
	blt.w	kL578
kL151:
	ldr	r1, [r9, #1084]
	cmp	r1, #0
	beq.w	kL158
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
	ble.w	kL159
	movw	r4, #0
kL160:
	ldr	r0, [r9, #2168]
	cmp	r4, r0
	bge.w	kL169
kL162:
	ldr	r1, [r7, #-8]
	cmp	r1, #250
kL163:
	bge.w	kL169
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL166
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL149
kL167:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL164:
	cmp	r1, #0
	beq.w	kL165
kL579:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL579
kL165:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL166:
	mov	r0, r4
	addw	r1, r9, #2168
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL157
kL168:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #3204
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-8]
	adds	r0, r1, #1
	str	r0, [r7, #-8]
	adds	r4, r4, #1
	b.w	kL160
kL161:
	b.w	kL169
kL159:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt.w	kL170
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
	b.w	kL171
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
	movw	r4, #0
kL172:
	ldr	r1, [r9, #1080]
	subs	r0, r1, #1
	cmp	r4, r0
	bge.w	kL173
	ldr	r0, [r7, #-8]
	cmp	r4, r0
	bge.w	kL174
	ldr	r0, [r7, #12]
	push	{r0}
	mov	r0, r4
	addw	r1, r9, #3204
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL157
kL175:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	bl	outc
	add	sp, #8
	b.w	kL176
kL174:
	ldr	r0, [r7, #12]
	push	{r0}
	movw	r0, #32
	push	{r0}
	bl	outc
	add	sp, #8
kL176:
	adds	r4, r4, #1
	b.w	kL172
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
	movw	r0, #0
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
kL149:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	movw	r0, #1
	negs	r0, r0
	str	r0, [r7, #-8]
	movw	r0, #1
	negs	r0, r0
	str	r0, [r7, #-12]
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt.w	kL178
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
	movw	r0, #1
	str	r0, [r7, #-24]
	movw	r0, #0
	str	r0, [r7, #-28]
kL179:
	ldr	r1, [r7, #-28]
	ldr	r0, [r9, #1076]
	cmp	r1, r0
	bge.w	kL180
kL581:
	ldr	r0, [r7, #28]
	push	{r0}
	ldr	r0, [r7, #-28]
	push	{r0}
	movw	r0, #0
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
	beq.w	kL181
	movw	r6, #0
	movw	r0, #0
	str	r0, [r7, #-36]
	movw	r5, #0
kL182:
	ldr	r0, [r7, #-16]
	cmp	r11, r0
	bge.w	kL183
kL580:
	ldr	r0, [r7, #32]
	push	{r0}
	mov	r0, r11
	push	{r0}
	bl	at
	add	sp, #8
	mov	r5, r0
	cmp	r5, #10
	beq.w	kL183
kL184:
	mov	r0, r5
	push	{r0}
	mov	r0, r6
	push	{r0}
	bl	cwidth
	add	sp, #8
	mov	r10, r0
	mov	r4, r6
	movw	r0, #0
	str	r0, [r7, #-52]
	ldr	r0, [r7, #-8]
	cmp	r11, r0
	blt.w	kL187
kL185:
	ldr	r0, [r7, #-12]
	cmp	r11, r0
kL186:
	bge.w	kL187
	movw	r0, #1
	str	r0, [r7, #-52]
kL187:
	ldr	r1, [r7, #-52]
	ldr	r0, [r7, #-36]
	cmp	r1, r0
	beq.w	kL188
	ldr	r1, [r7, #-52]
	cmp	r1, #0
	beq.w	kL189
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
	b.w	kL190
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
	bge.w	kL192
	ldr	r0, [r9, #1068]
	cmp	r4, r0
	blt.w	kL195
kL193:
	ldr	r1, [r9, #1068]
	ldr	r0, [r9, #1080]
	adds	r0, r1, r0
	cmp	r4, r0
kL194:
	bge.w	kL195
	cmp	r5, #9
	bne.w	kL196
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r0, #32
	push	{r0}
	bl	outc
	add	sp, #8
	b.w	kL197
kL196:
	cmp	r5, #32
	bge.w	kL198
	movs	r0, #1
	b.w	kL199
kL198:
	cmp	r5, #127
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL199:
	cmp	r0, #0
	beq.w	kL200
	ldr	r0, [r7, #28]
	push	{r0}
	movw	r0, #63
	push	{r0}
	bl	outc
	add	sp, #8
	b.w	kL201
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
	b.w	kL191
kL192:
	adds	r6, r6, r10
	adds	r11, r11, #1
	ldr	r0, [r7, #-16]
	cmp	r11, r0
	blt.w	kL580
kL183:
	ldr	r1, [r7, #-36]
	cmp	r1, #0
	beq.w	kL202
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
	blt.w	kL203
	movw	r0, #0
	str	r0, [r7, #-24]
	b.w	kL205
kL203:
	adds	r11, r11, #1
kL204:
	b.w	kL205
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
	movw	r0, #126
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
	blt.w	kL581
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
	movw	r0, #0
kL177:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, r11, pc}
	.global	waitkey
waitkey:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r5, [r7, #16]
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #2
	blx	r8
	mov	sp, r4
	pop	{r4}
	mov	r4, r0
kL207:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #18
	blx	r8
	mov	sp, r4
	pop	{r4}
	cmp	r0, #0
	bne.w	kL208
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #2
	blx	r8
	mov	sp, r4
	pop	{r4}
	subs	r1, r0, r4
	cmp	r1, r5
	ble.w	kL207
	movw	r0, #1
	negs	r0, r0
	b.w	kL206
kL209:
	b.w	kL207
kL208:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #17
	blx	r8
	mov	sp, r4
	pop	{r4}
kL206:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	letterkey
letterkey:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #12]
	cmp	r4, #65
	bne.w	kL211
	movw	r0, #1000
	b.w	kL210
kL211:
	cmp	r4, #66
	bne.w	kL212
	movw	r0, #1001
	b.w	kL210
kL212:
	cmp	r4, #67
	bne.w	kL213
	movw	r0, #1002
	b.w	kL210
kL213:
	cmp	r4, #68
	bne.w	kL214
	movw	r0, #1003
	b.w	kL210
kL214:
	cmp	r4, #72
	bne.w	kL215
	movw	r0, #1004
	b.w	kL210
kL215:
	cmp	r4, #70
	bne.w	kL216
	movw	r0, #1005
	b.w	kL210
kL216:
	movw	r0, #1009
kL210:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	getkey
getkey:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	movw	r4, #0
	movw	r5, #0
kL218:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #18
	blx	r8
	mov	sp, r4
	pop	{r4}
	cmp	r0, #0
	bne.w	kL219
	movw	r0, #5
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #4
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	mov	r1, r0
	ldr	r0, [r9, #1092]
	cmp	r1, r0
	beq.w	kL220
	movw	r0, #1010
	b.w	kL217
kL220:
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #3
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	b.w	kL218
kL219:
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #17
	blx	r8
	mov	sp, r4
	pop	{r4}
	mov	r4, r0
	cmp	r4, #27
	beq.w	kL221
	mov	r0, r4
	b.w	kL217
kL221:
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	cmp	r4, #0
	bge.w	kL222
	movw	r0, #27
	b.w	kL217
kL222:
	cmp	r4, #91
	beq.w	kL225
kL223:
	cmp	r4, #79
kL224:
	beq.w	kL225
	movw	r0, #1009
	b.w	kL217
kL225:
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	cmp	r4, #48
	bge.w	kL226
	movs	r0, #1
	b.w	kL227
kL226:
	cmp	r4, #57
	ite	gt
	movgt	r0, #1
	movle	r0, #0
kL227:
	cmp	r0, #0
	beq.w	kL228
	mov	r0, r4
	push	{r0}
	bl	letterkey
	add	sp, #4
	b.w	kL217
kL228:
	movw	r5, #0
kL229:
	cmp	r4, #48
	blt.w	kL230
kL582:
kL231:
	cmp	r4, #57
kL232:
	bgt.w	kL230
	mov	r1, r5
	movw	r0, #10
	muls	r0, r1
	adds	r1, r0, r4
	subs	r5, r1, #48
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	cmp	r4, #48
	bge.w	kL582
kL230:
kL233:
	cmp	r4, #59
	bne.w	kL235
	movs	r0, #1
	b.w	kL236
kL235:
	cmp	r4, #48
	bge.w	kL237
	movs	r0, #0
	b.w	kL238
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
	beq.w	kL234
	movw	r0, #50
	push	{r0}
	bl	waitkey
	add	sp, #4
	mov	r4, r0
	b.w	kL233
kL234:
	cmp	r4, #126
	beq.w	kL239
	mov	r0, r4
	push	{r0}
	bl	letterkey
	add	sp, #4
	b.w	kL217
kL239:
	cmp	r5, #1
	bne.w	kL240
	movs	r0, #1
	b.w	kL241
kL240:
	cmp	r5, #7
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL241:
	cmp	r0, #0
	beq.w	kL242
	movw	r0, #1004
	b.w	kL217
kL242:
	cmp	r5, #4
	bne.w	kL243
	movs	r0, #1
	b.w	kL244
kL243:
	cmp	r5, #8
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL244:
	cmp	r0, #0
	beq.w	kL245
	movw	r0, #1005
	b.w	kL217
kL245:
	cmp	r5, #3
	bne.w	kL246
	movw	r0, #1008
	b.w	kL217
kL246:
	cmp	r5, #5
	bne.w	kL247
	movw	r0, #1006
	b.w	kL217
kL247:
	cmp	r5, #6
	bne.w	kL248
	movw	r0, #1007
	b.w	kL217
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
	movw	r0, #0
	str	r0, [r7, #-4]
	movw	r5, #0
	movw	r0, #5
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #4
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	mov	r4, r0
	addw	r1, r9, #1092
	str	r4, [r1]
	mov	r1, r4
	movw	r0, #65535
	ands	r0, r1, r0
	addw	r1, r9, #1080
	str	r0, [r1]
	mov	r1, r4
	movw	r0, #16
	asr.w	r0, r1, r0
	addw	r1, r9, #1072
	str	r0, [r1]
	ldr	r1, [r9, #1080]
	cmp	r1, #20
	bge.w	kL250
	movw	r0, #80
	addw	r1, r9, #1080
	str	r0, [r1]
kL250:
	ldr	r1, [r9, #1072]
	cmp	r1, #4
	bge.w	kL251
	movw	r0, #24
	addw	r1, r9, #1072
	str	r0, [r1]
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
	beq.w	kL252
	movw	r0, #0
	b.w	kL249
kL252:
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	cmp	r0, #91
	beq.w	kL253
	movw	r0, #0
	b.w	kL249
kL253:
	movw	r5, #0
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
kL254:
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	blt.w	kL255
kL583:
kL256:
	ldr	r1, [r7, #-4]
	cmp	r1, #57
kL257:
	bgt.w	kL255
	mov	r1, r5
	movw	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r1, r1, r0
	subs	r5, r1, #48
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	bge.w	kL583
kL255:
	ldr	r1, [r7, #-4]
	cmp	r1, #59
	beq.w	kL258
	movw	r0, #0
	b.w	kL249
kL258:
	movw	r4, #0
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
kL259:
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	blt.w	kL260
kL584:
kL261:
	ldr	r1, [r7, #-4]
	cmp	r1, #57
kL262:
	bgt.w	kL260
	mov	r1, r4
	movw	r0, #10
	muls	r0, r1
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r1, r1, r0
	subs	r4, r1, #48
	movw	r0, #100
	push	{r0}
	bl	waitkey
	add	sp, #4
	str	r0, [r7, #-4]
	ldr	r1, [r7, #-4]
	cmp	r1, #48
	bge.w	kL584
kL260:
	ldr	r1, [r7, #-4]
	cmp	r1, #82
	bne.w	kL267
kL265:
	cmp	r5, #4
kL266:
	blt.w	kL267
kL263:
	cmp	r4, #20
kL264:
	blt.w	kL267
	addw	r1, r9, #1072
	str	r5, [r1]
	addw	r1, r9, #1080
	str	r4, [r1]
kL267:
	movw	r0, #0
kL249:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
	.global	resized
resized:
	push	{r7, lr}
	mov	r7, sp
	movw	r0, #5
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #4
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	addw	r1, r9, #1092
	str	r0, [r1]
	ldr	r1, [r9, #1092]
	movw	r0, #65535
	ands	r0, r1, r0
	addw	r1, r9, #1080
	str	r0, [r1]
	ldr	r1, [r9, #1092]
	movw	r0, #16
	asr.w	r0, r1, r0
	addw	r1, r9, #1072
	str	r0, [r1]
	ldr	r1, [r9, #1080]
	cmp	r1, #20
	bge.w	kL269
	movw	r0, #80
	addw	r1, r9, #1080
	str	r0, [r1]
kL269:
	ldr	r1, [r9, #1072]
	cmp	r1, #4
	bge.w	kL270
	movw	r0, #24
	addw	r1, r9, #1072
	str	r0, [r1]
kL270:
	ldr	r1, [r9, #1072]
	subs	r0, r1, #1
	addw	r1, r9, #1076
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1068
	str	r0, [r1]
	movw	r0, #0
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
	movw	r0, #1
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
	mov	r5, r0
	cmp	r5, #0
	bge.w	kL272
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r0, #0
	b.w	kL271
kL272:
	movw	r4, #0
	bl	tlen
	mov	r6, r0
	ldr	r1, [r9, #1044]
	cmp	r1, #0
	ble.w	kL273
	mov	r0, r4
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	mov	r0, r5
	push	{r0}
	movw	r0, #0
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
	ble.w	kL274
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
	cmp	r0, #0
	bge.w	kL275
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r0, #0
	b.w	kL271
kL275:
	cmp	r4, r6
	beq.w	kL276
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r0, #0
	b.w	kL271
kL276:
	movw	r0, #0
	addw	r1, r9, #1084
	str	r0, [r1]
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r0, #1
kL271:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	isbas
isbas:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1108]
	cmp	r1, #4
	bge.w	kL278
	movw	r0, #0
	b.w	kL277
kL278:
	ldr	r1, [r9, #1108]
	subs	r5, r1, #4
	mov	r0, r5
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL279:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #46
	beq.w	kL281
	movw	r0, #0
	b.w	kL277
kL281:
	adds	r0, r5, #1
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL282:
	ldr	r3, [r1, #8]
	ldrb	r4, [r0, r3]
	cmp	r4, #98
	beq.w	kL285
kL283:
	cmp	r4, #66
kL284:
	beq.w	kL285
	movw	r0, #0
	b.w	kL277
kL285:
	adds	r0, r5, #2
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL286:
	ldr	r3, [r1, #8]
	ldrb	r4, [r0, r3]
	cmp	r4, #97
	beq.w	kL289
kL287:
	cmp	r4, #65
kL288:
	beq.w	kL289
	movw	r0, #0
	b.w	kL277
kL289:
	adds	r0, r5, #3
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL280
kL290:
	ldr	r3, [r1, #8]
	ldrb	r4, [r0, r3]
	cmp	r4, #115
	beq.w	kL293
kL291:
	cmp	r4, #83
kL292:
	beq.w	kL293
	movw	r0, #0
	b.w	kL277
kL293:
	movw	r0, #1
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
	.global	runbas
runbas:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #16]
	push	{r0}
	bl	save
	add	sp, #4
	cmp	r0, #0
	bne.w	kL295
	movw	r0, #0
	b.w	kL294
kL295:
	bl	isbas
	cmp	r0, #0
	bne.w	kL296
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
	movw	r0, #0
	b.w	kL294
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
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #1
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	mov	r4, r0
	movw	r0, #2
	push	{r0}
	movw	r0, #7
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
	movs	r0, #19
	blx	r8
	mov	sp, r4
	pop	{r4}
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
	beq.w	kL297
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
	bne.w	kL299
	bl	resized
	b.w	kL298
kL299:
	movw	r0, #1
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
	bge.w	kL301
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
	bne.w	kL303
	movw	r0, #0
	addw	r1, r9, #1124
	str	r0, [r1]
kL303:
	ldr	r1, [r9, #1124]
	ldr	r0, [r7, #16]
	adds	r1, r1, r0
	ldr	r0, [r7, #20]
	subs	r4, r1, r0
	movw	r0, #5276
	ldr	r0, [r9, r0]
	cmp	r4, r0
	ble.w	kL304
	mov	r0, r4
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL308
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL310
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL310
kL307:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL305:
	cmp	r2, #0
	beq.w	kL306
kL585:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL585
kL306:
	addw	r2, r9, #4
	ldr	r2, [r2]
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
	bge.w	kL312
kL587:
	ldr	r2, [r9, #1124]
	movw	r0, #5276
	ldr	r0, [r9, r0]
	cmp	r2, r0
	bne.w	kL313
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL316
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL310
kL317:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL314:
	cmp	r1, #0
	beq.w	kL315
kL586:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL586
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
	b.w	kL318
kL313:
	ldr	r0, [r9, #1124]
	movw	r1, #5276
	ldr	r2, [r9, r1]
	cmp	r0, r2
	bhs.w	kL320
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
	addw	r1, r9, #1124
	str	r0, [r1]
	ldr	r1, [r7, #20]
	adds	r0, r1, #1
	addw	r1, r7, #20
	str	r0, [r1]
	ldr	r1, [r7, #20]
	ldr	r0, [r7, #16]
	cmp	r1, r0
	blt.w	kL587
kL312:
	movw	r0, #1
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
kL310:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	cutk
cutk:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	movw	r4, #0
	movw	r5, #0
	ldr	r6, [r7, #20]
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	bge.w	kL322
	movw	r0, #1
	addw	r1, r9, #1100
	str	r0, [r1]
	b.w	kL323
kL322:
	movw	r0, #0
	addw	r1, r9, #1100
	str	r0, [r1]
kL323:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt.w	kL324
	bl	sels
	mov	r4, r0
	bl	sele
	mov	r5, r0
	movw	r6, #0
	b.w	kL325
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
	bne.w	kL326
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
	movw	r0, #0
	b.w	kL321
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
	bne.w	kL327
	movw	r0, #0
	b.w	kL321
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
	addw	r1, r9, #1048
	str	r0, [r1]
	addw	r1, r9, #1056
	str	r4, [r1]
	movw	r0, #1
	addw	r1, r9, #1084
	str	r0, [r1]
	movw	r0, #1
	negs	r0, r0
	addw	r1, r9, #1096
	str	r0, [r1]
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r0, #1
kL321:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	copyk
copyk:
	push	{r4, r5, r6, r7, lr}
	mov	r7, sp
	movw	r5, #0
	movw	r4, #0
	ldr	r6, [r7, #20]
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	bge.w	kL329
	movw	r0, #1
	addw	r1, r9, #1100
	str	r0, [r1]
	b.w	kL330
kL329:
	movw	r0, #0
	addw	r1, r9, #1100
	str	r0, [r1]
kL330:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt.w	kL331
	bl	sels
	mov	r5, r0
	bl	sele
	mov	r4, r0
	movw	r6, #0
	b.w	kL332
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
	bne.w	kL333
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
	movw	r0, #0
	b.w	kL328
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
	bne.w	kL334
	movw	r0, #0
	b.w	kL328
kL334:
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt.w	kL335
	movw	r0, #1
	negs	r0, r0
	addw	r1, r9, #1096
	str	r0, [r1]
	b.w	kL336
kL335:
	addw	r1, r9, #1056
	str	r4, [r1]
kL336:
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r0, #1
kL328:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
	.global	pastek
pastek:
	push	{r4, r7, lr}
	mov	r7, sp
	ldr	r1, [r9, #1124]
	cmp	r1, #0
	bne.w	kL338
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
	movw	r0, #0
	b.w	kL337
kL338:
	ldr	r2, [r9, #1124]
	ldr	r1, [r9, #1048]
	ldr	r0, [r9, #1044]
	subs	r0, r1, r0
	cmp	r2, r0
	ble.w	kL339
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
	movw	r0, #0
	b.w	kL337
kL339:
	movw	r4, #0
kL340:
	ldr	r0, [r9, #1124]
	cmp	r4, r0
	bge.w	kL341
kL588:
	ldr	r0, [r7, #12]
	push	{r0}
	mov	r0, r4
	movw	r1, #5276
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL343
kL342:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	bl	ins
	add	sp, #8
	adds	r4, r4, #1
	ldr	r0, [r9, #1124]
	cmp	r4, r0
	blt.w	kL588
kL341:
	movw	r0, #1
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
	.global	promptk
promptk:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	movw	r5, #0
	movw	r4, #0
kL345:
	movw	r1, #1
	cmp	r1, #0
	ble.w	kL346
kL591:
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r9, #1076]
	push	{r0}
	movw	r0, #0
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
	movw	r4, #0
kL347:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bge.w	kL348
kL589:
	ldr	r0, [r7, #20]
	push	{r0}
	mov	r0, r4
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL350
kL349:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	bl	outc
	add	sp, #8
	adds	r4, r4, #1
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	blt.w	kL589
kL348:
	ldr	r0, [r7, #20]
	push	{r0}
	bl	flush
	add	sp, #4
	bl	getkey
	mov	r5, r0
	movw	r0, #1010
	cmp	r5, r0
	bne.w	kL351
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
	b.w	kL345
kL351:
	cmp	r5, #13
	bne.w	kL352
	movs	r0, #1
	b.w	kL353
kL352:
	cmp	r5, #10
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL353:
	cmp	r0, #0
	beq.w	kL354
	movw	r0, #1
	b.w	kL344
kL354:
	cmp	r5, #27
	bne.w	kL359
	movs	r0, #1
	b.w	kL360
kL359:
	cmp	r5, #3
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL360:
	cmp	r0, #0
	beq.w	kL357
	movs	r0, #1
	b.w	kL358
kL357:
	cmp	r5, #24
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL358:
	cmp	r0, #0
	beq.w	kL355
	movs	r0, #1
	b.w	kL356
kL355:
	cmp	r5, #7
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL356:
	cmp	r0, #0
	beq.w	kL361
	movw	r0, #0
	b.w	kL344
kL361:
	cmp	r5, #127
	bne.w	kL362
	movs	r0, #1
	b.w	kL363
kL362:
	cmp	r5, #8
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL363:
	cmp	r0, #0
	beq.w	kL364
	ldr	r1, [r9, #1128]
	cmp	r1, #0
	ble.w	kL345
	ldr	r1, [r9, #1128]
	subs	r0, r1, #1
	addw	r1, r9, #1128
	str	r0, [r1]
kL365:
	b.w	kL345
kL364:
	cmp	r5, #32
	blt.w	kL345
kL369:
	cmp	r5, #127
kL370:
	bge.w	kL345
kL367:
	ldr	r1, [r9, #1128]
	cmp	r1, #62
kL368:
	bge.w	kL345
	ldr	r2, [r9, #1128]
	movw	r0, #6312
	ldr	r0, [r9, r0]
	cmp	r2, r0
	bne.w	kL372
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL375
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL377
kL376:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL373:
	cmp	r1, #0
	beq.w	kL374
kL590:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL590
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
	b.w	kL378
kL372:
	ldr	r0, [r9, #1128]
	movw	r1, #6312
	ldr	r2, [r9, r1]
	cmp	r0, r2
	bhs.w	kL350
kL379:
	movw	r2, #6312
	adds	r2, r9, r2
	ldr	r3, [r2, #8]
	strb	r5, [r3, r0]
kL378:
	ldr	r1, [r9, #1128]
	adds	r0, r1, #1
	addw	r1, r9, #1128
	str	r0, [r1]
kL371:
kL366:
	movw	r1, #1
	cmp	r1, #0
	bgt.w	kL591
kL346:
	movw	r0, #0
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
kL377:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	findfrom
findfrom:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	bl	tlen
	str	r0, [r7, #-4]
	ldr	r1, [r9, #1128]
	cmp	r1, #0
	bne.w	kL381
	movw	r0, #1
	negs	r0, r0
	b.w	kL380
kL381:
	ldr	r5, [r7, #16]
kL382:
	ldr	r0, [r9, #1128]
	adds	r1, r5, r0
	ldr	r0, [r7, #-4]
	cmp	r1, r0
	bgt.w	kL383
	movw	r4, #0
kL384:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bge.w	kL385
kL592:
	ldr	r0, [r7, #20]
	push	{r0}
	adds	r0, r5, r4
	push	{r0}
	bl	at
	add	sp, #8
	push	{r0}
	mov	r0, r4
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL387
kL386:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	pop	{r1}
	cmp	r1, r0
	bne.w	kL385
kL388:
	adds	r4, r4, #1
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	blt.w	kL592
kL385:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bne.w	kL389
	mov	r0, r5
	b.w	kL380
kL389:
	adds	r5, r5, #1
	b.w	kL382
kL383:
	movw	r0, #1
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
	bne.w	kL391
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
	movw	r0, #0
	b.w	kL390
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
	bge.w	kL392
	ldr	r0, [r7, #20]
	push	{r0}
	movw	r0, #0
	push	{r0}
	bl	findfrom
	add	sp, #8
	mov	r5, r0
kL392:
	cmp	r5, #0
	bge.w	kL393
	addw	r0, r9, #2168
	movw	r1, #0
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
	movw	r4, #0
kL394:
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	bge.w	kL395
kL594:
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL398
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL400
kL399:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL396:
	cmp	r1, #0
	beq.w	kL397
kL593:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL593
kL397:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL398:
	mov	r0, r4
	movw	r1, #6312
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL402
kL401:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	addw	r1, r9, #2168
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	ldr	r0, [r9, #1128]
	cmp	r4, r0
	blt.w	kL594
kL395:
	movw	r0, #0
	b.w	kL390
kL393:
	addw	r1, r9, #1056
	str	r5, [r1]
	ldr	r0, [r7, #20]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	addw	r1, r9, #1060
	str	r0, [r1]
	movw	r0, #1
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
kL400:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	movw	r4, #0
	movw	r0, #7348
	adds	r0, r9, r0
	movw	r1, #0
	str	r1, [r0]
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #0
	movs	r0, #18
	blx	r8
	mov	sp, r4
	pop	{r4}
	cmp	r0, #0
	bne.w	kL404
kL405:
	ldr	r1, [r7, #-4]
	adds	r1, r1, r4
	ldr	r0, [r9, #1056]
	cmp	r1, r0
	bge.w	kL406
	cmp	r4, #63
	bge.w	kL406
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
	bne.w	kL408
	movs	r0, #1
	b.w	kL409
kL408:
	ldr	r1, [r7, #-12]
	cmp	r1, #9
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL409:
	cmp	r0, #0
	beq.w	kL406
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL413
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL415
kL414:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL411:
	cmp	r1, #0
	beq.w	kL412
kL595:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL595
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
	b.w	kL405
kL410:
	b.w	kL406
kL416:
	b.w	kL405
kL406:
kL404:
	ldr	r0, [r7, #16]
	push	{r0}
	movw	r0, #10
	push	{r0}
	bl	ins
	add	sp, #8
	cmp	r0, #0
	bne.w	kL417
	movw	r0, #0
	b.w	kL403
kL417:
	movw	r5, #0
kL418:
	cmp	r5, r4
	bge.w	kL419
kL596:
	ldr	r0, [r7, #16]
	push	{r0}
	mov	r0, r5
	movw	r1, #7348
	adds	r1, r9, r1
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL421
kL420:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	bl	ins
	add	sp, #8
	adds	r5, r5, #1
	cmp	r5, r4
	blt.w	kL596
kL419:
	movw	r0, #1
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
kL415:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.global	dispatch
dispatch:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r4, [r7, #16]
	movw	r0, #1010
	cmp	r4, r0
	bne.w	kL423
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
	movw	r0, #0
	b.w	kL422
kL423:
	cmp	r4, #24
	beq.w	kL426
kL424:
	cmp	r4, #17
kL425:
	beq.w	kL426
	movw	r0, #0
	addw	r1, r9, #1088
	str	r0, [r1]
kL426:
	movw	r0, #1009
	cmp	r4, r0
	beq.w	kL427
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
kL427:
	cmp	r4, #24
	bne.w	kL428
	movs	r0, #1
	b.w	kL429
kL428:
	cmp	r4, #17
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL429:
	cmp	r0, #0
	beq.w	kL430
	ldr	r1, [r9, #1084]
	cmp	r1, #0
	beq.w	kL433
kL431:
	ldr	r1, [r9, #1088]
	cmp	r1, #0
kL432:
	bne.w	kL433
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
	movw	r0, #1
	addw	r1, r9, #1088
	str	r0, [r1]
	b.w	kL434
kL433:
	movw	r0, #1
	b.w	kL422
kL434:
kL430:
	cmp	r4, #15
	bne.w	kL435
	movs	r0, #1
	b.w	kL436
kL435:
	cmp	r4, #19
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL436:
	cmp	r0, #0
	beq.w	kL437
	ldr	r0, [r7, #24]
	push	{r0}
	bl	save
	add	sp, #4
kL437:
	cmp	r4, #18
	bne.w	kL438
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	runbas
	add	sp, #8
kL438:
	cmp	r4, #6
	bne.w	kL439
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r7, #20]
	push	{r0}
	bl	findk
	add	sp, #8
kL439:
	cmp	r4, #2
	bne.w	kL440
	ldr	r1, [r9, #1096]
	cmp	r1, #0
	blt.w	kL441
	movw	r0, #1
	negs	r0, r0
	addw	r1, r9, #1096
	str	r0, [r1]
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
	b.w	kL442
kL441:
	ldr	r0, [r9, #1056]
	addw	r1, r9, #1096
	str	r0, [r1]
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
	bne.w	kL443
	movw	r5, #0
	ldr	r1, [r9, #1116]
	cmp	r1, #11
	bne.w	kL444
	ldr	r1, [r9, #1100]
	cmp	r1, #0
	beq.w	kL445
	movw	r5, #1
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL443:
	cmp	r4, #3
	bne.w	kL446
	movw	r5, #0
	ldr	r1, [r9, #1116]
	cmp	r1, #3
	bne.w	kL447
	ldr	r1, [r9, #1100]
	cmp	r1, #0
	beq.w	kL448
	movw	r5, #1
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL446:
	cmp	r4, #21
	bne.w	kL449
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL449:
	cmp	r4, #13
	bne.w	kL450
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL450:
	cmp	r4, #10
	bne.w	kL451
	ldr	r1, [r9, #1112]
	cmp	r1, #0
	bne.w	kL452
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL451:
	cmp	r4, #127
	bne.w	kL453
	movs	r0, #1
	b.w	kL454
kL453:
	cmp	r4, #8
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL454:
	cmp	r0, #0
	beq.w	kL455
	ldr	r1, [r9, #1056]
	cmp	r1, #0
	ble.w	kL456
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL455:
	movw	r0, #1008
	cmp	r4, r0
	bne.w	kL457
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL457:
	cmp	r4, #9
	bne.w	kL460
	movs	r0, #1
	b.w	kL461
kL460:
	cmp	r4, #32
	bge.w	kL462
	movs	r0, #0
	b.w	kL463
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
	beq.w	kL458
	movs	r0, #1
	b.w	kL459
kL458:
	cmp	r4, #128
	bge.w	kL464
	movs	r0, #0
	b.w	kL465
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
	beq.w	kL466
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
	addw	r1, r9, #1060
	str	r0, [r1]
kL466:
	movw	r0, #1003
	cmp	r4, r0
	bne.w	kL467
	ldr	r1, [r9, #1056]
	cmp	r1, #0
	ble.w	kL468
	ldr	r1, [r9, #1056]
	subs	r0, r1, #1
	addw	r1, r9, #1056
	str	r0, [r1]
kL468:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	addw	r1, r9, #1060
	str	r0, [r1]
kL467:
	movw	r0, #1002
	cmp	r4, r0
	bne.w	kL469
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	tlen
	pop	{r1}
	cmp	r1, r0
	bge.w	kL470
	ldr	r1, [r9, #1056]
	adds	r0, r1, #1
	addw	r1, r9, #1056
	str	r0, [r1]
kL470:
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	addw	r1, r9, #1060
	str	r0, [r1]
kL469:
	movw	r0, #1000
	cmp	r4, r0
	bne.w	kL471
	ldr	r0, [r7, #24]
	push	{r0}
	bl	up
	add	sp, #4
kL471:
	movw	r0, #1001
	cmp	r4, r0
	bne.w	kL472
	ldr	r0, [r7, #24]
	push	{r0}
	bl	down
	add	sp, #4
kL472:
	movw	r0, #1004
	cmp	r4, r0
	bne.w	kL473
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lstart
	add	sp, #8
	addw	r1, r9, #1056
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1060
	str	r0, [r1]
kL473:
	movw	r0, #1005
	cmp	r4, r0
	bne.w	kL474
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	lend
	add	sp, #8
	addw	r1, r9, #1056
	str	r0, [r1]
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1056]
	push	{r0}
	bl	col_of
	add	sp, #8
	addw	r1, r9, #1060
	str	r0, [r1]
kL474:
	movw	r0, #1006
	cmp	r4, r0
	bne.w	kL475
	movw	r5, #1
kL476:
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	bge.w	kL477
kL597:
	ldr	r0, [r7, #24]
	push	{r0}
	bl	up
	add	sp, #4
	cmp	r0, #0
	beq.w	kL477
kL478:
	ldr	r1, [r9, #1064]
	cmp	r1, #0
	ble.w	kL479
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r1, [r9, #1064]
	subs	r0, r1, #1
	push	{r0}
	bl	lstart
	add	sp, #8
	addw	r1, r9, #1064
	str	r0, [r1]
kL479:
	adds	r5, r5, #1
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	blt.w	kL597
kL477:
kL475:
	movw	r0, #1007
	cmp	r4, r0
	bne.w	kL480
	movw	r5, #1
kL481:
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	bge.w	kL482
kL598:
	ldr	r0, [r7, #24]
	push	{r0}
	bl	down
	add	sp, #4
	cmp	r0, #0
	beq.w	kL482
kL483:
	ldr	r0, [r7, #24]
	push	{r0}
	bl	more_below
	add	sp, #4
	cmp	r0, #0
	beq.w	kL484
	ldr	r0, [r7, #24]
	push	{r0}
	ldr	r0, [r9, #1064]
	push	{r0}
	bl	lend
	add	sp, #8
	adds	r0, r0, #1
	addw	r1, r9, #1064
	str	r0, [r1]
kL484:
	adds	r5, r5, #1
	ldr	r0, [r9, #1076]
	cmp	r5, r0
	blt.w	kL598
kL482:
kL480:
	cmp	r4, #13
	bne.w	kL485
	movw	r0, #1
	addw	r1, r9, #1112
	str	r0, [r1]
	b.w	kL486
kL485:
	movw	r0, #0
	addw	r1, r9, #1112
	str	r0, [r1]
kL486:
	movw	r0, #1009
	cmp	r4, r0
	beq.w	kL487
	addw	r1, r9, #1116
	str	r4, [r1]
kL487:
	movw	r0, #0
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
	bne.w	kL488
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
kL488:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	movw	r2, #9864
	str	r0, [r9, r2]
	movw	r1, #0
	movt	r1, #16
	movw	r2, #9868
	str	r1, [r9, r2]
	addw	r1, r9, #8
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #20
	str	r0, [r1, #8]
	addw	r1, r9, #1132
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #1144
	str	r0, [r1, #8]
	addw	r1, r9, #2168
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #2180
	str	r0, [r1, #8]
	addw	r1, r9, #3204
	movw	r0, #1024
	str	r0, [r1, #4]
	addw	r0, r9, #3216
	str	r0, [r1, #8]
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
	movw	r0, #4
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
	movs	r0, #19
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #9856
	ldr	r1, [r9, r0]
	cmp	r1, #2
	bge.w	kL490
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
kL490:
	movw	r0, #1
	movw	r1, #9856
	ldr	r1, [r9, r1]
	cmp	r0, r1
	bhs.w	kL491
	movw	r1, #9860
	ldr	r1, [r9, r1]
	lsl	r0, r0, #2
	ldr	r2, [r0, r1]
	addw	r0, r9, #1132
	ldr	r3, [r0, #4]
	movw	r0, #0
kL492:
	cmp	r0, r3
	blo.w	kL493
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL494
	add	r0, #1
	mov	r2, r3
	b.w	kL498
kL493:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL494
	add	r0, #1
	b.w	kL492
kL494:
	mov	r1, r0
	addw	r3, r9, #1132
	ldr	r3, [r3, #8]
	movw	r0, #0
kL495:
	cmp	r0, r1
	bhs.w	kL496
kL599:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo.w	kL599
kL496:
	addw	r2, r9, #1132
	str	r0, [r2]
	b.w	kL497
kL491:
	movw	r0, #65535
	movt	r0, #65535
kL497:
	addw	r1, r9, #1108
	str	r0, [r1]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL501
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL503
kL502:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL499:
	cmp	r1, #0
	beq.w	kL500
kL600:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL600
kL500:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL501:
	movw	r0, #0
	addw	r1, r9, #1132
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movw	r0, #0
	addw	r1, r9, #1104
	str	r0, [r1]
	addw	r0, r9, #2168
	movw	r1, #0
	str	r1, [r0]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL504:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL505:
	cmp	r1, r2
	bhs.w	kL506
kL601:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL601
kL506:
	str	r0, [r7, #-8]
	addw	r0, r9, #1132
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
	bne.w	kL507
	movw	r0, #1
	cmp	r0, #3
	bhs.w	kL509
kL508:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r1, [r0, r1]
	cmp	r1, #0
	beq.w	kL510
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
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1108]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL498
kL511:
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
kL510:
	movw	r0, #0
	cmp	r0, #3
	bhs.w	kL509
kL512:
	ldr	r1, [r7, #-8]
	lsl	r0, r0, #2
	ldr	r0, [r0, r1]
	addw	r1, r9, #1104
	str	r0, [r1]
	b.w	kL513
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
	addw	r2, r9, #0
	str	r1, [r2]
	ldr	r1, [r9, #1104]
	movw	r0, #0
	movt	r0, #4
	adds	r1, r1, r0
	movw	r0, #0
	movt	r0, #1
	adds	r0, r1, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	movw	r2, #9864
	ldr	r2, [r9, r2]
	cmp	r1, r2
	bne.w	kL514
	addw	r1, r9, #4
	ldr	r1, [r1]
	movw	r2, #9864
	ldr	r2, [r9, r2]
	movw	r3, #9868
	ldr	r3, [r9, r3]
	adds	r2, r2, r3
	cmp	r1, r2
	bne.w	kL514
	push	{r0}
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
	cmp	r0, #0
	beq.w	kL515
	pop	{r1}
	adds	r0, r0, #7
	bic.w	r0, r0, #7
	adds	r2, r0, r1
	addw	r3, r9, #0
	str	r0, [r3]
	movw	r3, #9864
	str	r0, [r9, r3]
	movw	r3, #9868
	str	r1, [r9, r3]
	addw	r3, r9, #4
	str	r2, [r3]
	b.w	kL516
kL514:
	movw	r0, #2
	push	{r0}
	movw	r1, #9872
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #44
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
kL515:
	movw	r0, #2
	push	{r0}
	movw	r1, #9916
	adds	r0, r9, r1
	push	{r0}
	movw	r0, #43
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
kL516:
	ldr	r0, [r9, #0]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL517:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL518:
	cmp	r1, r2
	bhs.w	kL519
kL602:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL602
kL519:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-16]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL520:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL521:
	cmp	r1, r2
	bhs.w	kL522
kL603:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL603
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
	ble.w	kL526
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL503
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL503
kL525:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL523:
	cmp	r2, #0
	beq.w	kL524
kL604:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL604
kL524:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
	b.w	kL527
kL526:
	mov	r0, r2
kL527:
	addw	r1, r9, #1052
	str	r0, [r1]
	movw	r0, #4096
	ldr	r1, [r7, #-20]
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL531
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL503
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL503
kL530:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL528:
	cmp	r2, #0
	beq.w	kL529
kL605:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL605
kL529:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL531:
kL532:
	movw	r0, #0
	addw	r1, r9, #1044
	str	r0, [r1]
	ldr	r1, [r9, #1104]
	cmp	r1, #0
	ble.w	kL533
	addw	r0, r9, #1132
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
	mov	r10, r0
	cmp	r10, #0
	bge.w	kL534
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
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #1132
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r9, #1108]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r9, #1132
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL498
kL535:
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
kL534:
	ldr	r0, [r9, #0]
	str	r0, [r7, #-28]
	ldr	r0, [r9, #0]
	movw	r1, #512
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL503
kL536:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL537:
	cmp	r1, r2
	bhs.w	kL538
kL606:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL606
kL538:
	subw	r1, r7, #32
	str	r0, [r1]
kL539:
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1104]
	cmp	r1, r0
	bge.w	kL540
kL607:
	ldr	r1, [r9, #1104]
	ldr	r0, [r9, #1044]
	subs	r6, r1, r0
	movw	r0, #512
	cmp	r6, r0
	ble.w	kL541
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
	bhi.w	kL543
kL542:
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
	mov	r5, r0
	cmp	r5, #1
	blt.w	kL540
kL544:
	movw	r4, #0
kL545:
	cmp	r4, r5
	bge.w	kL539
	ldr	r0, [r9, #1044]
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs.w	kL548
kL547:
	mov	r2, r0
	mov	r0, r4
	movw	r1, #512
	cmp	r0, r1
	bhs.w	kL550
kL549:
	ldr	r1, [r7, #-32]
	ldrb	r0, [r0, r1]
	mov	r1, r2
	ldr	r2, [r7, #-16]
	ldr	r3, [r2, #8]
	strb	r0, [r3, r1]
	ldr	r1, [r9, #1044]
	adds	r0, r1, #1
	addw	r1, r9, #1044
	str	r0, [r1]
	adds	r4, r4, #1
	b.w	kL545
kL546:
	ldr	r1, [r9, #1044]
	ldr	r0, [r9, #1104]
	cmp	r1, r0
	blt.w	kL607
kL540:
	subw	r1, r7, #28
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r10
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
kL533:
	ldr	r0, [r9, #1052]
	addw	r1, r9, #1048
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1056
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1060
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1064
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1068
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1084
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1088
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1112
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1116
	str	r0, [r1]
	movw	r0, #1
	negs	r0, r0
	addw	r1, r9, #1096
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1124
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1100
	str	r0, [r1]
	movw	r0, #0
	addw	r1, r9, #1128
	str	r0, [r1]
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
	addw	r1, r9, #1076
	str	r0, [r1]
kL551:
	movw	r1, #1
	cmp	r1, #0
	ble.w	kL552
kL608:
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
	bne.w	kL552
kL553:
	movw	r1, #1
	cmp	r1, #0
	bgt.w	kL608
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
	movw	r0, #0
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
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	movw	r0, #0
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
kL503:
	movw	r0, #2
	push	{r0}
	movw	r1, #8384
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
