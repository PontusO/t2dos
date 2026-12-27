	.syntax unified
	.thumb
	.text
	.global	shout
shout:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #8
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL3
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL5
kL4:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL1:
	cmp	r1, #0
	beq	kL2
kL106:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL106
kL2:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL3:
	movs	r0, #33
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	ldr	r0, [r9, #0]
	cmp	r1, r0
	blo	kL5
kL6:
	str	r1, [r9, #4]
	push	{r1, r3}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL5
kL10:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL11:
	cmp	r1, r2
	bhs	kL12
kL107:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL107
kL12:
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL7:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs	kL8
kL108:
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	ldr	r2, [sp]
	cmp	r1, r2
	blo	kL108
kL8:
	add	sp, #12
	str	r0, [r7, #-8]
	movs	r0, #0
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL14
kL13:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	movs	r0, #0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL14
kL15:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	pop	{r1}
	cmp	r1, r0
	beq	kL16
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL16:
	ldr	r0, [r7, #-8]
	ldr	r1, [r0]
	ldr	r0, [r7, #8]
	ldr	r0, [r0]
	cmp	r1, r0
	beq	kL17
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL17:
	subw	r1, r7, #4
	ldr	r1, [r1]
	str	r1, [r9, #0]
	movs	r0, #0
	addw	r1, r7, #8
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL14
kL18:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
kL0:
	mov	sp, r7
	pop	{r7, pc}
kL14:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	bl	kLsys
	add	sp, #12
	pop	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL5:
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
	push	{r4, r7, lr}
	mov	r7, sp
	sub	sp, #40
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
	bne	kL19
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
kL19:
	str	r0, [r9, #0]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	str	r1, [r9, #4]
	ldr	r0, [r9, #0]
	str	r0, [r7, #-4]
	ldr	r0, [r9, #0]
	movw	r1, #272
	adds	r2, r0, r1
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL21:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL23:
	cmp	r1, r2
	bhs	kL24
kL109:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL109
kL24:
	movw	r1, #256
	str	r1, [r0, #4]
	add	r1, r0, #12
	str	r1, [r0, #8]
	str	r0, [r7, #-8]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL27
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL22
kL28:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL25:
	cmp	r1, #0
	beq	kL26
kL110:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL110
kL26:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL27:
	movs	r0, #65
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL31
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL22
kL32:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL29:
	cmp	r1, #0
	beq	kL30
kL111:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL111
kL30:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL31:
	movs	r0, #66
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	ldr	r1, [r7, #-8]
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	ldr	r0, [r9, #0]
	cmp	r1, r0
	blo	kL22
kL33:
	str	r1, [r9, #4]
	push	{r1, r3}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL37:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL38:
	cmp	r1, r2
	bhs	kL39
kL112:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL112
kL39:
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL34:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs	kL35
kL113:
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	ldr	r2, [sp]
	cmp	r1, r2
	blo	kL113
kL35:
	add	sp, #12
	str	r0, [r7, #-12]
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	ldr	r3, [r1, #4]
	cmp	r2, r3
	blo	kL42
	push	{r1, r2, r3}
	lsl	r0, r3, #1
	ldr	r2, [r9, #4]
	subs	r2, r2, r0
	ldr	r1, [r9, #0]
	cmp	r2, r1
	blo	kL22
kL43:
	str	r2, [r9, #4]
	mov	r0, r2
	pop	{r2}
	pop	{r1}
	pop	{r3}
	push	{r0, r2}
	ldr	r3, [r2, #8]
kL40:
	cmp	r1, #0
	beq	kL41
kL114:
	ldrb	r2, [r3]
	strb	r2, [r0]
	add	r3, #1
	add	r0, #1
	sub	r1, #1
	cmp	r1, #0
	bne	kL114
kL41:
	pop	{r0, r2}
	str	r0, [r2, #8]
	ldr	r3, [r2, #4]
	lsl	r3, r3, #1
	str	r3, [r2, #4]
kL42:
	movs	r0, #65
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	ldr	r3, [r1, #8]
	strb	r0, [r3, r2]
	add	r2, #1
	str	r2, [r1]
	movs	r0, #0
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL45
kL44:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #1
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL45
kL46:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #0
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL45
kL47:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #1
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL45
kL48:
	ldr	r3, [r1, #8]
	ldrb	r0, [r0, r3]
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	ldr	r0, [r7, #-8]
	ldr	r1, [r0]
	cmp	r1, #2
	beq	kL49
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL49:
	movs	r0, #1
	ldr	r1, [r7, #-8]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL45
kL50:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #66
	beq	kL51
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL51:
	ldr	r0, [r7, #-12]
	ldr	r1, [r0]
	cmp	r1, #3
	beq	kL52
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL52:
	ldr	r1, [r7, #-12]
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	ldr	r0, [r9, #0]
	cmp	r1, r0
	blo	kL22
kL53:
	str	r1, [r9, #4]
	push	{r1, r3}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL57:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL58:
	cmp	r1, r2
	bhs	kL59
kL115:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL115
kL59:
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL54:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs	kL55
kL116:
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	ldr	r2, [sp]
	cmp	r1, r2
	blo	kL116
kL55:
	add	sp, #12
	str	r0, [r7, #-16]
	ldr	r1, [r0]
	cmp	r1, #3
	beq	kL60
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL60:
	movs	r0, #2
	ldr	r1, [r7, #-16]
	ldr	r2, [r1]
	cmp	r0, r2
	bhs	kL45
kL61:
	ldr	r3, [r1, #8]
	ldrb	r1, [r0, r3]
	cmp	r1, #65
	beq	kL62
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL62:
	ldr	r1, [r7, #-12]
	ldr	r0, [r1, #4]
	add	r0, #3
	bic.w	r0, r0, #3
	ldr	r3, [r1, #8]
	ldr	r1, [r9, #4]
	subs	r1, r1, r0
	ldr	r0, [r9, #0]
	cmp	r1, r0
	blo	kL22
kL63:
	str	r1, [r9, #4]
	push	{r1, r3}
	ldr	r0, [r9, #0]
	adds	r2, r0, #16
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL67:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL68:
	cmp	r1, r2
	bhs	kL69
kL117:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL117
kL69:
	ldr	r1, [r7, #-12]
	ldr	r2, [r1]
	str	r2, [r0]
	ldr	r2, [r1, #4]
	str	r2, [r0, #4]
	ldr	r2, [sp]
	str	r2, [r0, #8]
	ldr	r2, [r0]
	add	r2, #3
	bic.w	r2, r2, #3
	ldr	r1, [sp]
	adds	r2, r1, r2
	push	{r2}
	ldr	r3, [sp, #8]
kL64:
	ldr	r2, [sp]
	cmp	r1, r2
	bhs	kL65
kL118:
	ldr	r2, [r3]
	str	r2, [r1]
	add	r3, #4
	add	r1, #4
	ldr	r2, [sp]
	cmp	r1, r2
	blo	kL118
kL65:
	add	sp, #12
	push	{r0}
	bl	shout
	add	sp, #4
	mov	r4, r0
	cmp	r4, #65
	beq	kL70
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL70:
	ldr	r0, [r7, #-12]
	ldr	r1, [r0]
	cmp	r1, #3
	beq	kL71
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL71:
	ldr	r0, [r7, #-8]
	push	{r0}
	bl	shout
	add	sp, #4
	mov	r4, r0
	cmp	r4, #65
	beq	kL72
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL72:
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL73:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL74:
	cmp	r1, r2
	bhs	kL75
kL119:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL119
kL75:
	push	{r0}
	movs	r0, #2
	ldr	r1, [sp]
	str	r0, [r1, #0]
	movs	r0, #5
	ldr	r1, [sp]
	str	r0, [r1, #4]
	pop	{r0}
	str	r0, [r7, #-28]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL76:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL77:
	cmp	r1, r2
	bhs	kL78
kL120:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL120
kL78:
	push	{r0}
	ldr	r1, [r7, #-28]
	adds	r2, r1, #8
kL79:
	cmp	r1, r2
	bhs	kL80
kL121:
	ldr	r3, [r1]
	str	r3, [r0]
	add	r1, #4
	add	r0, #4
	cmp	r1, r2
	blo	kL121
kL80:
	pop	{r0}
	str	r0, [r7, #-32]
	ldr	r0, [r7, #-28]
	ldr	r1, [r0, #0]
	adds	r0, r1, #1
	ldr	r1, [r7, #-32]
	str	r0, [r1, #0]
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r1, #48
	ldr	r0, [r7, #-32]
	ldr	r0, [r0, #0]
	adds	r0, r1, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	ldr	r0, [r7, #-28]
	ldr	r1, [r0, #0]
	cmp	r1, #2
	beq	kL81
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL81:
	ldr	r0, [r7, #-32]
	ldr	r1, [r0, #4]
	cmp	r1, #5
	beq	kL82
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL82:
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL83:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL84:
	cmp	r1, r2
	bhs	kL85
kL122:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL122
kL85:
	push	{r0}
	ldr	r1, [r7, #-28]
	adds	r2, r1, #8
kL86:
	cmp	r1, r2
	bhs	kL87
kL123:
	ldr	r3, [r1]
	str	r3, [r0]
	add	r1, #4
	add	r0, #4
	cmp	r1, r2
	blo	kL123
kL87:
	pop	{r0}
	str	r0, [r7, #-32]
	ldr	r1, [r0, #0]
	cmp	r1, #2
	beq	kL88
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL88:
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL89:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL90:
	cmp	r1, r2
	bhs	kL91
kL124:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL124
kL91:
	str	r0, [r7, #-36]
	movs	r0, #0
	cmp	r0, #4
	bhs	kL93
kL92:
	mov	r1, r0
	movs	r0, #1
	ldr	r2, [r7, #-36]
	strb	r0, [r2, r1]
	movs	r0, #1
	cmp	r0, #4
	bhs	kL93
kL94:
	mov	r1, r0
	movs	r0, #2
	ldr	r2, [r7, #-36]
	strb	r0, [r2, r1]
	movs	r0, #2
	cmp	r0, #4
	bhs	kL93
kL95:
	mov	r1, r0
	movs	r0, #4
	ldr	r2, [r7, #-36]
	strb	r0, [r2, r1]
	movs	r0, #3
	cmp	r0, #4
	bhs	kL93
kL96:
	mov	r1, r0
	movs	r0, #9
	ldr	r2, [r7, #-36]
	strb	r0, [r2, r1]
	ldr	r0, [r9, #0]
	adds	r2, r0, #8
	ldr	r3, [r9, #4]
	cmp	r2, r3
	bhi	kL22
kL97:
	str	r2, [r9, #0]
	mov	r1, r0
	movs	r3, #0
kL98:
	cmp	r1, r2
	bhs	kL99
kL125:
	str	r3, [r1]
	add	r1, #4
	cmp	r1, r2
	blo	kL125
kL99:
	push	{r0}
	ldr	r1, [r7, #-36]
	adds	r2, r1, #4
kL100:
	cmp	r1, r2
	bhs	kL101
kL126:
	ldrb	r3, [r1]
	strb	r3, [r0]
	add	r1, #1
	add	r0, #1
	cmp	r1, r2
	blo	kL126
kL101:
	pop	{r0}
	str	r0, [r7, #-40]
	movs	r0, #32
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r2, #48
	movs	r0, #3
	cmp	r0, #4
	bhs	kL93
kL102:
	ldr	r1, [r7, #-40]
	ldrb	r0, [r0, r1]
	adds	r0, r2, r0
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
	movs	r0, #0
	cmp	r0, #4
	bhs	kL93
kL103:
	ldr	r1, [r7, #-40]
	ldrb	r1, [r0, r1]
	cmp	r1, #1
	beq	kL104
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL104:
	movs	r1, #4
	cmp	r1, #4
	beq	kL105
	movs	r0, #88
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #16
	bl	kLsys
	add	sp, #4
kL105:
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
kL20:
	mov	sp, r7
	pop	{r4, r7, pc}
kL93:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	movs	r0, #4
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	bl	kLsys
	add	sp, #12
	pop	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL45:
	push	{r0}
	addw	r0, r9, #28
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r0, r2
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	bl	kLsys
	add	sp, #12
	pop	{r0}
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	bl	kLsys
	add	sp, #4
kL22:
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
