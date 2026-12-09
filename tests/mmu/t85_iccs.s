; t85_iccs - the SOC interval timer: ICCS<6> (IE) requests an interrupt at
; IPL 16, SCB C0, every 10 ms (500000 clocks). At IPL 16 it waits; the
; request taken at IPL 15 is cleared when taken, so the handler runs once
; per tick. After the third, IE is cleared: no more interrupts.
;@ noref board=skip clocks=6000000
;@ expect=R6:3,R9:0,R10:0
;@ rtl=18000:04160000,18004:00000040 mask=18000:FFFFFFF0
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
	cmpl	r0, #^x200
	blss	scbfill
	movab	tmr_h, @#^xC0
	mtpr	#0, #SCBB
	clrl	r6
	clrl	r9
	clrl	r10
	mtpr	#^x16, #IPL
	mtpr	#^x40, #ICCS
	movl	#60000, r1			; more than 10 ms at IPL 16
w16:	sobgtr	r1, w16
	movl	r6, r10				; nothing taken: 0
	mtpr	#^x15, #IPL			; the pending request now
	nop
	cmpl	r6, #1
	beql	w1
	movl	#^xBAD, r9
w1:	mtpr	#1, #IPL				; (on the IS: IPL above 0 for REI)
w3:	cmpl	r6, #3
	blss	w3
	movl	#60000, r1			; IE clear: none more
w0:	sobgtr	r1, w0
	halt

	.align	4
tmr_h:	tstl	r6
	bneq	tmr_1
	movpsl	@#LOG
	mfpr	#ICCS, @#LOG+4
tmr_1:	incl	r6
	cmpl	r6, #3
	blss	tmr_2
	mtpr	#0, #ICCS
tmr_2:	rei
	.align	4
unexp:	movl	#^xBAD, r9
	halt
