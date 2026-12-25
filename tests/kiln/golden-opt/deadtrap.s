	.syntax unified
	.thumb
	.text
	.global	pick
pick:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL2
kL1:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL3:
	cmp	r1, r2
	bhs.w	kL4
	str	r3, [r1]
	add	r1, #4
	b.w	kL3
kL4:
	str	r0, [r7, #-12]
	movw	r0, #1
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL6
kL5:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r4, [r0]
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r4
kL0:
	mov	sp, r7
	pop	{r4, r7, pc}
kL6:
	push	{r0}
	addw	r0, r9, #32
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
kL2:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	.global	keep
keep:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL9
kL8:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL10:
	cmp	r1, r2
	bhs.w	kL11
	str	r3, [r1]
	add	r1, #4
	b.w	kL10
kL11:
	str	r0, [r7, #-12]
	ldr	r0, [r7, #12]
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL13
kL12:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r4, [r0]
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r4
kL7:
	mov	sp, r7
	pop	{r4, r7, pc}
kL13:
	push	{r0}
	addw	r0, r9, #32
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
kL9:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	.global	polar
polar:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r5, #0
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL16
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
	str	r0, [r7, #-16]
	movw	r0, #2
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL20
kL19:
	subw	r1, r7, #16
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r5, [r0]
	movw	r0, #3
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL20
kL21:
	subw	r1, r7, #16
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r4, [r0]
	subw	r1, r7, #12
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r1, r5
	adds	r0, r1, r4
kL14:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL20:
	push	{r0}
	addw	r0, r9, #32
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3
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
kL16:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	.global	share1
share1:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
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
	str	r3, [r1]
	add	r1, #4
	b.w	kL25
kL26:
	str	r0, [r7, #-12]
	movw	r0, #1
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL28
kL27:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [r7, #12]
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL28
kL29:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	pop	{r1}
	adds	r4, r1, r0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r4
kL22:
	mov	sp, r7
	pop	{r4, r7, pc}
kL28:
	push	{r0}
	addw	r0, r9, #32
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
kL24:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	.global	share2
share2:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL32
kL31:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL33:
	cmp	r1, r2
	bhs.w	kL34
	str	r3, [r1]
	add	r1, #4
	b.w	kL33
kL34:
	str	r0, [r7, #-12]
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL36
kL35:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #2
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL36
kL37:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	pop	{r1}
	adds	r4, r1, r0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r4
kL30:
	mov	sp, r7
	pop	{r4, r7, pc}
kL36:
	push	{r0}
	addw	r0, r9, #32
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3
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
kL32:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	.global	fall
fall:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #24
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL40
kL39:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL41:
	cmp	r1, r2
	bhs.w	kL42
	str	r3, [r1]
	add	r1, #4
	b.w	kL41
kL42:
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL40
kL43:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL44:
	cmp	r1, r2
	bhs.w	kL45
	str	r3, [r1]
	add	r1, #4
	b.w	kL44
kL45:
	str	r0, [r7, #-16]
	ldr	r0, [r7, #12]
	movw	r1, #5
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL47
kL46:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r4, [r0]
	mov	r0, r4
	push	{r0}
	movw	r0, #1
	movw	r1, #3
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL49
kL48:
	subw	r1, r7, #16
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r0, [r0]
	pop	{r1}
	adds	r4, r1, r0
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r4
kL38:
	mov	sp, r7
	pop	{r4, r7, pc}
kL47:
	push	{r0}
	addw	r0, r9, #32
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #5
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
kL49:
	push	{r0}
	addw	r0, r9, #32
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #3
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
kL40:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	.global	loader2
loader2:
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #16
	movw	r4, #0
	ldr	r0, [r9, #0]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	movw	r1, #16
	movt	r1, #0
	adds	r2, r0, r1
	addw	r3, r9, #4
	ldr	r3, [r3]
	cmp	r2, r3
	bhi.w	kL52
kL51:
	addw	r3, r9, #0
	str	r2, [r3]
	mov	r1, r0
	movw	r3, #0
kL53:
	cmp	r1, r2
	bhs.w	kL54
	str	r3, [r1]
	add	r1, #4
	b.w	kL53
kL54:
	str	r0, [r7, #-12]
	movw	r0, #1
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL56
kL55:
	subw	r1, r7, #12
	ldr	r1, [r1]
	lsl	r0, r0, #2
	adds	r0, r0, r1
	ldr	r4, [r0]
	movw	r0, #0
	movw	r1, #4
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL56
kL57:
	mov	r1, r0
	mov	r2, r4
	movw	r0, #7
	adds	r0, r2, r0
	subw	r2, r7, #12
	ldr	r2, [r2]
	lsl	r1, r1, #2
	adds	r2, r2, r1
	str	r0, [r2]
	subw	r1, r7, #8
	ldr	r1, [r1]
	addw	r2, r9, #0
	str	r1, [r2]
	mov	r0, r4
	addw	r1, r9, #8
	str	r0, [r1]
	mov	r0, r4
kL50:
	mov	sp, r7
	pop	{r4, r7, pc}
kL56:
	push	{r0}
	addw	r0, r9, #32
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
kL52:
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #0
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
	bne.w	kL58
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #12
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
kL58:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	movw	r0, #1
	addw	r1, r9, #8
	str	r0, [r1]
	movw	r0, #48
	push	{r0}
	bl	pick
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
	movw	r0, #48
	push	{r0}
	movw	r0, #1
	push	{r0}
	bl	keep
	add	sp, #4
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
	movw	r0, #48
	push	{r0}
	bl	polar
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
	movw	r0, #48
	push	{r0}
	movw	r0, #2
	push	{r0}
	bl	share1
	add	sp, #4
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
	movw	r0, #48
	push	{r0}
	bl	share2
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
	movw	r0, #48
	push	{r0}
	movw	r0, #1
	push	{r0}
	bl	fall
	add	sp, #4
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
	movw	r0, #48
	push	{r0}
	bl	loader2
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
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
kL59:
	mov	sp, r7
	pop	{r7, pc}
	.data
.Ldata:
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
