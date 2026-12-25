; t15_movcint - interval-timer interrupts while a long MOVC3 runs: the
; RTL takes them in the middle of the move (PSL<FPD> set in the frame,
; the instruction resumes after the REI); the move must still be exact.
; The reference simulator does not interrupt inside MOVC3, so the interrupt
; count (R9) and the count of interrupts that saw PSL<FPD> (R10) are not
; compared; there must be some.
;@ dump=1A000:4 dump=1C000:4 dump=1FFF0:4 least=R9:1,R10:1 ignore=PSL
	.include "mmsetup.inc"
ICCS	= ^x18
NICR	= ^x19
IPL	= ^x12
test:
	movl	#S0+clk_h, @#^xC0
	clrl	r9
	clrl	@#S0+LOG
	mtpr	#-100, #NICR			; every 100 us (the SOC: 10 ms, NICR
	movl	#8, r11				; is not there; so eight moves)
	mtpr	#^x51, #ICCS			; run, transfer, interrupt enable
	pushl	#0				; to the kernel stack at IPL 0
	pushl	#S0+t15k			; (IPL 0 is not allowed on the
	rei					; interrupt stack)
t15k:	movc3	#^x6000, @#S0+^x0000, @#S0+^x1A000
	sobgtr	r11, t15k
	mtpr	#^x1F, #IPL
	mtpr	#0, #ICCS
	movl	@#S0+LOG, r10			; interrupts that hit the MOVC3
	halt
	.align	4
clk_h:	incl	r9
	bbc	#27, 4(sp), clk_1		; PSL<FPD> in the frame?
	incl	@#S0+LOG
clk_1:	mtpr	#^xC1, #ICCS			; clear the interrupt
	rei
