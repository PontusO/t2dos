	.syntax unified
	.thumb
	.text
	.global	f
f:
@prom 1 p junk
@prom 2 pX
@prom 3 l extra
@prom - 1 p
@prom -p
@prom  p
@prom 1p
@prom 4 p
	movs	r0, #0
	pop	{r7, pc}
	.data
