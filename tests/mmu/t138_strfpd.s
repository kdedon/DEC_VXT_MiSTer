; t138_strfpd - CMPC3, CMPC5, LOCC, SKPC, SCANC and SPANC stopped by interrupts at any
; step, with PSL<FPD> set. Two processes in user mode run 84 each, with random lengths
; (0 and 1 often). The device's handler runs all six itself, takes a page of the process's
; data away and asks for a software interrupt, which comes before the instruction goes on,
; runs all six too and changes to the other process. The results must be as without
; interrupts. ERR: a handler found a wrong PSL, PC or result; SEEN: which of the six were
; found with FPD, SEEN2: which twice in the same instruction (bit 0 is opcode 29); at the end
; without CMPC3, LOCC and SKPC, which the pipeline may run to their end itself.
;@ dump=18000:1 dump=3C000:4 dump=40000:4 rtl=18004:16 rtl=18008:16 clocks=40000000
;@ tbirq=4000:5:120:2400:1
	.include "mmsetup.inc"
PCBB	= ^x10
SIRR	= ^x14
ERR	= S0+^x18000
SEEN	= S0+^x18004
SEEN2	= S0+^x18008
LAST	= S0+^x18100			; PC, R11, process of the last one with FPD
COUNT	= S0+^x18110
DONE	= S0+^x18114			; processes that are through
SIXREF	= S0+^x18118
PCB_A	= ^x1C000
PCB_B	= ^x1C100
P0PT_A	= ^x15000
P0PT_B	= ^x16000
A	= ^x8000			; the data: pages 40 to 57
TBL	= ^xAE00
RES	= ^xB000			; page 58, each process has its own
SEED	= ^xB010
CCV	= ^xB014			; the codes before the instruction
test:	clrq	@#ERR
	clrq	@#ERR+8
	clrq	@#LAST
	clrq	@#LAST+8
	clrq	@#DONE
	movl	#S0+int_h+1, @#S0+^x120
	movl	#S0+tnv_h, @#S0+^x24
	movl	#S0+chmk_h, @#S0+^x40
	movl	#S0+soft_h, @#S0+^x88
; the processes' tables: pages 40 to 5F at 38000 and 3D000 less 8000, 40000 less B000
	clrl	r1
pt1:	addl3	#PTE_V+PR_UW, r1, r2
	movl	r2, r3
	cmpl	r1, #^x40
	blss	pt2
	addl2	#^x188, r2
	addl2	#^x1A8, r3
pt2:	movl	r2, @#S0+P0PT_A[r1]
	movl	r3, @#S0+P0PT_B[r1]
	aobleq	#^x5F, r1, pt1
	movl	#S0+PCB_A, r0
	movl	#S0+^xF000, r1
	movl	#S0+P0PT_A, r2
	movl	#12345, r3
	bsbb	pcb
	movl	#S0+PCB_B, r0
	movl	#S0+^xEC00, r1
	movl	#S0+P0PT_B, r2
	movl	#67891, r3
	bsbb	pcb
	bsbw	six
	movl	r0, @#SIXREF
	mtpr	#PCB_A, #PCBB
	ldpctx
	rei
pcb:	movl	r1, (r0)+			; KSP
	clrq	(r0)+
	movl	#^xBE00, (r0)+			; USP
	clrl	r4
pcb1:	movl	r3, (r0)+			; R0 to R13
	aoblss	#14, r4, pcb1
	movl	#user, (r0)+
	movl	#^x03C00000, (r0)+
	movl	r2, (r0)+
	movl	#^x04000060, (r0)+		; P0LR, ASTLVL 4
	movl	#S0+P1PT-<^x1FFF00*4>, (r0)+
	movl	#^x1FFF00, (r0)+
	rsb

	.align	4
tnv_h:	pushl	r0				; r0, parameter, address, PC, PSL
	pushl	r1
	extzv	#9, #21, 12(sp), r0
	mfpr	#P0BR, r1
	bisl2	#PTE_V, (r1)[r0]
	movl	(sp)+, r1
	movl	(sp)+, r0
	addl2	#8, sp
	rei
	.align	4
int_h:	movpsl	-(sp)
	pushr	#^x3F				; R0 to R5, PSL here, PC, PSL
	cmpl	24(sp), #^x04150000
	beql	i1
	bisl2	#1, @#ERR
i1:	bsbw	frame
	bsbw	six
	cmpl	r0, @#SIXREF
	beql	i2
	bisl2	#2, @#ERR
i2:	incl	@#COUNT
	movl	@#COUNT, r0
	bicl3	#^xFFFFFFE8, r0, r1		; page 40 to 57
	addl2	#^x40, r1
	mfpr	#P0BR, r2
	bicl2	#PTE_V, (r2)[r1]
	ashl	#9, r1, r1
	mtpr	r1, #TBIS
	bitl	#1, r0
	beql	i3
	mtpr	#2, #SIRR
i3:	popr	#^x3F
	addl2	#4, sp
	rei
	.align	4
soft_h:	movpsl	-(sp)
	pushr	#^x3F
	bicl3	#^x00C00000, 24(sp), r0		; previous mode kernel or user
	cmpl	r0, #^x00020000
	beql	s1
	bisl2	#4, @#ERR
s1:	bsbb	frame
	bsbw	six
	cmpl	r0, @#SIXREF
	beql	s2
	bisl2	#8, @#ERR
s2:	popr	#^x3F
	addl2	#4, sp
	tstl	@#DONE
	bneq	s3
	svpctx
	bsbb	other
	ldpctx
s3:	rei
other:	mfpr	#PCBB, r0
	xorl2	#^x100, r0
	mtpr	r0, #PCBB
	rsb

; the frame above R0 to R5, the PSL and the return address: with FPD from user mode, its
; PC is at one of the six, or a MOVC5, its codes are those before the instruction
frame:	movl	32(sp), r0			; PC
	movl	36(sp), r1			; PSL
	bbs	#27, r1, f0
	rsb
f0:	bicl3	#^xFFFFFFF0, r1, r2
	bicl2	#^xF, r1
	cmpl	r1, #^x0BC00000
	bneq	f9
	movzbl	(r0), r3
	cmpb	r3, #^x2C
	beql	f9
	cmpl	r2, @#CCV
	beql	f1
	bisl2	#^x10, @#ERR
f1:	subl2	#^x29, r3			; the opcode as a bit
	ashl	r3, #1, r4
	bitl	#^x60017, r4
	bneq	f2
	bisl2	#^x20, @#ERR
f2:	movl	28(sp), r5			; the PSL here: only the device's count
	cmpzv	#16, #5, r5, #^x15
	bneq	f9
	bisl2	r4, @#SEEN
	mfpr	#PCBB, r5
	cmpl	r0, @#LAST
	bneq	f3
	cmpl	r11, @#LAST+4
	bneq	f3
	cmpl	r5, @#LAST+8
	bneq	f3
	bisl2	r4, @#SEEN2
f3:	movl	r0, @#LAST
	movl	r11, @#LAST+4
	movl	r5, @#LAST+8
f9:	rsb

; all six on fixed strings: their registers and codes into R0
six:	clrq	r2
	clrl	r5
	locc	#^x46, #12, @#S0+abc
	bsbb	sixs
	skpc	#^x41, #12, @#S0+abc
	bsbb	sixs
	scanc	#12, @#S0+abc, @#S0+abc-65, #^x8
	bsbb	sixs
	spanc	#12, @#S0+abc, @#S0+abc-65, #^x40
	bsbb	sixs
	cmpc3	#12, @#S0+abc, @#S0+abd
	bsbb	sixs
	cmpc5	#6, @#S0+abc, #^x47, #12, @#S0+abd
	bsbb	sixs
	movl	r5, r0
	rsb
sixs:	movpsl	r4
	bicl2	#^xFFFFFFF0, r4
	addl2	r4, r5
	rotl	#3, r5, r5
	xorl2	r0, r5
	rotl	#3, r5, r5
	addl2	r1, r5
	rotl	#3, r5, r5
	xorl2	r2, r5
	rotl	#3, r5, r5
	addl2	r3, r5
	rsb
abc:	.ascii	"ABCDEFGHIJKL"
abd:	.ascii	"ABCDEFGGGGGH"

; r0 = a random number of r1 bits
rnd:	mull2	#69069, @#SEED
	incl	@#SEED
	extzv	#13, r1, @#SEED, r0
	rsb
; r0 = a length: 0, 1 or up to 700
len:	movl	#10, r1
	bsbb	rnd
	cmpl	r0, #700
	bleq	len1
	extzv	#0, #1, r0, r0
len1:	rsb
user:	movl	r3, @#SEED
	clrq	@#RES
	clrq	@#RES+8
	movc5	#0, (sp), #0, #256, @#TBL
	movb	#^x12, @#TBL+1
	movb	#^x21, @#TBL+3
	movl	#84, r11
loop:	bsbb	len
	movl	r0, r6
	bsbb	len
	movl	r0, r5
	movl	#12, r1
	bsbb	rnd
	addl3	#A, r0, r7			; 8000 to 8FFF
	movl	#12, r1
	bsbb	rnd
	addl3	#A+^x1400, r0, r8		; 9400 to A3FF
	movl	#10, r1
	bsbw	rnd
	movl	r0, r9				; where the byte is that differs
	pushl	r5
	movc5	#0, (sp), #3, #900, (r7)
	movc5	#0, (sp), #3, #1100, (r8)
	movb	#1, (r8)[r9]
	movl	(sp)+, r5
	movl	#4, r1
	bsbw	rnd
	movl	r0, @#CCV
	movq	r6, r2
	movl	r11, r4
	divl3	#6, r11, r0
	mull2	#6, r0
	subl3	r0, r11, r0
	movl	#^x55AA55AA, r1
	casel	r0, #0, #5
c1:	.word	cm3-c1, sca-c1, spa-c1, cm5-c1, loc-c1, skp-c1
	halt
cm3:	bicpsw	#15
	bispsw	@#CCV
	cmpc3	r6, (r7)+, (r8)+
	brb	next
cm5:	bicpsw	#15
	bispsw	@#CCV
	cmpc5	r6, (r7)+, #3, r5, (r8)+
	brb	next
loc:	bicpsw	#15
	bispsw	@#CCV
	locc	#1, r6, (r8)+
	brb	next
skp:	bicpsw	#15
	bispsw	@#CCV
	skpc	#3, r6, (r8)+
	brb	next
sca:	bicpsw	#15
	bispsw	@#CCV
	scanc	r6, (r8)+, @#TBL, #2
	brb	next
spa:	bicpsw	#15
	bispsw	@#CCV
	spanc	r6, (r8)+, @#TBL, #1
next:	movpsl	r10
	bicl2	#^xFFFFFFF0, r10
	xorl2	r10, @#RES
	addl2	r0, @#RES
	rotl	#5, @#RES, @#RES
	xorl2	r1, @#RES
	addl2	r2, @#RES
	rotl	#5, @#RES, @#RES
	xorl2	r3, @#RES
	addl2	r4, @#RES
	xorl2	r5, @#RES+4
	addl2	r7, @#RES+4
	xorl2	r8, @#RES+4
	rotl	#3, @#RES+4, @#RES+4
	incl	@#RES+8
	sobgtr	r11, lp2
	movl	#^x77, @#RES+12
	chmk	#0
lp2:	brw	loop

; a process is through: on with the other, or the end
	.align	4
chmk_h:	mtpr	#31, #18
	addl2	#4, sp
	bbss	#0, @#DONE, fin
	svpctx
	bsbw	other
	ldpctx
	rei
fin:	mtpr	#0, #TBIA
	bicl2	#^x60001, @#SEEN
	bicl2	#^x60001, @#SEEN2
	movl	#S0+^xF000, sp
	clrq	r0
	clrq	r2
	clrq	r4
	clrq	r6
	clrq	r8
	clrq	r10
	clrl	ap
	clrl	fp
	halt
