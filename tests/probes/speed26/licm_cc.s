# speed26 fixture licm_cc.s: cc side of licm - the constants live in
# registers outside the loop; the body is counter bump + accumulate + the
# trip check. Loop 0x0..0x6 (back edge blt.w at 0x6). Hand count: 4 slots:
#   0 add arith | 2 add arith | 4 cmp branch | 6 blt.w ctrl.
   0:	0000	add	r4, #1
   2:	0000	add	r5, r5, r6
   4:	0000	cmp	r4, r3
   6:	0000 0000	blt.w	0x0
