; t95_endfetch - an instruction that faults right after one that set the
; condition codes or wrote a register result: the saved PSL has the codes,
; the registers are those the earlier instruction left (two results, an
; autoincrement undone). An instruction after a two-byte opcode. Immediate,
; absolute and displacement operands whose bytes run into the next page,
; valid or not (an I-stream fault on the operand's bytes, restarted).
;@ dump=18000:50 dump=9000:30 page=1807C page=18090 page=180A4 page=180B8 page=180D0 page=180E8
	.include "mmsetup.inc"
PG	= ^x46				; S0+8C00, P0 8C00
test:
	movl	#S0+^x9000, r7			; results
	movl	#S0+^x8C00, r1
	movl	#^x5A5A, (r1)+
	movl	#^x6B6B, (r1)+
	movl	#S0+fix_log, r10
; the codes of CMPL, TSTL, INCL, then a read fault
	bicl2	#PTE_V, @#S0+SPT+<PG*4>
	mtpr	#S0+^x8C00, #TBIS
	cmpl	#1, #2				; N C
	movl	@#S0+^x8C00, (r7)+
	bicl2	#PTE_V, @#S0+SPT+<PG*4>
	mtpr	#S0+^x8C00, #TBIS
	clrl	r0
	tstl	r0				; Z
	movl	@#S0+^x8C04, (r7)+
	bicl2	#PTE_V, @#S0+SPT+<PG*4>
	mtpr	#S0+^x8C00, #TBIS
	movl	#^x7FFFFFFF, r0
	incl	r0				; N V
	movl	@#S0+^x8C00, (r7)+
	movpsl	(r7)+
; a register result, then (Rn)+ of it faults: Rn as the result left it
	bicl2	#PTE_V, @#S0+SPT+<PG*4>
	mtpr	#S0+^x8C00, #TBIS
	movl	#S0+^x8C00, r3
	movl	(r3)+, r5
	movl	r3, (r7)+
	movl	r5, (r7)+
; two register results, the second one used (P0 8C04)
	bicl2	#PTE_V, @#S0+P0PT+<PG*4>
	mtpr	#^x8C00, #TBIS
	movl	#^x18C04, r0
	clrl	r1
	ediv	#^x10000, r0, r4, r3		; R4 = 1, R3 = 8C04
	addl3	(r3)+, #0, r5
	movl	r3, (r7)+
	movl	r4, (r7)+
	movl	r5, (r7)+
; a two-byte opcode, then the next instruction
	mnegl	#1, r2
	clro	r2
	movl	r2, (r7)+
; operands running into the next page, each page invalid
	movl	#S0+^x8C00, r3
	movl	#S0+fix_valid, r10
	bicl2	#PTE_V, @#S0+SPT+<^x29*4>
	bicl2	#PTE_V, @#S0+SPT+<^x2A*4>
	bicl2	#PTE_V, @#S0+SPT+<^x2B*4>
	mtpr	#S0+^x5200, #TBIS
	mtpr	#S0+^x5400, #TBIS
	mtpr	#S0+^x5600, #TBIS
	jmp	@#S0+pg1
back:
	movl	r2, (r7)+
	movl	r6, (r7)+
	movl	r8, (r7)+
	movl	r9, (r7)+
; the next opcode on an invalid page: after a register result, after a
; taken branch, after JMP (the registers and PSL of the fault)
	movl	#S0+fix_log2, r10
	bicl2	#PTE_V, @#S0+SPT+<^x2E*4>
	bicl2	#PTE_V, @#S0+SPT+<^x2F*4>
	bicl2	#PTE_V, @#S0+SPT+<^x30*4>
	mtpr	#S0+^x5C00, #TBIS
	mtpr	#S0+^x5E00, #TBIS
	mtpr	#S0+^x6000, #TBIS
	movl	#7, r1
	movl	#9, r2
	jmp	@#S0+pg4
back2:
	movl	r3, (r7)+
	movl	r4, (r7)+
	movl	r5, (r7)+
	halt

; make the page of the fault valid, then log R3
fix_log2:
	jsb	fix_valid
	movl	r3, (r11)+
	rsb

; make the page valid (S0 and P0), log R3 at the fault
fix_log:
	bisl2	#PTE_V, @#S0+SPT+<PG*4>
	bisl2	#PTE_V, @#S0+P0PT+<PG*4>
	movl	r3, (r11)+
	rsb

	.org	^x51FB
pg1:	movl	#^x12345678, r2			; immediate
	movl	#^x11223344, r6
	jmp	@#S0+pg2
	.org	^x53FC
pg2:	movl	@#S0+^x8C04, r8			; absolute
	jmp	@#S0+pg3
	.org	^x55FD
pg3:	movl	l^4(r3), r9			; displacement
	jmp	@#S0+back
	.org	^x5BFC
pg4:	addl3	r1, r2, r3			; R3 = 10, next opcode at 5C00
	movl	r3, r4
	cmpl	r1, r2
	blss	pg4b
	halt
pg4b:	brw	pg5				; to page 2F
	.org	^x5E10
pg5:	subl3	r1, r2, r3			; R3 = 2
	jmp	@#S0+pg6			; to page 30
	.org	^x6010
pg6:	movl	r3, r5
	jmp	@#S0+back2
