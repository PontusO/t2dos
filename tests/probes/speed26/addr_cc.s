# speed26 fixture addr_cc.s: cc side - one indexed load does the whole
# addressing. Loop 0x0..0x6 (back edge at 0x6). Hand count: 3 slots:
#   0 ldrsb.w tab + width_b | 4 cmp branch | 6 blt.w ctrl.
   0:	0000 0000	ldrsb.w	r2, [r3, r5]
   4:	0000	cmp	r5, r6
   6:	0000 0000	blt.w	0x0
