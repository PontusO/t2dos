	.syntax unified
	.thumb
	.text
	.global	freshb
freshb:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL2
kL1:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL3:
	cmp	r1, r2
	bhs	kL4
kL27:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL27
kL4:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	movs	r1, #3
	str	r1, [r0]
	push	{r0}
	addw	r1, r9, #119
	adds	r2, r1, #3
	ldr	r0, [sp]
	add	r0, #12
kL5:
	cmp	r1, r2
	bhs	kL6
kL28:
	ldrb	r3, [r1]
	strb	r3, [r0]
	add	r1, #1
	add	r0, #1
	cmp	r1, r2
	blo	kL28
kL6:
	pop	{r0}
	subw	r1, r7, #4
	ldr	r1, [r1]
	movs	r2, #12
kL7:
	ldr	r3, [r0]
	str	r3, [r1]
	add	r0, #4
	add	r1, #4
	subs	r2, #4
	bne	kL7
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL2:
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
	.global	heldqm
heldqm:
	push	{r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #8]
kL8:
	mov	sp, r7
	pop	{r7, pc}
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
	bne	kL9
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
kL9:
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
	bhi	kL12
kL11:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL13:
	cmp	r1, r2
	bhs	kL14
kL29:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL29
kL14:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL12
kL15:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL16:
	cmp	r1, r2
	bhs	kL17
kL30:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL30
kL17:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	push	{r0}
	movs	r0, #1
	ldr	r1, [sp]
	str	r0, [r1, #0]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL12
kL18:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL19:
	cmp	r1, r2
	bhs	kL20
kL31:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL31
kL20:
	push	{r0}
	bl	freshb
	ldr	r0, [sp]
	ldr	r1, [sp, #4]
	str	r0, [r1, #4]
	add	sp, #4
	pop	{r0}
	str	r0, [r7, #-8]
	push	{r0}
	bl	heldqm
	add	sp, #4
	str	r0, [r7, #-12]
	ldr	r1, [r7, #-12]
	addw	r1, r1, #4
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
	blo	kL12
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
kL32:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL32
kL22:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL23:
	movs	r0, #65
	ldr	r1, [r7, #-12]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #-12]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	movs	r0, #4
	push	{r0}
	ldr	r0, [sp, #0]
	ldr	r1, [r7, #-12]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi	kL26
kL25:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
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
kL10:
	mov	sp, r7
	pop	{r7, pc}
kL26:
	push	{r0}
	addw	r0, r9, #71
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
kL12:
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
	.byte	104, 101, 121, 0
