	.syntax unified
	.thumb
	.text
	.global	count
count:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #0
	pop	{r1}
	str	r0, [r1]
kL1:
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0]
	pop	{r1}
	cmp	r1, r0
	ite	lt
	movlt	r0, #1
	movge	r0, #0
	cmp	r0, #0
	beq.w	kL2
	subw	r0, r7, #8
	ldr	r0, [r0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	blo.w	kL3
	b.w	kL4
kL3:
	ldr	r3, [r1, #8]
	adds	r0, r0, r3
	ldrb	r0, [r0]
	push	{r0}
	movw	r0, #32
	pop	{r1}
	cmp	r1, r0
	ite	ge
	movge	r0, #1
	movlt	r0, #0
	cmp	r0, #0
	beq.w	kL5
	subw	r0, r7, #4
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
kL5:
	subw	r0, r7, #8
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	b.w	kL1
kL2:
	subw	r0, r7, #4
	ldr	r0, [r0]
	b.w	kL0
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL4:
	push	{r0}
	addw	r0, r9, #28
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
	.global	shout
shout:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL9
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	push	{r0}
	addw	r1, r9, #0
	ldr	r2, [r1]
	adds	r2, r2, r0
	addw	r1, r9, #4
	ldr	r1, [r1]
	cmp	r2, r1
	bls.w	kL10
	b.w	kL11
kL10:
	addw	r1, r9, #0
	str	r2, [r1]
	subs	r0, r2, r0
	pop	{r1}
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL7:
	cmp	r1, #0
	beq.w	kL8
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL7
kL8:
	pop	{r0, r2}
	str	r0, [r2, #8]
kL9:
	addw	r0, r7, #8
	ldr	r0, [r0]
	addw	r1, r7, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	movw	r0, #0
	b.w	kL6
kL6:
	mov	sp, r7
	pop	{r7, pc}
kL11:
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
	.global	echo
echo:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #1
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	addw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0]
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
	movw	r0, #0
	b.w	kL12
kL12:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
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
	bne.w	kL13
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
kL13:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #272
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL15
	b.w	kL16
kL15:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL17:
	cmp	r1, r2
	bhs.w	kL18
	str	r3, [r1]
	add	r1, #4
	b.w	kL17
kL18:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	subw	r1, r7, #8
	str	r0, [r1]
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL21
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	push	{r0}
	addw	r1, r9, #0
	ldr	r2, [r1]
	adds	r2, r2, r0
	addw	r1, r9, #4
	ldr	r1, [r1]
	cmp	r2, r1
	bls.w	kL22
	b.w	kL16
kL22:
	addw	r1, r9, #0
	str	r2, [r1]
	subs	r0, r2, r0
	pop	{r1}
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL19:
	cmp	r1, #0
	beq.w	kL20
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL19
kL20:
	pop	{r0, r2}
	str	r0, [r2, #8]
kL21:
	movw	r0, #107
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL25
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	push	{r0}
	addw	r1, r9, #0
	ldr	r2, [r1]
	adds	r2, r2, r0
	addw	r1, r9, #4
	ldr	r1, [r1]
	cmp	r2, r1
	bls.w	kL26
	b.w	kL16
kL26:
	addw	r1, r9, #0
	str	r2, [r1]
	subs	r0, r2, r0
	pop	{r1}
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL23:
	cmp	r1, #0
	beq.w	kL24
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL23
kL24:
	pop	{r0, r2}
	str	r0, [r2, #8]
kL25:
	movw	r0, #105
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL29
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	push	{r0}
	addw	r1, r9, #0
	ldr	r2, [r1]
	adds	r2, r2, r0
	addw	r1, r9, #4
	ldr	r1, [r1]
	cmp	r2, r1
	bls.w	kL30
	b.w	kL16
kL30:
	addw	r1, r9, #0
	str	r2, [r1]
	subs	r0, r2, r0
	pop	{r1}
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL27:
	cmp	r1, #0
	beq.w	kL28
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL27
kL28:
	pop	{r0, r2}
	str	r0, [r2, #8]
kL29:
	movw	r0, #108
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo.w	kL33
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	push	{r0}
	addw	r1, r9, #0
	ldr	r2, [r1]
	adds	r2, r2, r0
	addw	r1, r9, #4
	ldr	r1, [r1]
	cmp	r2, r1
	bls.w	kL34
	b.w	kL16
kL34:
	addw	r1, r9, #0
	str	r2, [r1]
	subs	r0, r2, r0
	pop	{r1}
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL31:
	cmp	r1, #0
	beq.w	kL32
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	b.w	kL31
kL32:
	pop	{r0, r2}
	str	r0, [r2, #8]
kL33:
	movw	r0, #110
	subw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	adds	r3, r3, r2
	strb	r0, [r3]
	add	r2, #1
	str	r2, [r1]
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #32
	push	{r0}
	bl	shout
	add	sp, #8
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	echo
	add	sp, #4
	subw	r0, r7, #12
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
	push	{r0}
	bl	count
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	movw	r0, #48
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	pop	{r1}
	adds	r0, r1, r0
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
kL14:
	mov	sp, r7
	pop	{r7, pc}
kL16:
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
