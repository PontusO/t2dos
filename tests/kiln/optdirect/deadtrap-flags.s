.syntax unified
.thumb
.text
.global	f
f:
	movs	r0, #0
	cmp	r0, #1
	bhs.w	kL1
	beq.w	kL3
kL2:
	movs	r0, #7
	b.w	kL0
kL3:
	movs	r0, #8
kL0:
	pop	{r7, pc}
kL1:
	movs	r0, #9
	bl	foo
	.data
