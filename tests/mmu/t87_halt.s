; t87_halt - the SOC hardware halt procedure: HALT in kernel mode on the
; kernel stack saves PC and PSL (halt code 6) in SAVPC and SAVPSL, the SP
; in KSP, and enters the console ROM at 20040000 with PSL 041F0000 on the
; interrupt stack.
;@ noref board=skip sochalt halt=6
;@ expect=PC:20040000,PSL:041F0000,R14:00003000,SAVPC:00001030,SAVPSL:00030600
ISP	= 4

	.org	^x1000
start:	movl	#^xE000, sp
	mtpr	#^x3000, #ISP			; (on the IS: SP)
	pushl	#^x00030000			; kernel stack, IPL 3
	pushab	kern
	movl	#^x4000, r0
	mtpr	r0, #0				; KSP
	rei
kern:	mtpr	#^x3000, #ISP
	movl	#1, r0
hlt:	halt
