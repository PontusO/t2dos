	.syntax unified
	.thumb
	.text
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #8
	movt	r1, #0
	sub.w	sp, sp, r1
	subw	r0, r7, #4
	push	{r0}
	movw	r0, #2
	push	{r0}
	movw	r0, #3
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	movw	r0, #4
	pop	{r1}
	muls	r0, r1
	push	{r0}
	movw	r0, #7
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	str	r0, [r1]
	movw	r0, #59
	push	{r0}
	subw	r0, r7, #4
	ldr	r0, [r0]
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
	subw	r0, r7, #8
	push	{r0}
	movw	r0, #9
	push	{r0}
	movw	r0, #2
	pop	{r1}
	sdiv	r0, r1, r0
	push	{r0}
	movw	r0, #9
	push	{r0}
	movw	r0, #2
	pop	{r1}
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	subs	r0, r1, r0
	pop	{r1}
	str	r0, [r1]
	movw	r0, #63
	push	{r0}
	subw	r0, r7, #8
	ldr	r0, [r0]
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
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.data
.Ldata:
