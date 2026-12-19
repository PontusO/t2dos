# speed26 fixture mul_kiln.s: kiln side - one multiply-accumulate does the
# multiply-add. Loop 0x0..0x6 (back edge at 0x6). Hand count: 3 slots:
#   0 mla mul | 4 cmp branch | 6 blt.w ctrl.
   0:	0000 0000	mla	r0, r1, r2, r3
   4:	0000	cmp	r0, r5
   6:	0000 0000	blt.w	0x0
