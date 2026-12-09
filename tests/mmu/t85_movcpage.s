; t85_movcpage - MOVC5 fills and MOVC3 copies over page boundaries, each
; with the TB flushed first (a TB miss on every page) and a page of the
; move invalid: the translation-not-valid fault comes in the middle of the
; move, the fix-up validates the page and the move resumes. Destinations
; aligned and not, the source aligned, unaligned to the destination, and
; overlapping (destination below the source by 4 and by 1, read across the
; invalid page; above it by 4). R0-R5 at each fault (PSL<FPD> set: an
; implementation-specific state) go to 18400, which is not compared.
;@ dump=18000:28 dump=8000:600 dump=AA00:280
;@ page=18004,18018,1802C,18040,18054,18068,1807C,18090
;@ mask=1800C:FFFFFFF0,18020:FFFFFFF0,18034:FFFFFFF0,18048:FFFFFFF0,1805C:FFFFFFF0,18070:FFFFFFF0,18084:FFFFFFF0,18098:FFFFFFF0
	.include "mmsetup.inc"
test:
	movl	#S0+^xA000, r6			; data: pages 50-59
	movl	#^x03020100, r0
pat:	movl	r0, (r6)+
	addl2	#^x04040404, r0
	cmpl	r6, #S0+^xB400
	blssu	pat
	movl	#S0+fix_log, r10
	movl	#S0+^x18400, r8
; fill, destination 8 past a 16-byte boundary, page 41 invalid
	bicl2	#PTE_V, @#S0+SPT+<^x41*4>
	mtpr	#0, #TBIA
	movc5	#0, @#S0+^xA000, #^x5A, #^x500, @#S0+^x8008
	movl	r0, @#S0+^x85F0
	movl	r1, @#S0+^x85F4
	movl	r3, @#S0+^x85F8
; fill, destination unaligned, page 44 invalid, source address below it
	bicl2	#PTE_V, @#S0+SPT+<^x44*4>
	mtpr	#0, #TBIA
	movc5	#0, @#S0+^x1000, #^xC3, #^x300, @#S0+^x8603
; copy, both aligned, destination page 46 invalid
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#0, #TBIA
	movc3	#^x400, @#S0+^xA000, @#S0+^x8A10
; copy, source 1 and destination 3 past a longword, source page 51
; invalid (the source is read across its boundary)
	bicl2	#PTE_V, @#S0+SPT+<^x51*4>
	mtpr	#0, #TBIA
	movc3	#^x3F0, @#S0+^xA001, @#S0+^x8F03
; copy then fill (MOVC5, source shorter), page 4B invalid in the fill
	bicl2	#PTE_V, @#S0+SPT+<^x4B*4>
	mtpr	#0, #TBIA
	movc5	#^x123, @#S0+^xA005, #^x77, #^x345, @#S0+^x9404
	movl	r0, @#S0+^x97F0
	movl	r1, @#S0+^x97F4
	movl	r3, @#S0+^x97F8
; overlapping, destination 4 below the source, source page 56 invalid
	bicl2	#PTE_V, @#S0+SPT+<^x56*4>
	mtpr	#0, #TBIA
	movc3	#^x300, @#S0+^xAB00, @#S0+^xAAFC
; overlapping, destination 4 above the source (a backward move), page 58
; invalid
	bicl2	#PTE_V, @#S0+SPT+<^x58*4>
	mtpr	#0, #TBIA
	movc3	#^x200, @#S0+^xAF00, @#S0+^xAF04
; overlapping, destination 1 below the source, source page 59 invalid
	bicl2	#PTE_V, @#S0+SPT+<^x59*4>
	mtpr	#0, #TBIA
	movc3	#^x200, @#S0+^xB101, @#S0+^xB100
	halt

; validate the page, then save R0-R5 as the fault left them
fix_log:
	jsb	fix_valid
	movl	r0, (r8)+
	movl	r1, (r8)+
	movl	r2, (r8)+
	movl	r3, (r8)+
	movl	r4, (r8)+
	movl	r5, (r8)+
	rsb
