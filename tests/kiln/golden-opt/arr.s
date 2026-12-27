	.syntax unified
	.thumb
	.text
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
kL27:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL27
kL5:
	str	r0, [r7, #-8]
	movs	r0, #0
	cmp	r0, #8
	bhs	kL7
kL6:
	mov	r1, r0
	movs	r0, #107
	ldr	r2, [r7, #-8]
	strb	r0, [r2, r1]
	movs	r0, #1
	cmp	r0, #8
	bhs	kL7
kL8:
	mov	r1, r0
	movs	r0, #101
	ldr	r2, [r7, #-8]
	strb	r0, [r2, r1]
	movs	r0, #2
	cmp	r0, #8
	bhs	kL7
kL9:
	mov	r1, r0
	movs	r0, #108
	ldr	r2, [r7, #-8]
	strb	r0, [r2, r1]
	movs	r0, #3
	cmp	r0, #8
	bhs	kL7
kL10:
	mov	r1, r0
	movs	r0, #110
	ldr	r2, [r7, #-8]
	strb	r0, [r2, r1]
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-8]
	push	{r0}
	movs	r0, #4
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #8
	bhi	kL12
kL11:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #1
	push	{r0}
	addw	r0, r9, #119
	push	{r0}
	movs	r0, #1
	push	{r0}
	ldr	r0, [sp, #0]
	cmp	r0, #1
	bhi	kL14
kL13:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	movs	r0, #7
	cmp	r0, #8
	bhs	kL7
kL15:
	mov	r1, r0
	movs	r0, #65
	ldr	r2, [r7, #-8]
	strb	r0, [r2, r1]
	movs	r0, #7
	cmp	r0, #8
	bhs	kL7
kL16:
	ldr	r1, [r7, #-8]
	ldrb	r0, [r0, r1]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL3
kL17:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL18:
	cmp	r1, r2
	bhs	kL19
kL28:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL28
kL19:
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL3
kL20:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL21:
	cmp	r1, r2
	bhs	kL22
kL29:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL29
kL22:
	str	r0, [r7, #-16]
	movs	r0, #1
	cmp	r0, #4
	bhs	kL24
kL23:
	mov	r1, r0
	movs	r0, #7
	ldr	r2, [r7, #-16]
	lsl	r1, r1, #2
	str	r0, [r2, r1]
	movs	r2, #48
	movs	r0, #1
	cmp	r0, #4
	bhs	kL24
kL25:
	ldr	r1, [r7, #-16]
	lsl	r0, r0, #2
	ldr	r0, [r0, r1]
	adds	r0, r2, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #8
	cmp	r0, #8
	bhs	kL7
kL26:
	ldr	r1, [r7, #-8]
	ldrb	r0, [r0, r1]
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
	movs	r0, #8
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
kL24:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #4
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
kL12:
	push	{r0}
	addw	r0, r9, #71
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #8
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
kL14:
	push	{r0}
	addw	r0, r9, #71
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #1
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
	.byte	32, 0
