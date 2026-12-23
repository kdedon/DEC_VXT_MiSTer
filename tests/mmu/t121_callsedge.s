; t121_callsedge - CALLS and CALLG with a frame over a page's end at every place and
; stack alignment: the lower page not valid, or the upper one, with the count, not to
; be written. Masks empty to full, with and without IV and DV; the count,
; its pointer or the procedure's popped. All frames, PSLs and registers go into a sum.
;@ dump=B000:2 clocks=9000000
	.include "mmsetup.inc"
PTEL	= S0+P0PT+<^x47*4>
PTEU	= S0+P0PT+<^x48*4>
test:
	movl	#S0+chmk_h, @#S0+^x40
	mtpr	#^x9040, #USP
	pushl	#^x03C00000			; user mode, IPL 0
	pushl	#user
	rei
chmk_h:	tstl	(sp)
	bneq	c1
	halt
c1:	blbc	(sp), c2
	bicl2	#PTE_V, @#PTEL
	brb	c3
c2:	insv	#^xF, #27, #4, @#PTEU		; user read
c3:	addl2	#4, sp
	mtpr	#0, #TBIA
	rei
fix:	incl	@#S0+^xB004
	bisl2	#PTE_V, @#PTEL
	insv	#4, #27, #4, @#PTEU
	mtpr	#0, #TBIA
	movl	#S0+LOG, r11
	rsb
user:	clrq	@#^xB000			; the sum, faults
	movl	#S0+fix, r10
	movl	#^x02020202, r2
	movl	#^x03030303, r3
	movl	#^x04040404, r4
	movl	#^x05050505, r5
	clrl	r6				; which procedure
u1:	movl	subs[r6], r9
	movl	#^x9000, r8			; the stack pointer
u2:	movl	r8, sp
	chmk	#1
	calls	#2, (r9)
	bsbw	res
	chmk	#2
	calls	#2, (r9)
	bsbw	res
	chmk	#1
	callg	args, (r9)
	bsbw	res
	chmk	#2
	callg	args, (r9)
	bsbw	res
	pushl	r9
	chmk	#1
	calls	#2, @(sp)+
	bsbw	res
	pushl	r9
	chmk	#2
	calls	#2, @(sp)+
	bsbw	res
	pushal	args
	chmk	#1
	calls	@(sp)+, (r9)
	bsbw	res
	pushal	args
	chmk	#2
	calls	@(sp)+, (r9)
	bsbw	res
	pushl	#2
	chmk	#1
	calls	(sp)+, (r9)
	bsbw	res
	pushl	#2
	chmk	#2
	calls	(sp)+, (r9)
	bsbw	res
	addl2	#3, r8
	cmpl	r8, #^x9045
	bgeq	u3
	brw	u2
u3:	incl	r6
	cmpl	r6, #4
	bgeq	u4
	brw	u1
u4:	chmk	#0
	.align	2
args:	.long	2, 17, 18
subs:	.long	s0, s1, s2, s3
; what the call has left, then the same stack pointer again
res:	movl	(sp)+, r7
	movl	sp, r0
	movl	r8, sp
	bsbw	add
	movl	r2, r0
	bsbw	add
	movl	r3, r0
	bsbw	add
	movl	r5, r0
	bsbw	add
	movpsl	r0
	bsbw	add
	jmp	(r7)
add:	rotl	#3, @#^xB000, @#^xB000
	xorl2	r0, @#^xB000
	rsb
; the longwords of the frame go to B010; those above it to align the stack are not written
s0:	.word	0
	movl	#5, @#^xB010
	brw	body
s1:	.word	^x3C
	movl	#9, @#^xB010
	clrq	r2
	clrq	r4
	brw	body
s2:	.word	^xCFFC
	movl	#15, @#^xB010
	clrq	r2
	clrq	r4
	brw	body
s3:	.word	^x8004
	movl	#6, @#^xB010
	clrl	r2
body:	movpsl	r0
	bicl2	#15, r0
	bsbw	add
	movl	ap, r0
	bsbw	add
	movl	(ap), r0
	bsbw	add
	movl	4(ap), r0
	bsbw	add
	movl	fp, r1
b1:	movl	(r1)+, r0
	bsbw	add
	sobgtr	@#^xB010, b1
	ret
