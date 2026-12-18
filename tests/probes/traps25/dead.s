# traps25 fixture dead.s: a dead const_idx site whose tail block orphans.
# Shape imitates build/fp24/apps/cmpk.s: the lone const_idx site checks
# literal-vs-literal (cmp + bhs.w into a label defined after the drain tail
# that ends in pop {r7, pc}); here 0 >= 16 never holds, so the site is dead.
# Its loader pair feeds only the cmp (single reader across the window), so
# it prices free: movw r5 4 B + movw/movt r6 pair 8 B; site 2 B cmp + 4 B
# b<cc>.w. The tail loses its only brancher and sits right below the drain
# pop (guard 2 passes); the 17-line raise body (trap-line write, exit
# syscall, no pop {r7, pc} inside, ends with the fallthrough add sp, #4)
# prices at 36 B under the extended line law.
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
