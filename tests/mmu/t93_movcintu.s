; t93_movcintu - long MOVC3s with an unaligned source (offsets 3 and 1)
; and an aligned destination, and one with both unaligned; the bench
; requests hardware interrupts (IPL 14, vector 200) all along. Their count
; (R9, those with PSL<FPD> R10) is not compared, but some must come; the
; destinations are, and their ADWC sums (R6-R8).
;@ dump=1A000:40 dump=1BFF0:8 dump=1C000:40 dump=1DFF0:4 dump=1E000:40 dump=1E7F0:8 least=R9:1,R10:1 ignore=PSL
;@ tbirq=1000:4:200:5F3:1 board=skip
	.include "mmsetup.inc"
ICCS	= ^x18
NICR	= ^x19
IPL	= ^x12
test:
	movl	#S0+^x8000, r6			; pages 40-5F: i*7+3
	clrl	r0
fill:	mulb3	#7, r0, r1
	addb3	#3, r1, (r6)+
	aoblss	#^x4000, r0, fill
	movl	#S0+clk_h, @#^xC0
	movl	#S0+dev_h, @#^x200
	clrl	r9
	clrl	@#S0+LOG
	mtpr	#-1000, #NICR			; every 1000 us (50000 clocks)
	mtpr	#^x51, #ICCS			; run, transfer, interrupt enable
	pushl	#0				; to the kernel stack at IPL 0
	pushl	#S0+t93k
	rei
t93k:	movc3	#^x2000, @#S0+^x8003, @#S0+^x1A000
	movc3	#^x2000, @#S0+^x8101, @#S0+^x1C000
	movc3	#^x0800, @#S0+^x8202, @#S0+^x1E001
	mtpr	#^x1F, #IPL
	mtpr	#0, #ICCS
	movl	@#S0+LOG, r10
	movl	#S0+^x1A000, r1
	bsbw	sum
	movl	r3, r6
	movl	#S0+^x1C000, r1
	bsbw	sum
	movl	r3, r7
	movl	#S0+^x1E000, r1
	bsbw	sum
	movl	r3, r8
	halt
; R3 <- the ADWC sum of 2000 bytes at R1
sum:	movl	#^x800, r2
	clrl	r3
sum1:	adwc	(r1)+, r3
	sobgtr	r2, sum1
	adwc	#0, r3
	rsb
	.align	4
dev_h:	incl	r9
	bbc	#27, 4(sp), dev_1
	incl	@#S0+LOG
dev_1:	rei
	.align	4
clk_h:	incl	r9
	bbc	#27, 4(sp), clk_1		; PSL<FPD> in the frame?
	incl	@#S0+LOG
clk_1:	mtpr	#^xC1, #ICCS			; clear the interrupt
	rei
