; t101_quadrestart - an in-place ASHQ whose result crosses into a
; read-only page (made writable by the handler): nothing may be written
; before the fault, the restart shifts once.
;@ dump=89F8:4
	.include "mmsetup.inc"
test:	movl	#S0+fix_kw, r10
	movl	#^x11111111, @#S0+^x89FC
	movl	#^x01111111, @#S0+^x8A00
	bicl2	#^x78000000, @#S0+SPT+<^x45*4>
	bisl2	#PR_KR, @#S0+SPT+<^x45*4>
	mtpr	#S0+^x8A00, #TBIS
	ashq	#4, @#S0+^x89FC, @#S0+^x89FC
	halt
