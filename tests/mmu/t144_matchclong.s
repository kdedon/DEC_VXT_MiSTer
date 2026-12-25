; t144_matchclong - MATCHC with an 8,000-byte object found after 100 bytes, under a
; device interrupt every 7,600 clocks: the comparison at the place it is found takes
; longer than that, so a MATCHC that starts it again at each interrupt never ends.
; R9 counts interrupts, R10 those that found PSL<FPD>.
;@ tbirq=3000:5:200:1DB0 clocks=4000000 ignore=R9,R10
SCBB	= ^x11
IPL	= ^x12
OBJ	= ^x20000
SRC	= ^x30000
	.org	^x1000
start:	movl	#^xE000, sp
	mtpr	#0, #SCBB
	movab	dev_h, @#^x200
	clrq	r9
	movc5	#0, (sp), #^x41, #8000, @#OBJ
	movc5	#0, (sp), #^x42, #100, @#SRC
	movc5	#0, (sp), #^x41, #8000, @#SRC+100
	mtpr	#1, #IPL
	bispsw	#^xF
	matchc	#8000, @#OBJ, #8200, @#SRC
	movpsl	r11
	mtpr	#31, #IPL
	halt
	.align	4
dev_h:	incl	r9
	bbc	#27, 4(sp), d1
	incl	r10
d1:	rei
