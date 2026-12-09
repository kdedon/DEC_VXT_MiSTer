; t97_deffast - deferred operands, the operand read or its address taken
; as the pointer arrives: displacement deferred and autoincrement deferred
; of each access type and size, PC-relative deferred, the pointer's
; register used again in the instruction, an operand across a page, and
; faults on the pointer's page and on the operand's (restarted once fixed).
;@ dump=18000:20 dump=9000:40 dump=8C00:10 page=18040
	.include "mmsetup.inc"
test:
	movl	#S0+fix_valid, r10
	movl	#S0+^x9000, r7			; results
	movl	#S0+^x8800, r1			; pointers
	movl	#S0+^x8C00, r2			; operands
	movl	#^x11223344, (r2)
	movl	#^x55667788, 4(r2)
	movl	#^x99AABBCC, 8(r2)
	movl	r2, (r1)
	addl3	#4, r2, 4(r1)
	addl3	#5, r2, 8(r1)
	addl3	#^x1FE, r2, 12(r1)		; 8DFE: across 8DFF/8E00
	movl	#S0+^x9100, 16(r1)		; a write target
; reads of each size
	movl	@0(r1), (r7)+
	movw	@4(r1), (r7)+
	movb	@8(r1), (r7)+
	cvtbl	@8(r1), (r7)+
	movzwl	@w^4(r1), (r7)+
	movl	@l^8(r1), (r7)+
	movl	@12(r1), (r7)+			; across the page boundary
	addl3	@0(r1), @4(r1), (r7)+
; modify, write, address
	movl	r1, r3
	incl	@16(r3)
	addl2	#3, @16(r3)
	movl	#^x6A6A, @16(r3)
	movl	@16(r3), (r7)+
	moval	@4(r1), (r7)+
	pushab	@8(r1)
	movl	(sp)+, (r7)+
; the pointer's register used again
	movl	r1, r4
	movl	@0(r4), r4
	movl	r4, (r7)+
	movl	r1, r4
	addl3	@4(r4), (r4)+, (r7)+
	movl	r4, (r7)+
; autoincrement deferred
	movl	r1, r5
	movl	@(r5)+, (r7)+
	movl	@(r5)+, (r7)+
	movl	r5, (r7)+
	movl	r1, r5
	movab	@(r5)+, (r7)+
	movl	r5, (r7)+
; PC-relative deferred
	brb	pskip
ptr:	.long	S0+^x8C08
ptr2:	.long	S0+^x8C04
pskip:	movl	@ptr, (r7)+
	movl	@b^ptr2, (r7)+
; faults: the operand's page, then the pointer's
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	movl	@4(r1), (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	incl	@0(r1)
	movl	@0(r1), (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x44*4>
	mtpr	#S0+^x8800, #TBIS
	movl	@8(r1), (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x47*4>
	mtpr	#S0+^x8E00, #TBIS
	movl	@12(r1), (r7)+			; the operand's second page
	halt
