	.syntax unified
	.thumb
	.text
	.global	idx
idx:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #2
	b.w	kL0
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.global	pick
pick:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	subw	r1, r7, #12
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #32
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL2
	b.w	kL3
kL2:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL4:
	cmp	r1, r2
	bhs.w	kL5
	str	r3, [r1]
	add	r1, #4
	b.w	kL4
kL5:
	subw	r1, r7, #8
	str	r0, [r1]
	movw	r0, #0
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL6
	b.w	kL7
kL6:
	subw	r1, r7, #8
	ldr	r1, [r1]
	movw	r2, #8
	movt	r2, #0
	muls	r0, r2
	adds	r1, r1, r0
	push	{r1}
	movw	r0, #1
	pop	{r1}
	str	r0, [r1, #0]
	movw	r0, #0
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL8
	b.w	kL7
kL8:
	subw	r1, r7, #8
	ldr	r1, [r1]
	movw	r2, #8
	movt	r2, #0
	muls	r0, r2
	adds	r1, r1, r0
	addw	r1, r1, #4
	push	{r1}
	movw	r0, #2
	pop	{r1}
	str	r0, [r1, #0]
	movw	r0, #2
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL9
	b.w	kL7
kL9:
	subw	r1, r7, #8
	ldr	r1, [r1]
	movw	r2, #8
	movt	r2, #0
	muls	r0, r2
	adds	r1, r1, r0
	push	{r1}
	movw	r0, #5
	pop	{r1}
	str	r0, [r1, #0]
	movw	r0, #2
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL10
	b.w	kL7
kL10:
	subw	r1, r7, #8
	ldr	r1, [r1]
	movw	r2, #8
	movt	r2, #0
	muls	r0, r2
	adds	r1, r1, r0
	addw	r1, r1, #4
	push	{r1}
	movw	r0, #7
	pop	{r1}
	str	r0, [r1, #0]
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	idx
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	blo.w	kL11
	b.w	kL7
kL11:
	subw	r1, r7, #8
	ldr	r1, [r1]
	movw	r2, #8
	movt	r2, #0
	muls	r0, r2
	adds	r1, r1, r0
	mov	r0, r1
	pop	{r1}
	movw	r2, #8
	movt	r2, #0
kL12:
	ldr	r3, [r0]
	str	r3, [r1]
	add	r0, #4
	add	r1, #4
	subs	r2, #4
	bne.w	kL12
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	b.w	kL1
	subw	r1, r7, #4
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
kL1:
	mov	sp, r7
	pop	{r7, pc}
kL7:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #4
	movt	r0, #0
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
	.global	mk
mk:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	subw	r0, r7, #4
	ldr	r0, [r0]
	push	{r0}
	addw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r1, [sp]
	str	r0, [r1, #0]
	addw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	adds	r0, r1, r0
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	b.w	kL13
kL13:
	mov	sp, r7
	pop	{r7, pc}
	.global	id
id:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	b.w	kL14
kL14:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #24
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
	bne.w	kL15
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
kL15:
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
	movw	r1, #8
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL17
	b.w	kL18
kL17:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL19:
	cmp	r1, r2
	bhs.w	kL20
	str	r3, [r1]
	add	r1, #4
	b.w	kL19
kL20:
	push	{r0}
	bl	pick
	ldr	r0, [sp]
	add	sp, #4
	subw	r1, r7, #8
	str	r0, [r1]
	movw	r0, #1
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #8
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL21
	b.w	kL18
kL21:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL22:
	cmp	r1, r2
	bhs.w	kL23
	str	r3, [r1]
	add	r1, #4
	b.w	kL22
kL23:
	push	{r0}
	bl	mk
	ldr	r0, [sp]
	add	sp, #8
	subw	r1, r7, #12
	str	r0, [r1]
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #0
	ldr	r0, [r0]
	movw	r1, #8
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bls.w	kL24
	b.w	kL18
kL24:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL25:
	cmp	r1, r2
	bhs.w	kL26
	str	r3, [r1]
	add	r1, #4
	b.w	kL25
kL26:
	push	{r0}
	bl	mk
	ldr	r0, [sp]
	add	sp, #8
	subw	r1, r7, #16
	str	r0, [r1]
	subw	r0, r7, #20
	push	{r0}
	subw	r0, r7, #12
	ldr	r0, [r0]
	push	{r0}
	bl	id
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #24
	push	{r0}
	subw	r0, r7, #16
	ldr	r0, [r0]
	push	{r0}
	bl	id
	add	sp, #4
	pop	{r1}
	str	r0, [r1]
	subw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0, #0]
	push	{r0}
	movw	r0, #5
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL27
	movw	r0, #79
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
kL27:
	subw	r0, r7, #8
	ldr	r0, [r0]
	ldr	r0, [r0, #4]
	push	{r0}
	movw	r0, #7
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL28
	movw	r0, #75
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
kL28:
	subw	r0, r7, #20
	ldr	r0, [r0]
	ldr	r0, [r0, #4]
	push	{r0}
	movw	r0, #2
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	bne.w	kL29
	movs	r0, #0
	b.w	kL30
kL29:
	subw	r0, r7, #24
	ldr	r0, [r0]
	ldr	r0, [r0, #4]
	push	{r0}
	movw	r0, #3
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	ite	ne
	movne	r0, #1
	moveq	r0, #0
kL30:
	cmp	r0, #0
	beq.w	kL31
	movw	r0, #79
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
kL31:
	subw	r0, r7, #12
	ldr	r0, [r0]
	ldr	r0, [r0, #0]
	push	{r0}
	movw	r0, #1
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL32
	movw	r0, #75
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
kL32:
	subw	r0, r7, #16
	ldr	r0, [r0]
	ldr	r0, [r0, #4]
	push	{r0}
	movw	r0, #3
	pop	{r1}
	cmp	r1, r0
	ite	eq
	moveq	r0, #1
	movne	r0, #0
	cmp	r0, #0
	beq.w	kL33
	movw	r0, #79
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
kL33:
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
kL16:
	mov	sp, r7
	pop	{r7, pc}
kL18:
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
