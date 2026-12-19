# speed26 fixture spill_cc.s: cc side - the accumulator stays in a register.
# Loop 0x0..0x4 (back edge at 0x4). Hand count: 3 slots:
#   0 adds arith | 2 cmp branch | 4 blt.w ctrl.
   0:	0000	adds	r0, r0, r1
   2:	0000	cmp	r0, r2
   4:	0000 0000	blt.w	0x0
