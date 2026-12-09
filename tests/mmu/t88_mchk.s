; t88_mchk - the SOC machine check frame (KA660 TM figure 3-7): byte count
; 10, code (80 read, 82 write), address + 4, internal state 1 (opcode,
; <23:20> 1111, CCR) and 2 (<23:22> 11, <15> VAX CAN'T RESTART on a write,
; <14:12> 111), PC of the instruction, PSL. A read and a write of
; non-existent memory.
;@ noref board=skip
;@ expect=R9:0,R7:2
;@ rtl=18000:00000010,18004:00000080,18008:02000004,1800C:D0F01000,18010:00C07000,18014:0000103C
;@ rtl=18018:00000010,1801C:00000082,18020:02000014,18024:D0F01000,18028:00C0F000,1802C:00001051
LOG	= ^x18000
SCBB	= ^x11

	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x200
	blss	scbfill
	movab	mchk_h+1, @#^x04
	mtpr	#0, #SCBB
	movl	#LOG, r11
	clrl	r7
	clrl	r9
	movab	n1, r8
rd:	movl	@#^x02000000, r0
	movl	#^xBAD, r9
n1:	movab	n2, r8
wr:	movl	r0, @#^x02000010
	movl	#^xBAD, r9
n2:	halt

	.align	4
mchk_h:	incl	r7
	movl	(sp)+, (r11)+			; byte count
	movl	(sp)+, (r11)+			; code
	movl	(sp)+, (r11)+			; address
	movl	(sp)+, (r11)+			; internal state 1
	movl	(sp)+, (r11)+			; internal state 2
	movl	(sp), (r11)+			; PC
	movl	r8, (sp)
	rei
	.align	4
unexp:	movl	#^xBAD, r9
	halt
