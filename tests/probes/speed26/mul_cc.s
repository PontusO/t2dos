# speed26 fixture mul_cc.s: cc side - the same x*y+z needs two muls and an
# add (this fixture pins the cc-worse direction of the mul class).
# Loop 0x0..0x8 (back edge at 0x8). Hand count: 5 slots:
#   0 muls mul | 2 adds arith | 4 cmp branch | 6 muls mul | 8 blt.w ctrl.
   0:	0000	muls	r0, r1
   2:	0000	adds	r0, r3
   4:	0000	cmp	r0, r5
   6:	0000	muls	r0, r2
   8:	0000 0000	blt.w	0x0
