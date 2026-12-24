; t136_oldwalk - SBR, then P0BR, is written while the prefetch of the CPU looks its page up
; in the old table: a load just before took the page's place in the TB, and the line
; its entry is in out of the cache. Afterwards the page must be the new table's.
;@ dump=18000:80
	.include "mmsetup.inc"
SPT2	= ^x1C000
P0PT2	= ^x1D000
A	= ^x9000			; page 48: at 9000, in the new tables at 9400
AL	= ^x29120			; page 148, the same place in the TB
test:	movl	#S0+^x9F00, sp
	movl	#PTE_V+PR_KW, @#S0+SPT+^x520		; at 0
	movl	#PTE_V+PR_UW+^x10, @#S0+P0PT+^x520	; at 2000
	mtpr	#^x200, #SLR
	mtpr	#^x200, #P0LR
	movc3	#^x800, @#S0+SPT, @#S0+SPT2
	movc3	#^x800, @#S0+P0PT, @#S0+P0PT2
	addl2	#2, @#S0+SPT2+^x120
	addl2	#2, @#S0+P0PT2+^x120
	movl	#S0+LOG, r11
	movl	#SPT2, r7			; first SBR, from system space
	movl	#SPT, r8
	movl	#^xC, r9
	movl	#S0+A, r10
	bsbw	turn
	movl	#S0+P0PT2, r7			; then P0BR, from P0
	movl	#S0+P0PT, r8
	movl	#8, r9
	movl	#A, r10
	bsbw	turn
	clrl	r9
	halt

turn:	clrl	r2				; the place in the page
loop:	movl	#S0+A, r0
	bsbb	code
	movl	#1, ^x1F0(r0)
	movl	#S0+A+^x400, r0
	bsbb	code
	movl	#2, ^x1F0(r0)
	movab	^x20120(r10), r1
	mtpr	#0, #TBIA
	addl3	r10, r2, r4
	jsb	(r4)
	movb	^x1F0(r10), (r11)+		; 2, from the new table
	mtpr	r8, r9
	mtpr	#0, #TBIA
	movb	^x1F0(r10), (r11)+		; and 1
	incl	r2
	cmpl	r2, #40
	bgeq	turned
	brw	loop
turned:	rsb

code:	clrl	r5				; at R0: NOPs, then at R2 the code
nops:	movl	#^x01010101, (r0)[r5]
	aoblss	#30, r5, nops
	addl3	r0, r2, r3
	movl	#^xDA5661D0, (r3)+		; MOVL (R1), R6
	movb	#^x57, (r3)+			; MTPR R7, #SBR or #P0BR
	movb	r9, (r3)+
	movb	#5, (r3)			; RSB
	rsb
