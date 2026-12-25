; t147_strdrop - a device request withdrawn while a string instruction stops
; for it (after the CPU saw it, before the level and vector are read). The
; string must resume with the right result, or a spurious interrupt come at
; the device's level and vector; never SCB 80 at IPL 0. The bench withdraws
; each request a few clocks after it came; the varying period takes every
; phase to the strings' byte loops. R6 counts device interrupts, R7 those at
; a wrong level, R9 unexpected vectors (80 and R8 the PSL: SCB 80); R10 sums
; the string results.
;@ board=skip tbirq=800:5:200:B3:1 tbdrop=6 clocks=30000000
;@ ignore=R6
SCBB	= ^x11
IPL	= ^x12
A	= ^x8000
B	= ^x9000
N	= 333
	.org	^x1000
start:	movl	#^xE000, sp		; interrupt stack (PSL<IS> is set)
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	scbfill
	movab	dev_h, @#^x200
	movab	sw0_h, @#^x80
	mtpr	#0, #SCBB
	movl	#A, r1			; the source: bytes 0 to 7F
	clrl	r0
fill:	bicb3	#^x80, r0, (r1)+
	aoblss	#^x400, r0, fill
	movb	#^xAB, @#A+350
	clrl	r6
	clrl	r7
	clrl	r8
	clrl	r9
	clrl	r10
	movl	#60, r11
	mtpr	#1, #IPL			; (on the IS: IPL above 0 for REI)
loop:	movc5	#0, (sp), #0, #N, @#B
	movc3	#N, @#A, @#B
	bsbw	sum
	movb	#^xFF, @#B+300
	cmpc3	#N, @#A, @#B
	bsbw	sum
	locc	#^xAB, #400, @#A
	bsbw	sum
	locc	#^xFF, #N, @#B
	bsbw	sum
	sobgtr	r11, loop
	mtpr	#31, #IPL
	halt
sum:	addl2	r0, r10
	rotl	#3, r10, r10
	addl2	r1, r10
	rotl	#3, r10, r10
	addl2	r2, r10
	rotl	#3, r10, r10
	addl2	r3, r10
	rotl	#3, r10, r10
	rsb

	.align	4
dev_h:	incl	r6
	pushl	r0
	movpsl	r0
	extzv	#16, #5, r0, r0
	cmpl	r0, #^x15
	beql	dev_ok
	incl	r7
dev_ok:	movl	(sp)+, r0
	rei
	.align	4
unexp:	incl	r9
	mtpr	#31, #IPL
	halt
	.align	4
sw0_h:	movpsl	r8
	movl	#^x80, r9
	mtpr	#31, #IPL
	halt
