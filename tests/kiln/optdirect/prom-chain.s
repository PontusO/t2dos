	.syntax unified
	.thumb
	.text
	.global	f1
f1:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f2
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f2
f2:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f3
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f3
f3:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f4
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f4
f4:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f5
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f5
f5:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f6
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f6
f6:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f7
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f7
f7:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f8
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f8
f8:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f9
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f9
f9:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f10
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f10
f10:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f11
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f11
f11:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f12
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f12
f12:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f13
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f13
f13:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f14
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f14
f14:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f15
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f15
f15:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f16
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f16
f16:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f17
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f17
f17:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f18
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f18
f18:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f19
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f19
f19:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f20
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f20
f20:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f21
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f21
f21:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f22
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f22
f22:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f23
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f23
f23:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f24
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f24
f24:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f25
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f25
f25:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f26
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f26
f26:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f27
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f27
f27:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f28
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f28
f28:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f29
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f29
f29:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f30
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f30
f30:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f31
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f31
f31:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f32
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f32
f32:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f33
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f33
f33:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f34
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f34
f34:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f35
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f35
f35:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f36
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f36
f36:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f37
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f37
f37:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f38
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f38
f38:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f39
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f39
f39:
@prom -4 l
	push	{r7, lr}
	mov	r7, sp
	subw	r1, r7, #4
	movs	r0, #1
	str	r0, [r1]
	bl	f40
	subw	r1, r7, #4
	ldr	r0, [r1]
	pop	{r7, pc}
	.global	f40
f40:
	push	{r7, lr}
	mov	r7, sp
	movs	r0, #0
	mov	r4, r0
	pop	{r7, pc}
	.data
