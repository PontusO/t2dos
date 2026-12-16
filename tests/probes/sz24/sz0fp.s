	.syntax unified
	.thumb
	.text
	.global	main
main:
	ldr	r1, [sp, #4]
	ldr	r2, [sp]
	addw	r3, r9, #1044
	str	r1, [r3]
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #16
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
	movw	r0, #0
	mov	sp, r7
	pop	{r7, pc}
	.global	pair
pair:
	push	{r7, lr}
	mov	r7, sp
	movs	r0, #7
	cmp	r0, #3
	bgt.w	kL0
	movs	r0, #1
	mov	sp, r7
	pop	{r7, pc}
kL0:
	movs	r0, #0
	mov	sp, r7
	pop	{r7, pc}
helper:
	push	{r4, lr}
	movs	r0, #1
	pop	{r4, pc}
	.data
.Ldata:
	.byte	112, 0
