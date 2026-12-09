; t99_edivneg - EDIV of a negative dividend (the borrow of its negation):
; A67C584E into E92B4891'705562C7 gives 414B2E90, remainder C5ABB2E7; and
; three more cases.
;@ dump=8000:10
	.org	^x1000
start:	movl	#^xE000, sp
	movl	#^x8000, r7
	movl	#^xA67C584E, r0
	movl	#^x705562C7, r1
	movl	#^xE92B4891, r2
	ediv	r0, r1, r3, r4
	bsbw	rec
	movl	#^x5983A7B2, r0			; the same magnitudes, positive
	movl	#^x8FAA9D39, r1
	movl	#^x16D4B76E, r2
	ediv	r0, r1, r3, r4
	bsbw	rec
	movl	#^x7FFFFFFF, r0
	movl	#^xFFFFFFFE, r1
	movl	#^x3FFFFFFE, r2
	ediv	r0, r1, r3, r4
	bsbw	rec
	movl	#^xC0000001, r0
	movl	#^x00000005, r1
	movl	#^x1FFFFFFF, r2
	ediv	r0, r1, r3, r4
	bsbw	rec
	halt
rec:	movpsl	r5
	movl	r3, (r7)+
	movl	r4, (r7)+
	movl	r5, (r7)+
	rsb
