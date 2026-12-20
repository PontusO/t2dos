# speed26 fixture disc_kiln.s: kiln side, discovered shape one - a bounds
# trap guard runs every iteration: cmp #bound + bcs into a raise stub (the
# stub signature is push {r0} + addw rX, r9, #msg, the kiln raise line). No
# seed checklist class covers it, so it must come out DISCOVERED_1 (kiln side
# worse). Loop 0x0..0xe (back edge b.w at 0xe). Hand count: 7 slots:
#   0 mov spill | 2 cmp guard feeder | 4 bcs guard (stub at 0x40) | 8 cmp
#   branch | a blt.w exit branch (0x28 is bx lr) | c adds arith | e b.w ctrl.
   0:	0000	mov	r2, r5
   2:	0000	cmp	r2, #64
   4:	0000 0000	bcs.w	0x40
   8:	0000	cmp	r3, r6
   a:	0000 0000	blt.w	0x28
   c:	0000	adds	r3, #1
   e:	0000 0000	b.w	0x0
  28:	0000	bx	lr
  40:	0000	push	{r0}
  42:	0000 0000	addw	r0, r9, #1064
  46:	0000	bx	lr
