	.syntax unified
	.thumb
	.text
	.global	lit
lit:
	push	{r4, r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r4, [r7, #16]
	ldr	r0, [r7, #12]
	str	r0, [r7, #-4]
	push	{r0}
	ldr	r1, [sp]
	str	r4, [r1, #0]
	adds	r0, r4, #90
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
kL0:
	mov	sp, r7
	pop	{r4, r7, pc}
	.global	factory
factory:
	push	{r4, r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r4, [r7, #16]
	ldr	r0, [r7, #12]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL3
kL2:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL4:
	cmp	r1, r2
	bhs	kL5
kL25:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL25
kL5:
	push	{r0}
	movs	r0, #0
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movs	r0, #0
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	str	r0, [r7, #-8]
	ldr	r1, [r7, #-8]
	str	r4, [r1, #0]
	mov	r1, r4
	movs	r0, #2
	muls	r0, r1
	ldr	r1, [r7, #-8]
	str	r0, [r1, #4]
	ldr	r1, [r7, #-12]
	ldr	r0, [r7, #-8]
	movs	r2, #8
kL6:
	ldr	r3, [r0]
	str	r3, [r1]
	add	r0, #4
	add	r1, #4
	subs	r2, #4
	bne	kL6
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
kL1:
	mov	sp, r7
	pop	{r4, r7, pc}
kL3:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #8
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
	sub	sp, #16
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
	bne	kL7
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #8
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
kL7:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	movs	r0, #5
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL10
kL9:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL11:
	cmp	r1, r2
	bhs	kL12
kL26:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL26
kL12:
	push	{r0}
	bl	lit
	ldr	r0, [sp]
	add	sp, #8
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL10
kL13:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL14:
	cmp	r1, r2
	bhs	kL15
kL27:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL27
kL15:
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [sp, #4]
	push	{r0}
	bl	lit
	add	sp, #8
	movs	r1, #60
	adds	r0, r1, #8
	ldr	r1, [sp]
	str	r0, [r1, #8]
	pop	{r0}
	str	r0, [r7, #-12]
	movs	r0, #3
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL10
kL16:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL17:
	cmp	r1, r2
	bhs	kL18
kL28:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL28
kL18:
	push	{r0}
	bl	factory
	ldr	r0, [sp]
	add	sp, #8
	str	r0, [r7, #-16]
	ldr	r0, [r7, #-12]
	ldr	r1, [r0, #4]
	cmp	r1, #91
	bne	kL19
	movs	r0, #79
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL19:
	ldr	r0, [r7, #-12]
	ldr	r1, [r0, #8]
	cmp	r1, #68
	bne	kL20
	movs	r0, #75
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL20:
	ldr	r0, [r7, #-16]
	ldr	r1, [r0, #0]
	cmp	r1, #3
	bne	kL21
	movs	r0, #79
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL21:
	ldr	r0, [r7, #-16]
	ldr	r1, [r0, #4]
	cmp	r1, #6
	bne	kL22
	movs	r0, #75
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL22:
	ldr	r0, [r7, #-8]
	ldr	r1, [r0, #4]
	cmp	r1, #95
	bne	kL23
	movs	r0, #79
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL23:
	ldr	r0, [r7, #-8]
	ldr	r1, [r0, #0]
	cmp	r1, #5
	bne	kL24
	movs	r0, #75
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL24:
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
kL8:
	mov	sp, r7
	pop	{r7, pc}
kL10:
	movs	r0, #2
	push	{r0}
	addw	r0, r9, #8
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
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
