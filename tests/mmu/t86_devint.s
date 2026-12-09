; t86_devint - a hardware interrupt from the system logic: the bench
; requests IPL 14 with vector 200 (the VXT's) and drops the request when
; the CPU acknowledges it. The handler runs once, at IPL 14.
;@ noref board=skip tbirq=2000:4:200
;@ expect=R6:1,R9:0
;@ rtl=18000:04140000
LOG	= ^x18000
SCBB	= ^x11
IPL	= ^x12

	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	scbfill
	movab	dev_h, @#^x200
	mtpr	#0, #SCBB
	clrl	r6
	clrl	r9
	mtpr	#1, #IPL				; (on the IS: IPL above 0 for REI)
w1:	tstl	r6
	beql	w1
	movl	#20000, r1
w2:	sobgtr	r1, w2
	halt

	.align	4
dev_h:	movpsl	@#LOG
	incl	r6
	rei
	.align	4
unexp:	movl	#^xBAD, r9
	halt
