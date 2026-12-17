	.syntax unified
	.thumb
	.text
	.global	pick
pick:
	push	{r7, lr}
	ldr	r0, [r9, #8]
	mov	r1, r0
	ldr	r0, [r9, #12]
	cmp	r1, r0
	bge.w	kL1
	ldr	r0, [r9, #8]
	b.w	kL0
kL1:
	ldr	r0, [r9, #12]
kL0:
	pop	{r7, pc}
	.global	thrice
thrice:
	push	{r7, lr}
	mov	r7, sp
	ldr	r0, [r7, #8]
	mov	r1, r0
	ldr	r0, [r7, #8]
	adds	r0, r1, r0
	mov	r1, r0
	ldr	r0, [r7, #8]
	adds	r0, r1, r0
kL2:
	mov	sp, r7
	pop	{r7, pc}
	.global	scale
scale:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #8
	ldr	r0, [r7, #8]
	mov	r1, r0
	movw	r0, #3
	muls	r0, r1
	str	r0, [r7, #-4]
	subw	r0, r7, #8
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r7, #-8]
kL3:
	mov	sp, r7
	pop	{r7, pc}
	.global	moved
moved:
	push	{r7, lr}
	mov	r7, sp
	addw	r0, r9, #8
	push	{r0}
	ldr	r0, [r9, #12]
	mov	r1, r0
	movw	r0, #3
	muls	r0, r1
	pop	{r1}
	str	r0, [r1]
	ldr	r0, [r9, #8]
kL4:
	mov	sp, r7
	pop	{r7, pc}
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
	bne.w	kL5
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #16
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
kL5:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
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
	movw	r0, #2
	push	{r0}
	bl	thrice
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
	movw	r0, #2
	push	{r0}
	bl	scale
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
	bl	moved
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
kL6:
	mov	sp, r7
	pop	{r7, pc}
	.data
.Ldata:
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
