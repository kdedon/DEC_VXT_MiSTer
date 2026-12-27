; t154_tmrdev16 - the interval timer and a device both request IPL 16:
; the timer goes first, at SCB C0, then the device at its own vector, each
; once. The device's request stays up until it is acknowledged.
;@ noref board=skip clocks=6000000 tbirq=2000:6:204
;@ expect=R6:2,R9:0
;@ rtl=18000:00000001,18004:00000002
LOG	= ^x18000
SCBB	= ^x11
IPL	= ^x12
ICCS	= ^x18

	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	scbfill
	movab	tmr_h, @#^xC0
	movab	dev_h, @#^x204
	mtpr	#0, #SCBB
	clrl	r6
	clrl	r9
	movab	@#LOG, r8
	mtpr	#^x16, #IPL
	mtpr	#^x40, #ICCS
	movl	#60000, r1			; more than 10 ms at IPL 16
w16:	sobgtr	r1, w16
	mtpr	#^x15, #IPL			; both pending now
w2:	cmpl	r6, #2
	blss	w2
	movl	#20000, r1
w0:	sobgtr	r1, w0
	halt

	.align	4
tmr_h:	mtpr	#0, #ICCS
	movl	#1, (r8)+
	brb	log
	.align	4
dev_h:	movl	#2, (r8)+
log:	incl	r6
	cmpl	r6, #4
	bgeq	stop
	rei
stop:	halt
	.align	4
unexp:	movl	#^xBAD, r9
	halt
