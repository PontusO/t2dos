	.syntax unified
	.thumb
	.text
	.global	fromlocal
fromlocal:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	str	r0, [r7, #-12]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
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
kL20:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL20
kL4:
	push	{r0}
	movs	r0, #9
	ldr	r1, [sp]
	str	r0, [r1, #0]
	ldr	r0, [sp]
	push	{r0}
	movs	r0, #3
	ldr	r1, [sp]
	str	r0, [r1, #4]
	movs	r0, #4
	ldr	r1, [sp]
	str	r0, [r1, #8]
	pop	{r0}
	pop	{r0}
	str	r0, [r7, #-8]
	ldr	r1, [r7, #-12]
	ldr	r0, [r7, #-8]
	addw	r0, r0, #4
	movs	r2, #8
kL5:
	ldr	r3, [r0]
	str	r3, [r1]
	add	r0, #4
	add	r1, #4
	subs	r2, #4
	bne	kL5
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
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
	bne	kL6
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
kL6:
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
	bhi	kL9
kL8:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL10:
	cmp	r1, r2
	bhs	kL11
kL21:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL21
kL11:
	push	{r0}
	bl	fromlocal
	ldr	r0, [sp]
	add	sp, #4
	str	r0, [r7, #-8]
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL9
kL12:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL13:
	cmp	r1, r2
	bhs	kL14
kL22:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL22
kL14:
	push	{r0}
	movs	r0, #7
	ldr	r1, [sp]
	str	r0, [r1, #0]
	ldr	r0, [sp]
	push	{r0}
	movs	r0, #8
	ldr	r1, [sp]
	str	r0, [r1, #4]
	movs	r0, #9
	ldr	r1, [sp]
	str	r0, [r1, #8]
	pop	{r0}
	pop	{r0}
	str	r0, [r7, #-12]
	ldr	r0, [r7, #-8]
	ldr	r1, [r0, #0]
	cmp	r1, #3
	bne	kL15
	movs	r0, #79
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL15:
	ldr	r0, [r7, #-8]
	ldr	r1, [r0, #4]
	cmp	r1, #4
	bne	kL16
	movs	r0, #75
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL16:
	ldr	r0, [r7, #-12]
	ldr	r1, [r0, #0]
	cmp	r1, #7
	bne	kL17
	movs	r0, #79
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL17:
	ldr	r0, [r7, #-12]
	ldr	r1, [r0, #4]
	cmp	r1, #8
	bne	kL18
	movs	r0, #75
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL18:
	ldr	r0, [r7, #-12]
	ldr	r1, [r0, #8]
	cmp	r1, #9
	bne	kL19
	movs	r0, #79
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL19:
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
kL7:
	mov	sp, r7
	pop	{r7, pc}
kL9:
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
