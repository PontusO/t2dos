	.syntax unified
	.thumb
	.text
	.global	f
f:
	bl.w	kL1
	pop	{r7, pc}
kL1:
	pop	{r7, pc}
	.data
