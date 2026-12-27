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
kL35:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL35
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
kL36:
	ldrb	r3, [r1]
	strb	r3, [r0]
	add	r1, #1
	add	r0, #1
	cmp	r1, r2
	blo	kL36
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
	.global	lent
lent:
	push	{r7, lr}
	mov	r7, sp
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi	kL10
kL9:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
kL8:
	mov	sp, r7
	pop	{r7, pc}
kL10:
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
	.global	held
held:
	push	{r7, lr}
	mov	r7, sp
	movs	r0, #1
	push	{r0}
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0, #8]
	push	{r0}
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
	ldr	r0, [r0]
	push	{r0}
	ldr	r0, [sp, #0]
	addw	r1, r7, #8
	ldr	r1, [r1]
	addw	r1, r1, #4
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi	kL13
kL12:
	mov	r2, sp
	movs	r1, #3
	movs	r0, #35
	bl	kLsys
	add	sp, #12
	ldr	r0, [r7, #8]
	addw	r0, r0, #4
	ldr	r0, [r0]
kL11:
	mov	sp, r7
	pop	{r7, pc}
kL13:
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
	bne	kL14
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
kL14:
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
	bhi	kL17
kL16:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL18:
	cmp	r1, r2
	bhs	kL19
kL37:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL37
kL19:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL17
kL20:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL21:
	cmp	r1, r2
	bhs	kL22
kL38:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL38
kL22:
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
	bhi	kL17
kL23:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL24:
	cmp	r1, r2
	bhs	kL25
kL39:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL39
kL25:
	push	{r0}
	bl	freshb
	ldr	r0, [sp]
	ldr	r1, [sp, #4]
	str	r0, [r1, #4]
	add	sp, #4
	pop	{r0}
	str	r0, [r7, #-8]
	push	{r0}
	bl	lent
	add	sp, #4
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL17
kL26:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL27:
	cmp	r1, r2
	bhs	kL28
kL40:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL40
kL28:
	push	{r0}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL17
kL29:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL30:
	cmp	r1, r2
	bhs	kL31
kL41:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL41
kL31:
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	push	{r0}
	movs	r0, #2
	ldr	r1, [sp]
	str	r0, [r1, #0]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL17
kL32:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL33:
	cmp	r1, r2
	bhs	kL34
kL42:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL42
kL34:
	push	{r0}
	bl	freshb
	ldr	r0, [sp]
	ldr	r1, [sp, #4]
	str	r0, [r1, #4]
	add	sp, #4
	pop	{r0}
	str	r0, [r7, #-12]
	push	{r0}
	bl	held
	add	sp, #4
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
kL15:
	mov	sp, r7
	pop	{r7, pc}
kL17:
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
