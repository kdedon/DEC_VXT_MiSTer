; t92_pushr - PUSHR and POPR with masks of one register, alternate
; registers, R0-R14 (SP pushed as it was before the instruction), POPR of
; SP (it keeps the value popped), a PUSHR whose stack crosses into an
; invalid page and a POPR that reads from one (the instruction restarts
; after the fix-up); then ADWC and SBWC over carry-in, carry-out and
; overflow cases. The stacks and the results are dumped.
;@ dump=8800:100 dump=B000:80 dump=18000:14
;@ page=18004,18018
;@ mask=1800C:FFFFFFF0,18020:FFFFFFF0
	.include "mmsetup.inc"
test:
	movl	#S0+chmk_h, @#S0+^x40
	mtpr	#^x8C00, #USP			; P0 page 46 down
	pushl	#^x03C00000			; user mode, IPL 0
	pushl	#user
	rei
chmk_h:	tstl	(sp)
	bneq	chmk_1
	halt
chmk_1:	bicl2	#PTE_V, @#S0+P0PT+<^x45*4>
	mtpr	#^x8A00, #TBIS
	addl2	#4, sp
	rei
; the P0 page of the logged fault address valid again
fix_p0:	pushl	r0
	movl	-16(r11), r0
	extzv	#9, #21, r0, r0
	bisl2	#PTE_V, @#S0+P0PT[r0]
	movl	(sp)+, r0
	rsb
user:	movl	#^xB000, r9			; results
	movl	sp, r8
	bsbw	setr
	pushr	#^x0001
	pushr	#^x5555
	pushr	#^x2AAA
	pushr	#^x7FFF
	pushr	#0
	movl	sp, (r9)+
	clrl	r0
	clrl	r1
	popr	#^x30FF				; the R0-R14 frame: R0-R7, AP, FP
	movl	sp, (r9)+
	movl	r0, (r9)+
	movl	r7, (r9)+
	movl	ap, (r9)+
	movl	fp, (r9)+
	addl2	#20, sp				; past the rest
	popr	#^x20AA				; the R1, R3 .. R13 frame
	movl	r1, (r9)+
	movl	fp, (r9)+
	addl2	#8, sp
	popr	#^x00FF				; the R0, R2 .. R14 frame
	movl	r0, (r9)+
	movl	r7, (r9)+
	movl	sp, (r9)+
	movl	#^x8A00, (sp)		; the next pop of SP gives this
	popr	#^x4000
	movl	sp, (r9)+
; the stack crosses into page 45 (8A00-8BFF), invalid
	movl	#^x8C08, sp
	bsbw	setr
	chmk	#1				; P0 page 45 invalid
	pushr	#^x3FFF
	movl	sp, (r9)+
; POPR from page 45, invalid again
	chmk	#1
	clrl	r0
	clrl	r5
	popr	#^x0FFF
	movl	sp, (r9)+
	movl	r0, (r9)+
	movl	r5, (r9)+
	movl	r8, sp
; ADWC, SBWC: (a, b, C in) from the table
	moval	@#tab, r6
	movl	#8, r7
ar:	movl	(r6)+, r1
	movl	(r6)+, r2
	movl	(r6)+, r3
	movl	r2, r4
	bicpsw	#^xF
	bispsw	r3
	adwc	r1, r2
	movpsl	(r9)+
	movl	r2, (r9)+
	bicpsw	#^xF
	bispsw	r3
	sbwc	r1, r4
	movpsl	(r9)+
	movl	r4, (r9)+
	sobgtr	r7, ar
	chmk	#0

setr:	movl	#^x10101010, r0
	movl	#^x11111111, r1
	movl	#^x12121212, r2
	movl	#^x13131313, r3
	movl	#^x14141414, r4
	movl	#^x15151515, r5
	movl	#^x16161616, r6
	movl	#^x17171717, r7
	movl	#^x1C1C1C1C, ap
	movl	#^x1D1D1D1D, fp
	movl	#S0+fix_p0, r10
	rsb

	.align	2
tab:	.long	1, 2, 0
	.long	-1, 0, 1
	.long	-1, 1, 1
	.long	^x7FFFFFFF, 0, 1
	.long	^x7FFFFFFF, ^x7FFFFFFF, 1
	.long	^x80000000, ^x80000000, 0
	.long	0, ^x80000000, 1
	.long	5, 3, 1
