; t27_ipr - the architectural processor registers outside memory
; management (SRM 5.2.2 and 6.2): SISR keeps <15:1> and reads back; a
; write to SID (read only) and reads of SIRR and TBIS (write only) are
; reserved operand faults. The log gets the value read, or 5E5E5E5E for a
; fault; R7 counts the faults. The 8600's own registers are not on the
; SOC.
;@ dump=18000:8
	.include "mmsetup.inc"
SISR	= ^x15
test:
	movl	#S0+resop_h2, @#^x18
	clrl	r7
	mtpr	#^xFFFF, #SISR			; <15:1>, at IPL 1F nothing is taken
	mfpr	#SISR, (r11)+
	mtpr	#0, #SISR
	mfpr	#SISR, (r11)+
	movab	q1, r8
	mtpr	#0, #^x3E			; SID: read only
	movl	#^x600D, (r11)+
q1:	movab	q2, r8
	mfpr	#^x14, r0			; SIRR: write only
	movl	r0, (r11)+
q2:	movab	q3, r8
	mfpr	#^x3A, r0			; TBIS: write only
	movl	r0, (r11)+
q3:	movl	#^xE0D, (r11)+
	halt
	.align	4
resop_h2:
	incl	r7
	movl	#^x5E5E5E5E, (r11)+
	movl	r8, (sp)			; resume after the faulting instruction
	rei
