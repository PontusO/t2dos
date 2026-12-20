# speed26 fixture addr_kiln.s: kiln side - the array address is computed with
# two feeding moves per access (add for the load base, mov for the store
# base) where cc indexes in one instruction. Loop 0x0..0xa (back edge at 0xa).
# Hand count: 6 slots:
#   0 add addr (feeds ldrb base) | 2 ldrb width_b | 4 mov addr (feeds strb
#   base) | 6 strb width_b | 8 cmp branch | a blt.w ctrl.
   0:	0000	add	r2, r3, r5
   2:	0000	ldrb	r2, [r2, #0]
   4:	0000	mov	r1, r4
   6:	0000	strb	r2, [r1, #0]
   8:	0000	cmp	r5, r6
   a:	0000 0000	blt.w	0x0
