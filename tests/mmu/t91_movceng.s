; t91_movceng - MOVC3/MOVC5 forward copies of 16 bytes or more: source
; offsets 0-3 against an aligned destination, an unaligned destination,
; a destination page and a source page that become invalid part way (the
; move resumes after the fix-up), forward moves whose source lies inside
; the destination, and MOVC5 with srclen below and above dstlen. Each move
; logs R0-R5 and the PSL at B000 on; the destinations are dumped.
;@ dump=9000:400 dump=B000:80 dump=18000:14
;@ page=18004,18018
;@ mask=1800C:FFFFFFF0,18020:FFFFFFF0
	.include "mmsetup.inc"
test:
	movl	#S0+^x8000, r6			; pages 40-47: i*7+3
	clrl	r0
fill:	mulb3	#7, r0, r1
	addb3	#3, r1, (r6)+
	aoblss	#^x1000, r0, fill
	movl	#S0+^xB000, r9			; the log
	movl	#S0+fix_valid, r10
; source offsets 0-3, aligned destination
	clrl	r7
offs:	ashl	#9, r7, r8
	addl2	#S0+^x9000, r8
	addl3	#S0+^x8000, r7, r6
	movc3	#^x123, (r6), (r8)
	bsbw	log
	aobleq	#3, r7, offs
; unaligned destination
	movc3	#^x55, @#S0+^x8102, @#S0+^x9801
	bsbw	log
; the destination's second page (9C00) invalid: the fault comes in the
; copy, after 9B00-9BFF are written
	bicl2	#PTE_V, @#S0+SPT+<^x4E*4>
	mtpr	#S0+^x9C00, #TBIS
	movc3	#^x180, @#S0+^x8203, @#S0+^x9B00
	bsbw	log
; the source's second page (8C00) invalid
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	movc3	#^x100, @#S0+^x8B71, @#S0+^x9D00
	bsbw	log
; the source inside the destination
	movc3	#^x60, @#S0+^x8300, @#S0+^x9E00
	movc3	#^x40, @#S0+^x9E04, @#S0+^x9E00
	bsbw	log
	movc3	#^x60, @#S0+^x8301, @#S0+^x9E80
	movc3	#^x41, @#S0+^x9E81, @#S0+^x9E80
	bsbw	log
; MOVC5: source shorter, then longer
	movc5	#^x45, @#S0+^x8001, #^xA5, #^x60, @#S0+^x9F00
	bsbw	log
	movc5	#^x90, @#S0+^x8002, #^x5A, #^x48, @#S0+^x9F80
	bsbw	log
	halt

log:	movl	r0, (r9)+
	movl	r1, (r9)+
	movl	r2, (r9)+
	movl	r3, (r9)+
	movl	r4, (r9)+
	movl	r5, (r9)+
	movpsl	(r9)+
	movl	#^x11111111, r4
	movl	#^x22222222, r5
	rsb
