; t151_intedge - integer multiply and divide at the edges of each size, EDIV with quotients
; around 2**31 and -2**31, against the reference
;@ dump=40000:5330 clocks=30000000 rtl=3FFF8:0000600D
	.org	^x1000
start:	movl	#^x7F000, sp
	clrl	r0
	movab	unexp, r1
fill:	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	fill
	movab	arith, @#^x34
	mtpr	#0, #^x11
	movl	#^x40000, r9
	bicpsw	#^xF
	mull3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFFFFFE, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x7FFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x80000000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x10000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFF0000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFF8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x7FFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFFFF80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xB504, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xB505, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFF4AFB, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x12345678, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x0, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x0, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x0, #^xFFFFFFFD, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x0, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFFFFFE, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x7FFFFFFF, #^x7FFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x80000000, #^x80000001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x10000, #^x10001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFF0000, #^xFFFF0001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x8000, #^x8001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFF8000, #^xFFFF8001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x7FFF, #^x7FFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x80, #^x81, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFFFF80, #^xFFFFFF81, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x7F, #^x7E, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xB504, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xB505, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFF4AFB, #^xFFFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x12345678, #^x12345679, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x1, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x1, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x1, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x1, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x1, #^xFFFFFFFD, #^xFFFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x1, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x1, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x1, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x0, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x1, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x2, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFFFFFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x7FFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x80000000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x10000, #^xFFFEFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFF0000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x8000, #^xFFFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFF8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x7FFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x80, #^xFFFFFF7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFFFF80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x7F, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xB504, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xB505, #^xFFFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFF4AFB, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x12345678, #^xEDCBA987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^x3, #^xFFFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFF, #^xFFFFFFFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x1, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFFFFFE, #^xFFFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x7FFFFFFF, #^x7FFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x80000000, #^x80000002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x10000, #^x10002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFF0000, #^xFFFF0002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x8000, #^x8002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFF8000, #^xFFFF8002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x7FFF, #^x7FFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x80, #^x82, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFFFF80, #^xFFFFFF82, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x7F, #^x7D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xB504, #^xB506, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xB505, #^xB507, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFF4AFB, #^xFFFF4AF9, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x12345678, #^x1234567A, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x2, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x2, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x2, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x2, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x2, #^xFFFFFFFD, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x2, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x2, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x2, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x0, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x1, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x2, #^xFFFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFFFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x7FFFFFFF, #^x80000001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x80000000, #^x7FFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x10000, #^xFFFEFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFF, #^xFFFF0001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFF0000, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x8000, #^xFFFF7FFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFF8000, #^x7FFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x7FFF, #^xFFFF8001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x80, #^xFFFFFF7E, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFFFF80, #^x7E, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x7F, #^xFFFFFF81, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xB504, #^xFFFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xB505, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFF4AFB, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x12345678, #^xEDCBA986, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^x3, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFE, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFE, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFE, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFE, #^xFFFFFFFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFE, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFE, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFE, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x0, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x1, #^x7FFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x2, #^x7FFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFFFFFE, #^x80000001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x7FFFFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x80000000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x10000, #^x7FFEFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFF, #^x7FFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFF0000, #^x8000FFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x8000, #^x7FFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFF8000, #^x80007FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x7FFF, #^x7FFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x80, #^x7FFFFF7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFFFF80, #^x8000007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x7F, #^x7FFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xB504, #^x7FFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xB505, #^x7FFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFF4AFB, #^x8000B504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x12345678, #^x6DCBA987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^x3, #^x7FFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFFFFFF, #^xFFFFFFFD, #^x80000002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFFFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x0, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x1, #^x80000001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFFFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x2, #^x80000002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFFFFFE, #^x7FFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x7FFFFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x80000000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x10000, #^x80010000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFF, #^x8000FFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFF0000, #^x7FFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x8000, #^x80008000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFF8000, #^x7FFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x7FFF, #^x80007FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x80, #^x80000080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFFFF80, #^x7FFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x7F, #^x8000007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xB504, #^x8000B504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xB505, #^x8000B505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFF4AFB, #^x7FFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x12345678, #^x92345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^x3, #^x80000003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80000000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80000000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80000000, #^xFFFFFFFD, #^x7FFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80000000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x0, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x1, #^x10001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFFFFFF, #^xFFFEFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x2, #^x10002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFFFFFE, #^xFFFEFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x7FFFFFFF, #^x7FFEFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x80000000, #^x80010000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x10000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFF, #^x1FFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFF0000, #^xFFFE0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x8000, #^x18000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFF8000, #^xFFFE8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x7FFF, #^x17FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x80, #^x10080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFFFF80, #^xFFFEFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x7F, #^x1007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xB504, #^x1B504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xB505, #^x1B505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFF4AFB, #^xFFFE4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x12345678, #^x12355678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^x3, #^x10003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x10000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x10000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x10000, #^xFFFFFFFD, #^xFFFEFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x10000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x1, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFFFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x2, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFFFFFE, #^xFFFF0001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x7FFFFFFF, #^x7FFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x80000000, #^x8000FFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x10000, #^x1FFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFF0000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFF8000, #^xFFFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x80, #^xFF7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFFFF80, #^xFFFF007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x7F, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xB504, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xB505, #^x4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFF4AFB, #^xFFFFB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x12345678, #^x1234A987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^x3, #^xFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF, #^xFFFFFFFD, #^xFFFF0002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x0, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x1, #^xFFFF0001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFFFFFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x2, #^xFFFF0002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFFFFFE, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x7FFFFFFF, #^x8000FFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x80000000, #^x7FFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x10000, #^xFFFE0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFF0000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFF8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x7FFF, #^xFFFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x80, #^xFFFF0080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFFFF80, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x7F, #^xFFFF007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xB504, #^xFFFFB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xB505, #^xFFFFB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFF4AFB, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x12345678, #^xEDCB5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^x3, #^xFFFF0003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF0000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF0000, #^xFFFFFFFD, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF0000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x0, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x0, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x1, #^x8001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFFFFFF, #^xFFFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x2, #^x8002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFFFFFE, #^xFFFF7FFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x7FFFFFFF, #^x7FFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x80000000, #^x80008000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x10000, #^x18000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFF0000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFF8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x80, #^x8080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFFFF80, #^xFFFF7F80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x7F, #^x807F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xB504, #^x3504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xB505, #^x3505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFF4AFB, #^xFFFFCAFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x12345678, #^x1234D678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^x3, #^x8003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x8000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x8000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x8000, #^xFFFFFFFD, #^xFFFF7FFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x8000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x0, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x1, #^xFFFF8001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFFFFFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x2, #^xFFFF8002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFFFFFE, #^x7FFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x7FFFFFFF, #^x80007FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x80000000, #^x7FFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x10000, #^xFFFE8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFF, #^xFFFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFF0000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x8000, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFF8000, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x7FFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x80, #^xFFFF8080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFFFF80, #^x7F80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x7F, #^xFFFF807F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xB504, #^xFFFF3504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xB505, #^xFFFF3505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFF4AFB, #^xCAFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x12345678, #^xEDCBD678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^x3, #^xFFFF8003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF8000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x8000, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF8000, #^xFFFFFFFD, #^x7FFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF8000, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x8000, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x0, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x0, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x1, #^x7FFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFFFFFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x2, #^x7FFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFFFFFE, #^xFFFF8001, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x7FFFFFFF, #^x7FFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x80000000, #^x80007FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x10000, #^x17FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFF0000, #^xFFFF7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x8000, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFF8000, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x7FFF, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x80, #^x7F7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFFFF80, #^xFFFF807F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x7F, #^x7F80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xB504, #^xCAFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xB505, #^xCAFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFF4AFB, #^xFFFF3504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x12345678, #^x12342987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^x3, #^x7FFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7FFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7FFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7FFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7FFF, #^xFFFFFFFD, #^xFFFF8002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7FFF, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7FFF, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFF, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x0, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x1, #^x81, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFFFFFF, #^xFFFFFF7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x2, #^x82, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFFFFFE, #^xFFFFFF7E, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x7FFFFFFF, #^x7FFFFF7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x80000000, #^x80000080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x10000, #^x10080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFF, #^xFF7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFF0000, #^xFFFF0080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x8000, #^x8080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFF8000, #^xFFFF8080, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x7FFF, #^x7F7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFFFF80, #^xFFFFFF00, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xB504, #^xB584, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xB505, #^xB585, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFF4AFB, #^xFFFF4A7B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x12345678, #^x123456F8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^x3, #^x83, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x80, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x80, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x80, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x80, #^xFFFFFFFD, #^xFFFFFF7D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x80, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x80, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x0, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x1, #^xFFFFFF81, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFFFFFF, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x2, #^xFFFFFF82, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFFFFFE, #^x7E, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x7FFFFFFF, #^x8000007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x80000000, #^x7FFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x10000, #^xFFFEFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFF, #^xFFFF007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFF0000, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x8000, #^xFFFF7F80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFF8000, #^x7F80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x7FFF, #^xFFFF807F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x80, #^xFFFFFF00, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFFFF80, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x7F, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xB504, #^xFFFF4A84, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xB505, #^xFFFF4A85, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFF4AFB, #^xB57B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x12345678, #^xEDCBA9F8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^x3, #^xFFFFFF83, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFF80, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFF80, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x80, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFF80, #^xFFFFFFFD, #^x7D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFF80, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFF80, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x80, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x0, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x1, #^x7E, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFFFFFF, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x2, #^x7D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFFFFFE, #^xFFFFFF81, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x7FFFFFFF, #^x7FFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x80000000, #^x8000007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x10000, #^x1007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFF, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFF0000, #^xFFFF007F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x8000, #^x807F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFF8000, #^xFFFF807F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x7FFF, #^x7F80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x80, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFFFF80, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x7F, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xB504, #^xB57B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xB505, #^xB57A, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFF4AFB, #^xFFFF4A84, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x12345678, #^x12345607, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^x3, #^x7C, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x7F, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x7F, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x7F, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x7F, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x7F, #^xFFFFFFFD, #^xFFFFFF82, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x7F, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x7F, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x7F, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x0, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x1, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFFFFFF, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x2, #^xB506, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFFFFFE, #^xFFFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x7FFFFFFF, #^x7FFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x80000000, #^x8000B504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x10000, #^x1B504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFF, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFF0000, #^xFFFFB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x8000, #^x3504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFF8000, #^xFFFF3504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x7FFF, #^xCAFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x80, #^xB584, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFFFF80, #^xFFFF4A84, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x7F, #^xB57B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xB504, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xB505, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFF4AFB, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x12345678, #^x1234E37C, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^x3, #^xB507, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB504, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB504, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB504, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x4, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB504, #^xFFFFFFFD, #^xFFFF4AF9, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB504, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB504, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x4, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x0, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x1, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFFFFFF, #^xFFFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x2, #^xB507, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFFFFFE, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x7FFFFFFF, #^x7FFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x80000000, #^x8000B505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x10000, #^x1B505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFF, #^x4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFF0000, #^xFFFFB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x8000, #^x3505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFF8000, #^xFFFF3505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x7FFF, #^xCAFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x80, #^xB585, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFFFF80, #^xFFFF4A85, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x7F, #^xB57A, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xB504, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xB505, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFF4AFB, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x12345678, #^x1234E37D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^x3, #^xB506, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xB505, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xB505, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xB505, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x5, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xB505, #^xFFFFFFFD, #^xFFFF4AF8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xB505, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xB505, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x5, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x0, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x1, #^xFFFF4AFA, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFFFFFF, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x2, #^xFFFF4AF9, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFFFFFE, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x7FFFFFFF, #^x8000B504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x80000000, #^x7FFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x10000, #^xFFFE4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFF, #^xFFFFB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFF0000, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x8000, #^xFFFFCAFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFF8000, #^xCAFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x7FFF, #^xFFFF3504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x80, #^xFFFF4A7B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFFFF80, #^xB57B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x7F, #^xFFFF4A84, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xB504, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xB505, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFF4AFB, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x12345678, #^xEDCB1C83, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^x3, #^xFFFF4AF8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFF4AFB, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x4AFB, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFB, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFF4AFB, #^xFFFFFFFD, #^xB506, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFF4AFB, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x4AFB, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFB, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x0, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x1, #^x12345679, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFFFFFF, #^xEDCBA987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x2, #^x1234567A, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFFFFFE, #^xEDCBA986, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x7FFFFFFF, #^x6DCBA987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x80000000, #^x92345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x10000, #^x12355678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFF, #^x1234A987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFF0000, #^xEDCB5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x8000, #^x1234D678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFF8000, #^xEDCBD678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x7FFF, #^x12342987, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x80, #^x123456F8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFFFF80, #^xEDCBA9F8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x7F, #^x12345607, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xB504, #^x1234E37C, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xB505, #^x1234E37D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFF4AFB, #^xEDCB1C83, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x12345678, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^x3, #^x1234567B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x12345678, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x12345678, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x5678, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x78, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x12345678, #^xFFFFFFFD, #^xEDCBA985, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x12345678, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x5678, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x78, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x0, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x1, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFFFFFF, #^xFFFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x2, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFFFFFE, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x7FFFFFFF, #^x7FFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x80000000, #^x80000003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x10000, #^x10003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFF, #^xFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFF0000, #^xFFFF0003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x8000, #^x8003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFF8000, #^xFFFF8003, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x7FFF, #^x7FFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x80, #^x83, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFFFF80, #^xFFFFFF83, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x7F, #^x7C, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xB504, #^xB507, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xB505, #^xB506, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFF4AFB, #^xFFFF4AF8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x12345678, #^x1234567B, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^x3, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^x3, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^x3, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^x3, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^x3, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^x3, #^xFFFFFFFD, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^x3, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^x3, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^x3, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x0, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x1, #^xFFFFFFFC, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x1, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFFFFFF, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x2, #^xFFFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x2, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFFFFFE, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x7FFFFFFF, #^x80000002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x7FFFFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x80000000, #^x7FFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x80000000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x10000, #^xFFFEFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x10000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFF, #^xFFFF0002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xFFFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFF0000, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFF0000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x8000, #^xFFFF7FFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFF8000, #^x7FFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFF8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x8000, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x7FFF, #^xFFFF8002, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x7FFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFF, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x80, #^xFFFFFF7D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFFFF80, #^x7D, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFFFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xFF80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x80, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x7F, #^xFFFFFF82, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x7F, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xB504, #^xFFFF4AF9, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xB504, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x4, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xB505, #^xFFFF4AF8, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xB505, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x5, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFF4AFB, #^xB506, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFF4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x4AFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFB, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x12345678, #^xEDCBA985, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x12345678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x5678, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x78, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^x3, #^xFFFFFFFE, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^x3, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	mull3	#^xFFFFFFFD, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulw3	#^xFFFD, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	mulb3	#^xFD, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	emul	#^xFFFFFFFD, #^xFFFFFFFD, #^x0, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bispsw	#^xF
	divl3	#^xFFFFFFFD, #^xFFFFFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divw3	#^xFFFD, #^xFFFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	bicpsw	#^xF
	divb3	#^xFD, #^xFD, (r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x0, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x1, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x2, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFE, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7FFFFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x80000000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x10000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF0000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF8000, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7FFF, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFF80, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x7F, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xB504, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xB505, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFF4AFB, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x12345678, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^x3, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x0, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x1, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x2, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFE, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFFFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80000000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x10000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF0000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF8000, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7FFF, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFF80, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x7F, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB504, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xB505, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFF4AFB, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x12345678, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^x3, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x0, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x7FFFFFFF, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^xFFFFFFFE, q
	movl	#^xFFFFFFFD, q+4
	bispsw	#^xF
	ediv	#^xFFFFFFFD, q, (r9), 4(r9)
	movpsl	12(r9)
	addl2	#16, r9
	movl	#^x600D, @#^x3FFF8
	halt
	.align	4
arith:	addl3	#^x100, (sp)+, 8(r9)
	rei
	.align	4
unexp:	halt
	.align	4
q:	.long	0, 0
