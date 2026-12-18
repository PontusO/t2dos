# traps25 fixture unpriced.s: the REFUSE-TO-PRICE law, its own pin (fix
# round 1; it used to hide inside fall.s and masked that file's fallthrough
# status). Shape copies dead.s - dead check 0 >= 16, tail kL9 right below
# the drain pop with only the dead brancher, so BOTH orphan guards pass -
# but kL9's body carries one line the encoding law does not cover: a
# register-indexed `ldr r0, [r1, r2]`. The probe never guesses a size, so
# the block is REFUSED to price: orphanable=0, tail_bytes=0, and the block
# is reported unpriced with its line count, 17 standard body lines + the
# uncovered one = 18. The site still dies (6 B) and both loaders still
# free (movw r5 4 B + movw/movt r6 pair 8 B = 12; the extra line reads
# r0/r1/r2 only, so the single-reader law is untouched).
# Expect: fns=1 sites=1 dead=1 live=0 unknown=0 site_bytes=6 loader_bytes=12
# tail_blocks=1 tail_orphanable=0 tail_bytes=0 unpriced_blocks=1
# unpriced_lines=18.
	.syntax unified
	.thumb
	.text
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	movw	r5, #0
	movw	r6, #16
	movt	r6, #0
	cmp	r5, r6
	bhs.w	kL9
	mov	sp, r7
	pop	{r7, pc}
kL1:
	mov	sp, r7
	pop	{r7, pc}
kL9:
	push	{r0}
	ldr	r0, [r1, r2]
	addw	r0, r9, #1044
	push	{r0}
	movs	r0, #20
	push	{r0}
	mov	r2, sp
	movs	r1, #3
	movs	r0, #72
	blx	r8
	add	sp, #12
	movs	r0, #1
	push	{r0}
	mov	r2, sp
	movs	r1, #1
	movs	r0, #0
	blx	r8
	add	sp, #4
	.data
	.byte	0
