; t100_decbad - decimal instructions on strings with invalid digits and signs.
; The results are unpredictable, but every instruction must end (DIVP did not:
; its quotient digit had no limit). R11 counts the rounds down.
;@ noref clocks=8000000
;@ expect=R11:0
	.org	^x1000
start:	movl	#^x100000, sp
	mtpr	#^x8000, #17
	moval	trap, @#^x8034
	movl	#^x1234567, r9
	movl	#60, r11
loop:	movl	#7, r8
	moval	@#^x9000, r7
fill:	mull2	#69069, r9
	incl	r9
	ashl	#-7, r9, (r7)+
	sobgeq	r8, fill
	divp	#7, @#^x9000, #11, @#^x9008, #11, @#^x9040
	divp	#1, @#^x9001, #31, @#^x9002, #31, @#^x9040
	divp	#15, @#^x9010, #15, @#^x9018, #15, @#^x9040
	mulp	#7, @#^x9000, #11, @#^x9008, #15, @#^x9040
	addp6	#7, @#^x9000, #11, @#^x9008, #15, @#^x9040
	subp6	#7, @#^x9000, #11, @#^x9008, #15, @#^x9040
	cmpp4	#7, @#^x9000, #11, @#^x9008
	ashp	#3, #7, @#^x9000, #5, #15, @#^x9040
	ashp	#-3, #7, @#^x9000, #5, #15, @#^x9040
	cvtpl	#9, @#^x9000, r6
	cvtps	#7, @#^x9000, #9, @#^x9040
	sobgtr	r11, more
	halt
more:	brw	loop
	.align	2
trap:	addl2	#4, sp
	rei
