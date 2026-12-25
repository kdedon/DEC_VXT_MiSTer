; t146_strirq - device interrupts at any moment while strings run, up to 65,535 bytes for
; LOCC and SKPC, the length of some in the memory they store into. The handler runs
; strings itself. R8 is a sum over all registers, codes and bytes the strings
; leave: with any interrupts, with or without the pipeline, it must be the same.
; R9 counts interrupts, R10 those that found PSL<FPD>.
;@ noref board=skip tbirq=3000:5:200:1D01:1 clocks=30000000
;@ expect=R7:0,R8:5FB1CFD6 ignore=R9,R10
SCBB	= ^x11
IPL	= ^x12
A	= ^x20000
B	= ^x30000
	.org	^x1000
start:	movl	#^xE000, sp
	mtpr	#0, #SCBB
	movab	dev_h, @#^x200
	clrq	r8
	clrl	r10
	movl	#^x1234567, r6
	movl	#A, r1			; the source: 16 KB of numbers without a zero byte
	movl	#4096, r0
fill:	mull2	#69069, r6
	incl	r6
	bisl3	#^x01010101, r6, (r1)+
	sobgtr	r0, fill
	movc5	#0, (sp), #^x20, #^xFFFF, @#^x40000
	movc5	#0, (sp), #^x20, #^xFFFF, @#^x4FFFF
	movl	#7, r7
	mtpr	#1, #IPL
loop:	mull2	#69069, r6
	incl	r6
	extzv	#4, #12, r6, r11	; a length, both starts
	extzv	#17, #4, r6, r4
	extzv	#22, #4, r6, r5
	movab	A[r4], r4
	movab	B[r5], r5
	pushr	#^x70
	movc3	r11, (r4), (r5)
	bsbw	sum
	movq	(sp), r4
	cmpc3	r11, (r4), (r5)
	bsbw	sum
	movq	(sp), r4
	ashl	#-1, r11, r0
	movc5	r0, (r4), #^x5A, r11, 1(r5)
	bsbw	sum
	movq	(sp), r4
	bsbw	bytes
	movq	(sp), r4
	movw	r11, 2(r5)		; its size in a block to be cleared
	movab	2(r5), 4(r5)
	movc5	#0, (sp), #0, @4(r5), (r5)
	bsbw	sum
	movq	(sp), r4
	movw	r11, 2(r5)
	movl	r4, 4(r5)
	movc3	2(r5), @4(r5), (r5)	; its size and source too
	bsbw	sum
	movq	(sp), r4
	bsbw	bytes
	movq	(sp)+, r4
	moval	(sp)+, r0
	locc	#0, r11, (r4)+
	bsbb	sum
	cmpl	r7, #1
	bneq	nxt
	skpc	#^x20, #^xFFFF, @#^x40001
	bsbb	sum
	locc	#^x21, #^xFFFF, @#^x40002
	bsbb	sum
nxt:	sobgtr	r7, more
	mtpr	#31, #IPL
	halt
more:	brw	loop
; codes and R0 to R5 into the sum
sum:	movpsl	-(sp)
	bicl2	#^xFFFFFFF0, (sp)
	addl2	(sp)+, r8
	rotl	#3, r8, r8
	addl2	r0, r8
	rotl	#3, r8, r8
	addl2	r1, r8
	rotl	#3, r8, r8
	addl2	r2, r8
	rotl	#3, r8, r8
	addl2	r3, r8
	rotl	#3, r8, r8
	addl2	r4, r8
	addl2	r5, r8
	rsb
; the target's 4,112 bytes into the sum
bytes:	movl	#B, r1
	movl	#1028, r0
b1:	rotl	#1, r8, r8
	addl2	(r1)+, r8
	sobgtr	r0, b1
	rsb
	.align	4
dev_h:	pushr	#^x3F
	incl	r9
	bbc	#27, 28(sp), d1
	incl	r10
d1:	extzv	#0, #9, r9, r0
	movc3	r0, @#A, @#^x51000
	locc	#0, #300, @#A
	popr	#^x3F
	rei
