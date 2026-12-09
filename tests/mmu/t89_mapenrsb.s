; t89_mapenrsb - MTPR #1,#MAPEN with an RSB in the same longword, at an
; address that is not mapped once MAPEN is set (P0 page 8 invalid). The RSB
; was fetched with the MTPR and still executes (CVAX; the VXT V2.1 system
; image ends its mapping set-up so). It returns to S0, through a stack on a
; P0 page mapped to itself. The RTL used to empty the instruction queue on
; every MTPR, refetch the RSB through P0 and take a translation-not-valid
; fault (R9 = 0BAD).
S0	= ^x80000000
SPT	= ^x10000
P0PT	= ^x12000
PTE_V	= ^x80000000
PR_KW	= ^x10000000
SBR	= ^xC
SLR	= ^xD
P0BR	= 8
P0LR	= 9
P1LR	= ^xB
SCBB	= ^x11
MAPEN	= ^x38
TBIA	= ^x39

	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movl	#S0+unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x200
	blss	scbfill
	mtpr	#0, #SCBB
	movl	#SPT, r0			; S0 pages 0-FF -> physical 0-FF
	movl	#PTE_V+PR_KW, r1
sptfill:
	movl	r1, (r0)+
	incl	r1
	cmpl	r0, #SPT+^x400
	blss	sptfill
	movl	#P0PT, r0			; P0 the same, but page 8
	movl	#PTE_V+PR_KW, r1
p0fill:
	movl	r1, (r0)+
	incl	r1
	cmpl	r0, #P0PT+^x400
	blss	p0fill
	clrl	@#P0PT+<8*4>
	mtpr	#SPT, #SBR
	mtpr	#^x100, #SLR
	mtpr	#S0+P0PT, #P0BR
	mtpr	#^x100, #P0LR
	mtpr	#^x200000, #P1LR
	mtpr	#0, #TBIA
	clrl	r9
	pushl	#S0+mapped
	jmp	@#go

	.org	^x1100
go:	mtpr	#1, #MAPEN			; 3 bytes, then the RSB
	rsb

mapped:	movl	#^x600D, r5
	movl	sp, r6
	halt

unexp:	movl	#^x0BAD, r9
	movl	(sp), r7
	movl	4(sp), r8
	halt
