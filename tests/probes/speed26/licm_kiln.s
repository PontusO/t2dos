# speed26 fixture licm_kiln.s: kiln side - the trip bound and the addend are
# rematerialized as constants inside the loop every iteration (movw/movt
# #1000, movs #31). licm candidate: 3 constant instructions (cc hoists them).
# Loop 0x0..0x14 (back edge b.w at 0x14). Hand count per iteration: 8 slots:
#   0 movw licm | 4 movt licm | 8 movs licm | a add arith | c cmp branch
#   e bge.w exit branch (0x20 is bx lr, not a raise stub) | 12 add arith
#   14 b.w ctrl.
   0:	0000 0000	movw	r0, #1000
   4:	0000 0000	movt	r0, #0
   8:	0000	movs	r1, #31
   a:	0000	add	r4, r4, r1
   c:	0000	cmp	r4, r0
   e:	0000 0000	bge.w	0x20
  12:	0000	add	r4, #1
  14:	0000 0000	b.w	0x0
  18:	0000	nop
  20:	0000	bx	lr
