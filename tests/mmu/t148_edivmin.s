; t148_edivmin - EDIV with a quotient of -2**31: FFFFFFFF'00000000 by 2 gives
; 80000000, remainder 0, V clear; and the cases on either side.
;@ dump=8000:18
	.org	^x1000
start:	movl	#^xE000, sp
	movl	#^x8000, r7
	clrl	r1
	movl	#^xFFFFFFFF, r2
	movl	#2, r0
	bsbb	div
	mnegl	#2, r0				; +2**31: overflow
	bsbb	div
	movl	#1, r1				; -2**32+1 by 2: -2**31+1, rem -1
	bsbb	div
	movl	#^x7FFFFFFF, r1			; -2**31-1 by 1: overflow
	movl	#^xFFFFFFFF, r2
	movl	#1, r0
	bsbb	div
	movl	#^x80000000, r1			; -2**31 by 1
	bsbb	div
	movl	#^x80000000, r1			; -2**31-2**32 by 3: overflow
	movl	#^xFFFFFFFE, r2
	movl	#3, r0
	bsbb	div
	halt
div:	bicpsw	#^xF
	ediv	r0, r1, r3, r4
	movpsl	r5
	movl	r3, (r7)+
	movl	r4, (r7)+
	movl	r5, (r7)+
	rsb
