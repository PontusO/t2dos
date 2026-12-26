	.syntax unified
	.thumb
	.text
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	addw	r3, r9, #120
	str	r1, [r3]
	addw	r3, r9, #124
	str	r2, [r3]
	push	{r7, lr}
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
	bne.w	kL0
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #8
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
kL0:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL3
kL2:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL4:
	cmp	r1, r2
	bhs.w	kL5
kL49:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL49
kL5:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-8]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL8
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL3
kL9:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL6:
	cmp	r1, #0
	beq.w	kL7
kL50:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL50
kL7:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL8:
	movw	r0, #65
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-8]
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL11
kL10:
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
	ldr	r0, [r7, #-8]
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL11
kL12:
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
	ldr	r0, [r7, #-8]
	ldr	r1, [r0]
	adds	r0, r1, #48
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
	movw	r0, #1
	addw	r1, r9, #120
	ldr	r1, [r1]
	cmp	r0, r1
	bhs.w	kL13
	addw	r1, r9, #124
	ldr	r1, [r1]
	lsl	r0, r0, #2
	ldr	r2, [r0, r1]
	ldr	r0, [r7, #-8]
	ldr	r3, [r0, #4]
	movw	r0, #0
kL14:
	cmp	r0, r3
	blo.w	kL15
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL16
	add	r0, #1
	mov	r2, r3
	b.w	kL11
kL15:
	ldrb	r12, [r2, r0]
	cmp	r12, #0
	beq.w	kL16
	add	r0, #1
	b.w	kL14
kL16:
	mov	r1, r0
	ldr	r3, [r7, #-8]
	ldr	r3, [r3, #8]
	movw	r0, #0
kL17:
	cmp	r0, r1
	bhs.w	kL18
kL51:
	ldrb	r12, [r2, r0]
	strb	r12, [r3, r0]
	add	r0, #1
	cmp	r0, r1
	blo.w	kL51
kL18:
	ldr	r2, [r7, #-8]
	str	r0, [r2]
	b.w	kL19
kL13:
	movw	r0, #65535
	movt	r0, #65535
kL19:
	movw	r0, #1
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
	bhi.w	kL11
kL20:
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
	movw	r0, #64
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL24
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL3
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL3
kL23:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL21:
	cmp	r2, #0
	beq.w	kL22
kL52:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL52
kL22:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL24:
kL25:
	movw	r0, #64
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	ble.w	kL29
	push	{r0, r1}
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	push	{r2, r3}
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL3
	addw	r3, r9, #0
	ldr	r3, [r3]
	cmp	r1, r3
	blo.w	kL3
kL28:
	addw	r3, r9, #4
	str	r1, [r3]
	pop	{r2, r3}
kL26:
	cmp	r2, #0
	beq.w	kL27
kL53:
	ldrb	r0, [r3]
	strb	r0, [r1]
	add	r3, #1
	add	r1, #1
	sub	r2, #1
	cmp	r2, #0
	bne.w	kL53
kL27:
	addw	r2, r9, #4
	ldr	r2, [r2]
	pop	{r0, r1}
	str	r2, [r1, #8]
	str	r0, [r1]
	str	r0, [r1, #4]
kL29:
kL30:
	ldr	r1, [r7, #-8]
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
	blo.w	kL3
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
kL54:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL54
kL32:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL33:
	movw	r0, #66
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r7, #-8]
	movw	r1, #0
	str	r1, [r0]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL37
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	addw	r1, r9, #4
	ldr	r2, [r1]
	subs	r2, r2, r0
	addw	r1, r9, #0
	ldr	r1, [r1]
	cmp	r2, r1
	blo.w	kL3
kL38:
	addw	r1, r9, #4
	str	r2, [r1]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL35:
	cmp	r1, #0
	beq.w	kL36
kL55:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne.w	kL55
kL36:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL37:
	movw	r0, #67
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-8]
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL11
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
	ldr	r1, [r7, #-8]
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	addw	r1, r9, #4
	ldr	r1, [r1]
	subs	r1, r1, r0
	ldr	r0, [r9, #0]
	cmp	r1, r0
	blo.w	kL3
kL40:
	str	r1, [r9, #4]
	push	{r1, r3}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL3
kL44:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL45:
	cmp	r1, r2
	bhs.w	kL46
kL56:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo.w	kL56
kL46:
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL41:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs.w	kL42
kL57:
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	ldr	r2, [sp]
	cmp	r1, r2
	blo.w	kL57
kL42:
	add	sp, #12
	str	r0, [r7, #-12]
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-12]
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL11
kL47:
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
	ldr	r0, [r7, #-8]
	str	r0, [r7, #-16]
	movw	r0, #1
	push	{r0}
	ldr	r0, [r7, #-16]
	ldr	r0, [r0, #8]
	push	{r0}
	movw	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL11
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
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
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
kL1:
	mov	sp, r7
	pop	{r7, pc}
kL11:
	push	{r0}
	addw	r0, r9, #71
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
kL3:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #8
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
	.byte	0
	.byte	0, 0, 0, 0, 0, 0, 0, 0
