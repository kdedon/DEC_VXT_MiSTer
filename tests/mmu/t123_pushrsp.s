; t123_pushrsp - PUSHR (SP)+: the first register pushed goes where the mask was.
; Stopped by the lower page not being valid, it must read the mask again.
;@ dump=18000:A dump=B000:4 dump=8FE0:10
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
	movl	#^x02020202, r2
	movl	#^x03030303, r3
	movl	#^x04040404, r4
	movl	#^x05050505, r5
	movl	#^x06060606, r6
	movl	#^x07070707, r7
	movl	#^x08080808, r8
	movl	#^x9010, sp
	pushl	#^x01FC				; R2..R8
	pushl	#^x01FC
	chmk	#1
	pushr	(sp)+				; the lower mask
	movl	sp, (r9)+
	movl	#^x9020, sp
	pushl	#^x0002				; R1, not used
	pushl	#^x0FFC				; R2..R11
	chmk	#1
	pushr	(sp)+
	movl	sp, (r9)+
	chmk	#0
