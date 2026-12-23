; t120_callgat - CALLG with its procedure, and the pointer to its argument list, popped:
; the first saved register goes where a popped pointer was. Stopped by the frame's lower
; page not being valid, it must read the pointers again.
;@ dump=18000:A dump=B000:8
;@ page=18004,18018
;@ mask=1800C:FFFFFFF0,18020:FFFFFFF0
	.include "mmsetup.inc"
test:
	movl	#S0+chmk_h, @#S0+^x40
	mtpr	#^x9004, #USP
	pushl	#^x03C00000			; user mode, IPL 0
	pushl	#user
	rei
chmk_h:	tstl	(sp)
	bneq	chmk_1
	halt
chmk_1:	bicl2	#PTE_V, @#S0+P0PT+<^x47*4>
	mtpr	#^x8E00, #TBIS
	addl2	#4, sp
	rei
fix_p0:	bisl2	#PTE_V, @#S0+P0PT+<^x47*4>
	rsb
	.align	2
args:	.long	2, 7, 8
user:	movl	#S0+fix_p0, r10
	movl	#^xB000, r9
	movl	#^x11111111, r5
	movl	#^x9010, sp
	pushal	sub
	chmk	#1
	callg	args, @(sp)+
	movl	r0, (r9)+
	movl	sp, (r9)+
	movl	#^x9010, sp
	pushal	sub
	pushal	args
	chmk	#1
	callg	@(sp)+, @(sp)+
	movl	r0, (r9)+
	movl	sp, (r9)+
	chmk	#0
sub:	.word	^x3C
	mull3	4(ap), 8(ap), r0
	ret
