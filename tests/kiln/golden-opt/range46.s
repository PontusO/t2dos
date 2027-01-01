	.syntax unified
	.thumb
	.text
	.global	main
main:
	push	{r4, r5, r6, r7, lr}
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
	bne	kL0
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
kL0:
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
	bhi	kL3
kL2:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL4:
	cmp	r1, r2
	bhs	kL5
kL18:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL18
kL5:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	movs	r1, #2
	str	r1, [r0]
	push	{r0}
	addw	r1, r9, #119
	adds	r2, r1, #2
	ldr	r0, [sp]
	add	r0, #12
kL6:
	cmp	r1, r2
	bhs	kL7
kL19:
	ldrb	r3, [r1]
	strb	r3, [r0]
	add	r1, #1
	add	r0, #1
	cmp	r1, r2
	blo	kL19
kL7:
	pop	{r0}
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL3
kL8:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL9:
	cmp	r1, r2
	bhs	kL10
kL20:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL20
kL10:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL3
kL11:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL12:
	cmp	r1, r2
	bhs	kL13
kL21:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL21
kL13:
	ldr	r1, [sp]
	str	r0, [r1]
	pop	{r0}
	push	{r0}
	ldr	r0, [r7, #-8]
	ldr	r1, [sp]
	str	r0, [r1, #0]
	pop	{r0}
	subw	r1, r7, #12
	str	r0, [r1]
	ldr	r0, [r7, #-12]
	ldr	r0, [r0]
	ldr	r6, [r0]
	movs	r4, #0
	movs	r5, #0
kL14:
	cmp	r4, r6
	bge	kL15
kL22:
	mov	r0, r5
	push	{r0}
	ldr	r1, [r7, #-12]
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r4, r2
	bhs	kLr0
kL16:
	ldr	r3, [r1, #8]
	ldrb	r0, [r4, r3]
	pop	{r1}
	adds	r5, r1, r0
	adds	r4, r4, #1
	cmp	r4, r6
	blt	kL22
kL15:
	adds	r0, r4, r5
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
kL1:
	mov	sp, r7
	pop	{r4, r5, r6, r7, pc}
kL17:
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
kLr0:
	mov	r0, r4
	b	kL17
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
	.byte	65, 66, 0
