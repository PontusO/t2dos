# speed26 fixture spill_kiln.s: kiln side - the value lives in a frame slot
# and moves through push/pop pairs every iteration (spill/move density).
# Loop 0x0..0x12 (back edge b.w at 0x12). Hand count: 10 slots:
#   0 push spill | 2 ldr [r7] spill | 4 mov spill | 6 adds arith | 8 pop
#   spill | a str [r1] base from the pop spill | c cmp branch | e bge.w exit
#   branch (0x18 is bx lr) | 10 adds arith | 12 b.w ctrl.
   0:	0000	push	{r0}
   2:	0000	ldr	r0, [r7, #12]
   4:	0000	mov	r1, r0
   6:	0000	adds	r0, r1, r2
   8:	0000	pop	{r1}
   a:	0000	str	r0, [r1, #0]
   c:	0000	cmp	r3, r4
   e:	0000 0000	bge.w	0x18
  10:	0000	adds	r5, #1
  12:	0000 0000	b.w	0x0
  18:	0000	bx	lr
