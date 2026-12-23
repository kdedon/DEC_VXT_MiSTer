; t119_callsdst - CALLS #n,@(SP)+: the count goes where the procedure pointer was. Stopped
; by the frame's second page not being valid, it must read the pointer again.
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
user:	movl	#S0+fix_p0, r10
	movl	#^xB000, r9
	movl	#^x9010, sp
	pushl	#7
	pushl	#8
	pushal	sub
	chmk	#1
	calls	#2, @(sp)+
	movl	r0, (r9)+
	movl	sp, (r9)+
	movl	#^x9010, sp
	pushl	#5
	pushl	#3
	pushal	sub
	chmk	#1
	calls	#2, @(sp)+
	movl	r0, (r9)+
	movl	sp, (r9)+
	chmk	#0
sub:	.word	^x3C
	mull3	4(ap), 8(ap), r0
	ret
