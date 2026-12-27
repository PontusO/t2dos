	.syntax unified
	.thumb
	.text
	.global	fact
fact:
	push	{r7, lr}
	mov	r7, sp
	ldr	r1, [r7, #8]
	cmp	r1, #2
	bge	kL1
	movs	r0, #1
	b	kL0
kL1:
	ldr	r0, [r7, #8]
	push	{r0}
	ldr	r1, [r7, #8]
	subs	r0, r1, #1
	push	{r0}
	bl	fact
	add	sp, #4
	pop	{r1}
	muls	r0, r1
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
	push	{r4, r5, r6, r7, r10, lr}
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
	bne	kL2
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
kL2:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	movs	r0, #6
	push	{r0}
	bl	fact
	add	sp, #4
	mov	r10, r0
	movs	r6, #0
	movs	r4, #100
kL4:
	cmp	r4, #1
	blt	kL5
kL10:
	mov	r1, r10
	mov	r0, r4
	sdiv	r0, r1, r0
	mov	r5, r0
	cmp	r5, #0
	ble	kL6
	movs	r6, #1
kL6:
	cmp	r6, #1
	bne	kL7
	movs	r0, #1
	b	kL8
kL7:
	cmp	r4, #1
	ite	eq
	moveq	r0, #1
	movne	r0, #0
kL8:
	cmp	r0, #0
	beq	kL9
	movs	r3, #48
	mov	r1, r5
	movs	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	adds	r0, r3, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL9:
	mov	r1, r4
	movs	r0, #10
	sdiv	r0, r1, r0
	mov	r4, r0
	cmp	r4, #1
	bge	kL10
kL5:
	movs	r0, #0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL3:
	mov	sp, r7
	pop	{r4, r5, r6, r7, r10, pc}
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
