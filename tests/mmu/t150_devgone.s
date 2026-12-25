; t150_devgone - t104 with devices at four levels that take their requests back at any
; moment: ordinary instructions, MTPR to IPL and REI end with a request that goes, or that
; another replaces, before its vector is read. Each interrupt comes at the level of its
; vector, each acknowledged one is handled, software level 3 is never lost or taken twice,
; and the loop's sums are right. (noref: the reference has no such devices.)
;@ noref board=skip tbdev=300 devcnt=B200 clocks=4000000
;@ expect=R7:0,R8:0,R9:0,R10:0
SCBB	= ^x11
IPL	= ^x12
SIRR	= ^x14
COUNT	= ^xB200
	.org	^x1000
start:	movl	#^xE000, sp		; interrupt stack (PSL<IS> is set)
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	scbfill
	movab	dv0_h, @#^x200
	movab	dv1_h, @#^x204
	movab	dv1_h, @#^x208
	movab	dv3_h, @#^x20C
	movab	dv4_h, @#^xC0
	movab	sw3_h, @#^x8C
	mtpr	#0, #SCBB
	clrl	@#COUNT
	clrl	r7				; wrong sums
	clrl	r8				; interrupts at the wrong level
	clrl	r9				; unexpected ones
	clrl	r10				; software interrupts missing
	movl	#^x9000, r5
	movl	#1000, r11
loop:	mtpr	#4, #IPL
	mtpr	#3, #SIRR
	movl	r11, (r5)
	addl3	(r5), #7, 4(r5)
	mull3	#3, 4(r5), r2
	nop
	xorl2	r2, (r5)
	ashl	#3, r2, r3
	brb	next
next:	movl	(r5), r4
	xorl2	r11, r4
	cmpl	r4, r2
	beql	l1
	incl	r7
l1:	incl	r10
	mtpr	#1, #IPL			; level 3 is taken here
	mtpr	#31, #IPL			; devices wait, or go
	addl3	r11, #7, r4
	mull2	#24, r4
	movpsl	-(sp)
	insv	#1, #16, #5, (sp)
	pushab	l2
	rei
l2:	cmpl	r3, r4
	beql	l3
	incl	r7
l3:	sobgtr	r11, loop
	mtpr	#31, #IPL
	halt

	.align	4
dv0_h:	incl	@#COUNT
	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x14
	beql	d0
	incl	r8
d0:	addl2	#4, sp
	rei
	.align	4
dv1_h:	incl	@#COUNT
	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x15
	beql	d1
	incl	r8
d1:	addl2	#4, sp
	rei
	.align	4
dv3_h:	incl	@#COUNT
	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x17
	beql	d3
	incl	r8
d3:	addl2	#4, sp
	rei
	.align	4
dv4_h:	incl	@#COUNT
	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x16
	beql	d4
	incl	r8
d4:	addl2	#4, sp
	rei
	.align	4
sw3_h:	decl	r10
	rei
	.align	4
unexp:	incl	r9
	mtpr	#31, #IPL
	halt
