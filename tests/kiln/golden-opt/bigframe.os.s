	.syntax unified
	.thumb
	.text
	.global	wide
wide:
	push	{r7, lr}
	mov	r7, sp
	movw	r1, #528
	movt	r1, #0
	sub.w	sp, sp, r1
	movw	r0, #1
	str	r0, [r7, #-4]
	movw	r0, #2
	str	r0, [r7, #-8]
	movw	r0, #3
	str	r0, [r7, #-12]
	movw	r0, #4
	str	r0, [r7, #-16]
	movw	r0, #5
	str	r0, [r7, #-20]
	movw	r0, #6
	str	r0, [r7, #-24]
	movw	r0, #7
	str	r0, [r7, #-28]
	movw	r0, #8
	str	r0, [r7, #-32]
	movw	r0, #9
	str	r0, [r7, #-36]
	movw	r0, #10
	str	r0, [r7, #-40]
	movw	r0, #11
	str	r0, [r7, #-44]
	movw	r0, #12
	str	r0, [r7, #-48]
	movw	r0, #13
	str	r0, [r7, #-52]
	movw	r0, #14
	str	r0, [r7, #-56]
	movw	r0, #15
	str	r0, [r7, #-60]
	movw	r0, #16
	str	r0, [r7, #-64]
	movw	r0, #17
	str	r0, [r7, #-68]
	movw	r0, #18
	str	r0, [r7, #-72]
	movw	r0, #19
	str	r0, [r7, #-76]
	movw	r0, #20
	str	r0, [r7, #-80]
	movw	r0, #21
	str	r0, [r7, #-84]
	movw	r0, #22
	str	r0, [r7, #-88]
	movw	r0, #23
	str	r0, [r7, #-92]
	movw	r0, #24
	str	r0, [r7, #-96]
	movw	r0, #25
	str	r0, [r7, #-100]
	movw	r0, #26
	str	r0, [r7, #-104]
	movw	r0, #27
	str	r0, [r7, #-108]
	movw	r0, #28
	str	r0, [r7, #-112]
	movw	r0, #29
	str	r0, [r7, #-116]
	movw	r0, #30
	str	r0, [r7, #-120]
	movw	r0, #31
	str	r0, [r7, #-124]
	movw	r0, #32
	str	r0, [r7, #-128]
	movw	r0, #33
	str	r0, [r7, #-132]
	movw	r0, #34
	str	r0, [r7, #-136]
	movw	r0, #35
	str	r0, [r7, #-140]
	movw	r0, #36
	str	r0, [r7, #-144]
	movw	r0, #37
	str	r0, [r7, #-148]
	movw	r0, #38
	str	r0, [r7, #-152]
	movw	r0, #39
	str	r0, [r7, #-156]
	movw	r0, #40
	str	r0, [r7, #-160]
	movw	r0, #41
	str	r0, [r7, #-164]
	movw	r0, #42
	str	r0, [r7, #-168]
	movw	r0, #43
	str	r0, [r7, #-172]
	movw	r0, #44
	str	r0, [r7, #-176]
	movw	r0, #45
	str	r0, [r7, #-180]
	movw	r0, #46
	str	r0, [r7, #-184]
	movw	r0, #47
	str	r0, [r7, #-188]
	movw	r0, #48
	str	r0, [r7, #-192]
	movw	r0, #49
	str	r0, [r7, #-196]
	movw	r0, #50
	str	r0, [r7, #-200]
	movw	r0, #51
	str	r0, [r7, #-204]
	movw	r0, #52
	str	r0, [r7, #-208]
	movw	r0, #53
	str	r0, [r7, #-212]
	movw	r0, #54
	str	r0, [r7, #-216]
	movw	r0, #55
	str	r0, [r7, #-220]
	movw	r0, #56
	str	r0, [r7, #-224]
	movw	r0, #57
	str	r0, [r7, #-228]
	movw	r0, #58
	str	r0, [r7, #-232]
	movw	r0, #59
	str	r0, [r7, #-236]
	movw	r0, #60
	str	r0, [r7, #-240]
	movw	r0, #61
	str	r0, [r7, #-244]
	movw	r0, #62
	str	r0, [r7, #-248]
	movw	r0, #63
	str	r0, [r7, #-252]
	movw	r0, #64
	subw	r1, r7, #256
	str	r0, [r1]
	movw	r0, #65
	subw	r1, r7, #260
	str	r0, [r1]
	movw	r0, #66
	subw	r1, r7, #264
	str	r0, [r1]
	movw	r0, #67
	subw	r1, r7, #268
	str	r0, [r1]
	movw	r0, #68
	subw	r1, r7, #272
	str	r0, [r1]
	movw	r0, #69
	subw	r1, r7, #276
	str	r0, [r1]
	movw	r0, #70
	subw	r1, r7, #280
	str	r0, [r1]
	movw	r0, #71
	subw	r1, r7, #284
	str	r0, [r1]
	movw	r0, #72
	subw	r1, r7, #288
	str	r0, [r1]
	movw	r0, #73
	subw	r1, r7, #292
	str	r0, [r1]
	movw	r0, #74
	subw	r1, r7, #296
	str	r0, [r1]
	movw	r0, #75
	subw	r1, r7, #300
	str	r0, [r1]
	movw	r0, #76
	subw	r1, r7, #304
	str	r0, [r1]
	movw	r0, #77
	subw	r1, r7, #308
	str	r0, [r1]
	movw	r0, #78
	subw	r1, r7, #312
	str	r0, [r1]
	movw	r0, #79
	subw	r1, r7, #316
	str	r0, [r1]
	movw	r0, #80
	subw	r1, r7, #320
	str	r0, [r1]
	movw	r0, #81
	subw	r1, r7, #324
	str	r0, [r1]
	movw	r0, #82
	subw	r1, r7, #328
	str	r0, [r1]
	movw	r0, #83
	subw	r1, r7, #332
	str	r0, [r1]
	movw	r0, #84
	subw	r1, r7, #336
	str	r0, [r1]
	movw	r0, #85
	subw	r1, r7, #340
	str	r0, [r1]
	movw	r0, #86
	subw	r1, r7, #344
	str	r0, [r1]
	movw	r0, #87
	subw	r1, r7, #348
	str	r0, [r1]
	movw	r0, #88
	subw	r1, r7, #352
	str	r0, [r1]
	movw	r0, #89
	subw	r1, r7, #356
	str	r0, [r1]
	movw	r0, #90
	subw	r1, r7, #360
	str	r0, [r1]
	movw	r0, #91
	subw	r1, r7, #364
	str	r0, [r1]
	movw	r0, #92
	subw	r1, r7, #368
	str	r0, [r1]
	movw	r0, #93
	subw	r1, r7, #372
	str	r0, [r1]
	movw	r0, #94
	subw	r1, r7, #376
	str	r0, [r1]
	movw	r0, #95
	subw	r1, r7, #380
	str	r0, [r1]
	movw	r0, #96
	subw	r1, r7, #384
	str	r0, [r1]
	movw	r0, #97
	subw	r1, r7, #388
	str	r0, [r1]
	movw	r0, #98
	subw	r1, r7, #392
	str	r0, [r1]
	movw	r0, #99
	subw	r1, r7, #396
	str	r0, [r1]
	movw	r0, #100
	subw	r1, r7, #400
	str	r0, [r1]
	movw	r0, #101
	subw	r1, r7, #404
	str	r0, [r1]
	movw	r0, #102
	subw	r1, r7, #408
	str	r0, [r1]
	movw	r0, #103
	subw	r1, r7, #412
	str	r0, [r1]
	movw	r0, #104
	subw	r1, r7, #416
	str	r0, [r1]
	movw	r0, #105
	subw	r1, r7, #420
	str	r0, [r1]
	movw	r0, #106
	subw	r1, r7, #424
	str	r0, [r1]
	movw	r0, #107
	subw	r1, r7, #428
	str	r0, [r1]
	movw	r0, #108
	subw	r1, r7, #432
	str	r0, [r1]
	movw	r0, #109
	subw	r1, r7, #436
	str	r0, [r1]
	movw	r0, #110
	subw	r1, r7, #440
	str	r0, [r1]
	movw	r0, #111
	subw	r1, r7, #444
	str	r0, [r1]
	movw	r0, #112
	subw	r1, r7, #448
	str	r0, [r1]
	movw	r0, #113
	subw	r1, r7, #452
	str	r0, [r1]
	movw	r0, #114
	subw	r1, r7, #456
	str	r0, [r1]
	movw	r0, #115
	subw	r1, r7, #460
	str	r0, [r1]
	movw	r0, #116
	subw	r1, r7, #464
	str	r0, [r1]
	movw	r0, #117
	subw	r1, r7, #468
	str	r0, [r1]
	movw	r0, #118
	subw	r1, r7, #472
	str	r0, [r1]
	movw	r0, #119
	subw	r1, r7, #476
	str	r0, [r1]
	movw	r0, #120
	subw	r1, r7, #480
	str	r0, [r1]
	movw	r0, #121
	subw	r1, r7, #484
	str	r0, [r1]
	movw	r0, #122
	subw	r1, r7, #488
	str	r0, [r1]
	movw	r0, #123
	subw	r1, r7, #492
	str	r0, [r1]
	movw	r0, #124
	subw	r1, r7, #496
	str	r0, [r1]
	movw	r0, #125
	subw	r1, r7, #500
	str	r0, [r1]
	movw	r0, #126
	subw	r1, r7, #504
	str	r0, [r1]
	movw	r0, #127
	subw	r1, r7, #508
	str	r0, [r1]
	movw	r0, #128
	subw	r1, r7, #512
	str	r0, [r1]
	movw	r0, #129
	subw	r1, r7, #516
	str	r0, [r1]
	movw	r0, #130
	subw	r1, r7, #520
	str	r0, [r1]
	movw	r0, #0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-4]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-8]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-12]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-16]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-20]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-24]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-28]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-32]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-36]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-40]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-44]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-48]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-52]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-56]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-60]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-64]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-68]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-72]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-76]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-80]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-84]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-88]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-92]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-96]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-100]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-104]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-108]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-112]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-116]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-120]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-124]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-128]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-132]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-136]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-140]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-144]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-148]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-152]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-156]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-160]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-164]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-168]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-172]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-176]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-180]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-184]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-188]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-192]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-196]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-200]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-204]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-208]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-212]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-216]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-220]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-224]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-228]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-232]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-236]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-240]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-244]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-248]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	ldr	r0, [r7, #-252]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #256
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #260
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #264
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #268
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #272
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #276
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #280
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #284
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #288
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #292
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #296
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #300
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #304
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #308
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #312
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #316
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #320
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #324
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #328
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #332
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #336
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #340
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #344
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #348
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #352
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #356
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #360
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #364
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #368
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #372
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #376
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #380
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #384
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #388
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #392
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #396
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #400
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #404
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #408
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #412
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #416
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #420
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #424
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #428
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #432
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #436
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #440
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #444
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #448
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #452
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #456
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #460
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #464
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #468
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #472
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #476
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #480
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #484
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #488
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #492
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #496
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #500
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #504
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #508
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #512
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #516
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
	mov	r1, r0
	subw	r0, r7, #520
	ldr	r0, [r0]
	adds	r0, r1, r0
	subw	r1, r7, #524
	str	r0, [r1]
	subw	r0, r7, #524
	ldr	r0, [r0]
kL0:
	mov	sp, r7
	pop	{r7, pc}
	.global	main
main:
	push	{r7, lr}
	mov	r7, sp
	sub	sp, #8
	movw	r0, #0
	movt	r0, #16
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #64
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	adds	r0, r0, #7
	bic.w	r0, r0, #7
	cmp	r0, #0
	bne.w	kL1
	movw	r0, #2
	push	{r0}
	addw	r0, r9, #8
	push	{r0}
	movw	r0, #20
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #3
	movs	r0, #35
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #12
	movw	r0, #1
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL1:
	addw	r1, r9, #0
	str	r0, [r1]
	movw	r1, #0
	movt	r1, #16
	adds	r1, r0, r1
	addw	r2, r9, #4
	str	r1, [r2]
	bl	wide
	str	r0, [r7, #-4]
	movw	r0, #48
	push	{r0}
	ldr	r0, [r7, #-4]
	mov	r1, r0
	movw	r0, #10
	sdiv	r2, r1, r0
	mls	r0, r2, r0, r1
	pop	{r1}
	adds	r0, r1, r0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #16
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
	movw	r0, #0
	push	{r0}
	mov	r2, sp
	push	{r4}
	mov	r4, sp
	mov	r3, sp
	bic.w	r3, r3, #7
	mov	sp, r3
	movs	r1, #1
	movs	r0, #0
	blx	r8
	mov	sp, r4
	pop	{r4}
	add	sp, #4
kL2:
	mov	sp, r7
	pop	{r7, pc}
	.data
.Ldata:
	.byte	0, 0, 0, 0, 0, 0, 0, 0
	.byte	107, 105, 108, 110, 58, 32, 111, 117, 116, 32, 111, 102, 32, 109, 101, 109
	.byte	111, 114, 121, 10
	.byte	107, 105, 108, 110, 58, 32, 105, 110, 100, 101, 120, 32, 111, 117, 116, 32
	.byte	111, 102, 32, 98, 111, 117, 110, 100, 115, 58, 32, 37, 100, 32, 40, 108
	.byte	101, 110, 103, 116, 104, 32, 37, 100, 41, 10, 0
	.byte	107, 105, 108, 110, 58, 32, 37, 100, 32, 98, 121, 116, 101, 115, 32, 100
	.byte	111, 101, 115, 32, 110, 111, 116, 32, 102, 105, 116, 32, 116, 104, 101, 32
	.byte	37, 100, 32, 98, 121, 116, 101, 32, 116, 97, 114, 103, 101, 116, 10, 0
