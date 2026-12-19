# speed26 fixture disc_cc.s: cc side, discovered shape two - three residual
# instructions (and/orr/mvn byte-mask fold) that no seed matcher claims and
# the kiln side does not have (cc side worse -> DISCOVERED_2).
# Loop 0x0..0xe (back edge at 0xe). Hand count: 5 slots:
#   0 and resid | 4 orr resid | 8 mvn resid | c cmp branch | e blt.w ctrl.
   0:	0000 0000	and	r0, r1, #15
   4:	0000 0000	orr	r0, r0, #48
   8:	0000 0000	mvn	r4, r5
   c:	0000	cmp	r2, r3
   e:	0000 0000	blt.w	0x0
