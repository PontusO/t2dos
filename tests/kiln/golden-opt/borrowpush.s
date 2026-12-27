	.syntax unified
	.thumb
	.text
	.global	fill
fill:
	push	{r4, r5, r7, lr}
	mov	r7, sp
	ldr	r5, [r7, #16]
	movs	r4, #0
kL1:
	cmp	r4, r5
	bge	kL2
kL25:
	addw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL5
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL7
kL6:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL3:
	cmp	r1, #0
	beq	kL4
kL24:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL24
kL4:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL5:
	movs	r0, #65
	addw	r1, r7, #20
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	adds	r4, r4, #1
	cmp	r4, r5
	blt	kL25
kL2:
	movs	r0, #0
kL0:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL7:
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
	push	{r4, r5, r7, lr}
	mov	r7, sp
	sub	sp, #24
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
	bne	kL8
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
kL8:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL11
kL10:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL12:
	cmp	r1, r2
	bhs	kL13
kL26:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL26
kL13:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-12]
	ldr	r0, [r7, #-8]
	push	{r0}
	movw	r0, #600
	push	{r0}
	bl	fill
	add	sp, #8
	subw	r1, r7, #12
	ldr	r1, [r1]
	str	r1, [r9, #0]
	ldr	r0, [r9, #0]
	movw	r1, #40000
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL11
kL14:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL15:
	cmp	r1, r2
	bhs	kL16
kL27:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL27
kL16:
	str	r0, [r7, #-16]
	movs	r4, #0
	ldr	r1, [r7, #-16]
	adds	r5, r4, r1
kL17:
	movw	r0, #40000
	cmp	r4, r0
	bge	kL18
kL28:
	movw	r1, #40000
	cmp	r4, r1
	bhs	kLr0
kL19:
	movs	r0, #90
	strb	r0, [r5]
	adds	r4, r4, #1
	adds	r5, r5, #1
	movw	r0, #40000
	cmp	r4, r0
	blt	kL28
kL18:
	movs	r0, #0
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL22
kL21:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movw	r0, #599
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL22
kL23:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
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
kL9:
	mov	sp, r7
	pop	{r4, r5, r7, pc}
kL20:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movw	r0, #40000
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
kL22:
	push	{r0}
	addw	r0, r9, #28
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
kL11:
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
kLr0:
	mov	r0, r4
	b	kL20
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
# KOPTFIRE 19 main junk stride 1 step 1
