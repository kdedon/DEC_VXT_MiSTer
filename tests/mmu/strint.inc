; strint.inc - random string instructions in user mode while device interrupts come all the
; time, as t122_strrand. Each interrupt runs strings itself, spoils R0 to R5 before it puts
; them back, and makes a page of the data not valid; the fault makes it valid. The test
; includes this, then has at "ops" what one round does: R6 is a length up to 900, R7 a
; source at 8000 to 8FFF, R8 a target at 9400 to A3FF, R9 below 512, R0 below 8; R6 to R9
; and R0 to R5 may change. It ends with brw next. LOOPS: the rounds.
	.include "mmsetup.inc"
A	= ^x8000				; the strings: 8000 to AFFF
SEED	= ^xB100
RES	= ^xB000
WORK	= S0+^xB200
TRACED	= S0+^xB300			; trace faults, for tests that set PSL<T>
NEXTPG	= S0+^xB304
BADLVL	= S0+^xB308			; interrupts at another level than their vector's
test:
	movl	#S0+int_h, @#^x120
	movl	#S0+tnv_h, @#^x24
	movl	#S0+chmk_h, @#^x40
	movl	#S0+trc_h, @#^x28
	movl	#S0+dv0_h, @#^x200		; the bench's devices
	movl	#S0+dv1_h, @#^x204
	movl	#S0+dv1_h, @#^x208
	movl	#S0+dv3_h, @#^x20C
	movl	#S0+dv4_h, @#^xC0
	clrq	@#TRACED
	clrl	@#BADLVL
	clrl	@#WORK
	mtpr	#^xBC00, #USP
	mtpr	#S0+^xE000, #ISP
	movl	#S0+^xF000, sp
	pushl	#^x03C00000			; user mode, IPL 0
	pushl	#user
	rei
	.align	4
chmk_h:	mtpr	#31, #18
	halt
	.align	4
trc_h:	incl	@#TRACED
	rei
	.align	4
tnv_h:	pushl	r0				; r0, parameter, address, PC, PSL
	extzv	#9, #21, 8(sp), r0
	bisl2	#PTE_V, @#S0+P0PT[r0]
	movl	(sp)+, r0
	addl2	#8, sp
	rei
	.align	4
dv0_h:	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x14
	beql	dv0
	incl	@#BADLVL
dv0:	addl2	#4, sp
	brb	int_h
	.align	4
dv1_h:	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x15
	beql	dv1
	incl	@#BADLVL
dv1:	addl2	#4, sp
	brb	int_h
	.align	4
dv3_h:	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x17
	beql	dv3
	incl	@#BADLVL
dv3:	addl2	#4, sp
	brb	int_h
	.align	4
dv4_h:	movpsl	-(sp)
	cmpzv	#16, #5, (sp), #^x16
	beql	dv4
	incl	@#BADLVL
dv4:	addl2	#4, sp
	brb	int_h
	.align	4
int_h:	pushr	#^x3F
	incl	@#WORK
	bbc	#27, 28(sp), i1			; NEXTPG set: every other time the page a stopped
	blbc	@#NEXTPG, i1			; string needs next
	blbc	@#WORK, i1
	extzv	#9, #21, 4(sp), r1
	cmpl	r1, #^x40
	blss	i1
	cmpl	r1, #^x57
	bgtr	i1
	bicl2	#PTE_V, @#S0+P0PT[r1]
	ashl	#9, r1, r1
	mtpr	r1, #TBIS
i1:
	movl	@#WORK, r0
	bicl3	#^xFFFFFFE8, r0, r1		; page 40 to 57
	addl2	#^x40, r1
	bicl2	#PTE_V, @#S0+P0PT[r1]
	ashl	#9, r1, r1
	mtpr	r1, #TBIS
	movc3	#37, @#S0+start, @#WORK+8
	locc	r0, #30, @#WORK+8
	movc5	#5, @#S0+start, #7, #29, @#WORK+64
	mnegl	#1, r0
	movq	r0, r2
	movq	r0, r4
	popr	#^x3F
	rei

; r0 = a random number below r1, a power of two
rnd:	mull2	#69069, @#SEED
	incl	@#SEED
	extzv	#13, r1, @#SEED, r0
	rsb
user:	movl	#12345, @#SEED
	moval	@#A, r2
	movl	#^xC00, r3
u1:	movl	#19, r1
	bsbw	rnd
	bicl3	#^xFCFCFCFC, r0, (r2)+		; few different bytes
	sobgtr	r3, u1
	clrq	@#RES
	clrq	@#RES+8
	movl	#LOOPS, r11
loop:	movl	#10, r1
	bsbw	rnd
	bicl3	#^x80, r0, r6			; length
	cmpl	r6, #900
	bleq	l1
	movl	#900, r6
l1:	movl	#12, r1
	bsbw	rnd
	addl3	#A, r0, r7			; source: 8000 to 8FFF
	movl	#12, r1
	bsbw	rnd
	addl3	#A+^x1400, r0, r8		; target: 9400 to A3FF
	movl	#9, r1
	bsbw	rnd
	movl	r0, r9
	movl	#3, r1
	bsbw	rnd
	brw	ops
next:	movpsl	r10
	bicl2	#^xFFFFFFF0, r10
	pushl	r5
	cmpzv	#0, #32, r11, #0		; r5 is the next PC in nothing that is kept
	clrl	(sp)
	movl	(sp)+, r5
	xorl2	r10, @#RES
	addl2	r0, @#RES
	xorl2	r1, @#RES
	addl2	r2, @#RES
	xorl2	r3, @#RES
	addl2	r4, @#RES
	addl2	r7, @#RES+4
	xorl2	r8, @#RES+4
	rotl	#5, @#RES, @#RES
	rotl	#3, @#RES+4, @#RES+4
	sobgtr	r11, lp2
	brb	fin
lp2:	brw	loop
; the strings as they are at the end
fin:	moval	@#A, r2
	movl	#^xC00, r3
f1:	xorl2	(r2)+, @#RES+8
	rotl	#1, @#RES+8, @#RES+8
	sobgtr	r3, f1
	movl	#^x77, @#RES+12
	clrq	r0
	clrq	r4
	chmk	#0
