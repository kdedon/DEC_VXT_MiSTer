; t100_edivrestart - EDIV whose remainder write faults (page invalid) and
; whose quotient overwrites the divisor: nothing may be written before the
; fault, the restart divides by 100000 again.
;@ dump=9000:1 dump=A2F8:1
	.include "mmsetup.inc"
test:	movl	#S0+fix_valid, r10
	movl	#S0+^x9000, r8
	movl	#100000, (r8)
	clrl	@#S0+^xA2F8
	bicl2	#PTE_V, @#S0+SPT+<^x51*4>
	mtpr	#S0+^xA200, #TBIS
	ediv	(r8), I^#^x7FFF, (r8), @#S0+^xA2F8
	halt
