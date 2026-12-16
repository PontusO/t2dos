# column-2 fixture: the trap idiom as it stands in -Os text. emit.c writes
# check + blo.w-ok + b.w-trap + ok-label (emit_bounds emit.c:2455, the Buf
# len arm emit.c:1032, the syscall-fit arm emit.c:2391, the pool fit arms
# emit.c:560); peep_br (optk.c:872, co-aligned so it fires on -Os) folds the
# trio to check + b<inverted>.w kL<trap> + the orphan ok label. A trap label
# is one kiln emits after the epilogue pop (the tails at emit.c:2712-2800).
# Imitated real sites: build/fp24/apps/catk.s:230-236 (movw r0, #4096 /
# push {r0} / ldr r0, [sp, #0] / movw r1, #4096 / movt r1, #0 / cmp r0, r1 /
# bhi.w kL15, the syscall-fit arm: a just-pushed slot read against a literal
# bound), build/fp24/apps/edit.s:469-471 (ldr r2, [r1] / cmp r0, r2 /
# bhs.w kL37, the Buf len arm) and build/fp24/apps/catk.s:94-96 (subs r1,
# r1, r0 / blo.w kL7, the pool fit). The kL8 loop copies the live
# loop_bounded shape at build/fp24/apps/cmpk.s: frame-slot counter checked
# at cmpk.s:1588-1592 (ldr r0, [r7, #-48] / movw r1, #2048 / movt r1, #0 /
# cmp r0, r1 / bhs.w kL115) and bumped at cmpk.s:1792-1796 (ldr r0,
# [r7, #-48] / mov r1, r0 / movw r0, #1 / adds r0, r1, r0 / str r0,
# [r7, #-48]); kL6 keeps the register-bump spelling. Hand-computed pins:
# total=6
# const_idx=1 (site kL1) loop_bounded=2 (kL6, kL8) fresh_len=1 (kL9)
# other=2 (kL10, kL11); the bne.w kL2 pair is the fold-shape mimic that must
# NOT count (its target stands before the epilogue: a user branch, no tail).
	.syntax
	.thumb
	.text
	.global	traps
traps:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #32
	mov	r0, #8
	mov	r1, #64
	cmp	r0, r1
	bhs.w	kL40
kL1:
	cmp	r2, r3
	bne.w	kL2
kL3:
	ldr	r3, [r7, #4]
	cmp	r2, r3
	bne.w	kL2
kL4:
	mov	r0, #0
kL5:
	mov	r1, #32
	cmp	r0, r1
	bhs.w	kL40
kL6:
	ldr	r2, [r7, #4]
	ldr	r3, [r2]
	adds	r0, #1
	b.w	kL5
kL7:
	ldr	r0, [r7, #-48]
	movw	r1, #2048
	movt	r1, #0
	cmp	r0, r1
	bhs.w	kL40
kL8:
	ldr	r2, [r7, #8]
	ldr	r3, [r2]
	ldr	r0, [r7, #-48]
	mov	r1, r0
	movw	r0, #1
	adds	r0, r1, r0
	str	r0, [r7, #-48]
	b.w	kL7
	movw	r0, #4096
	push	{r0}
	ldr	r0, [sp, #0]
	movw	r1, #4096
	movt	r1, #0
	cmp	r0, r1
	bhi.w	kL40
kL9:
	add	sp, #4
	addw	r1, r9, #12
	ldr	r1, [r1]
	ldr	r2, [r1]
	cmp	r0, r2
	bhi.w	kL40
kL10:
	addw	r1, r9, #0
	ldr	r1, [r1]
	subs	r1, r1, r0
	blo.w	kL40
kL11:
kL2:
	ldr	r3, [r7, #4]
	cmp	r3, #0
	beq.w	kL12
kL12:
	mov	sp, r7
	pop	{r7, pc}
kL40:
	push	{r0}
	movw	r1, #40
	adds	r0, r9, r1
	push	{r0}
	add	r0, sp, #4
	ldr	r0, [r0]
	push	{r0}
	mov	r1, #64
	push	{r1}
	movs	r1, #2
	movs	r0, #72
	blx	r8
	pop	{r0}
	mov	r0, #1
	push	{r0}
	movs	r1, #1
	movs	r0, #0
	blx	r8
	.data
.Ldata:
	.byte	107, 105, 108, 110
