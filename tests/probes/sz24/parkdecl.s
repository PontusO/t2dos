	.syntax unified
	.thumb
	.text
	.global	rawpark
rawpark:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #24
	movt	r1, #0
	sub.w	sp, sp, r1
	addw	r0, r7, #8
	ldr	r0, [r0]
	subw	r1, r7, #4
	str	r0, [r1]
	movs	r0, #0
	mov	sp, r7
	pop	{r7, pc}
	.global	headpark
headpark:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #32
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	subw	r1, r7, #4
	str	r0, [r1]
	bl	other
	mov	sp, r7
	pop	{r7, pc}
	.global	foldpark
foldpark:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #16
	movt	r1, #0
	sub.w	sp, sp, r1
	ldr	r0, [r7, #8]
	str	r0, [r7, #-4]
	cmp	r0, #0
	bne.w	kL0
	pop	{r4, pc}
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.global	nopark
nopark:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #600
	movt	r1, #0
	sub.w	sp, sp, r1
	movs	r0, #2
	mov	sp, r7
	pop	{r7, pc}
	.global	trimmed
trimmed:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #12
	movs	r0, #3
	mov	sp, r7
	pop	{r7, pc}
