; t145_strends - device interrupts at any moment while CMPC3, CMPC5, SCANC, SPANC, LOCC and SKPC
; run over 16,383 bytes: to the last one or the end. The handler runs four of them
; itself. R8 is a sum over registers and codes, the same with any interrupts, with or
; without the pipeline. R9 counts interrupts, R10 those that found PSL<FPD>.
;@ noref board=skip tbirq=3000:5:200:6001:1 clocks=12000000
;@ expect=R8:85521E67 ignore=R9,R10
SCBB	= ^x11
IPL	= ^x12
A	= ^x20000
B	= ^x40000
TBL	= ^x1F000
	.org	^x1000
start:	movl	#^xE000, sp
	mtpr	#0, #SCBB
	movab	dev_h, @#^x200
	clrq	r8
	clrl	r10
	movc5	#0, (sp), #^x20, #^x3FFF, @#A
	movc5	#0, (sp), #^x20, #^x3FFF, @#B
	movc5	#0, (sp), #0, #256, @#TBL
	movb	#1, @#TBL+^x20
	movb	#2, @#TBL+^x21
	movb	#^x21, @#A+^x3FFE
	mtpr	#1, #IPL
	cmpc3	#^x3FFF, @#A, @#B
	bsbb	sum
	cmpc5	#^x3FF0, @#A, #^x20, #^x3FFF, @#B
	bsbb	sum
	scanc	#^x3FFF, @#A, @#TBL, #2
	bsbb	sum
	spanc	#^x3FFF, @#A, @#TBL, #1
	bsbb	sum
	locc	#^x21, #^x3FFF, @#A
	bsbb	sum
	skpc	#^x20, #^x3FFF, @#B
	bsbb	sum
	mtpr	#31, #IPL
	halt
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
	rsb
	.align	4
dev_h:	pushr	#^x3F
	incl	r9
	bbc	#27, 28(sp), d1
	incl	r10
d1:	extzv	#0, #5, r9, r0
	cmpc3	r0, @#A, @#B
	extzv	#0, #5, r9, r0
	scanc	r0, @#A, @#TBL, #2
	extzv	#0, #5, r9, r0
	cmpc5	r0, @#A, #^x20, #30, @#B
	skpc	#^x20, #20, @#A
	popr	#^x3F
	rei
