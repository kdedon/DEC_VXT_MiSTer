; t153_edivmin - EDIV where the quotient is -2**31 or next to it, both signs of divisor
; and dividend, operands in registers and in memory, quotient and remainder in the same
; register, a divisor of 0 and of -2**31, and the overflow trap (R11 counts): it must not
; come for -2**31.
;@ dump=8000:300 clocks=2000000
	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r11
	movab	arith, @#^x34
	mtpr	#0, #^x11
	movl	#^x8000, r7
	moval	tab, r10
loop:	movl	(r10)+, r0			; divisor
	movq	(r10)+, r1			; dividend
	bicpsw	#^x2F
	ediv	r0, r1, r3, r4
	movpsl	(r7)+
	movq	r3, (r7)+
	bicpsw	#^x2F
	ediv	-12(r10), -8(r10), (r7), 4(r7)	; memory
	movpsl	8(r7)
	addl2	#12, r7
	bicpsw	#^x2F
	ediv	r0, r1, r5, r5
	movpsl	(r7)+
	movl	r5, (r7)+
	movq	r1, r3
	ediv	r0, r3, r3, r4			; over the dividend
	movq	r3, (r7)+
	movl	r0, r3
	ediv	r3, r1, r3, r4			; over the divisor
	movq	r3, (r7)+
	bispsw	#^x20
	ediv	r0, r1, r3, r4
	nop
	bicpsw	#^x20
	movl	r11, (r7)+
	cmpl	r10, #tabe
	blssu	lp1
	halt
lp1:	brw	loop
	.align	4
arith:	addl3	r11, (sp)+, r11
	incl	r11
	rei
	.align	2
tab:	.long	2, 0, ^xFFFFFFFF			; -2**31 exactly
	.long	-2, 0, 1
	.long	3, ^x7FFFFFFF, ^xFFFFFFFE		; and a remainder
	.long	-3, ^x80000001, 1
	.long	-3, ^x80000002, 1			; the largest remainder
	.long	-3, ^x80000003, 1			; one more: overflow
	.long	2, ^xFFFFFFFF, ^xFFFFFFFE
	.long	2, ^xFFFFFFFE, ^xFFFFFFFE		; overflow
	.long	2, 0, 1					; +2**31: overflow
	.long	-2, 0, ^xFFFFFFFF
	.long	2, ^xFFFFFFFF, 0			; 2**31 - 1
	.long	-2, ^xFFFFFFFF, 0
	.long	-1, ^x80000000, 0
	.long	1, ^x80000000, ^xFFFFFFFF
	.long	1, ^x7FFFFFFF, ^xFFFFFFFF		; overflow
	.long	^x80000000, 0, ^x40000000
	.long	^x80000000, ^x7FFFFFFF, ^x40000000
	.long	^x80000000, ^x80000000, ^x40000000	; overflow
	.long	^x80000000, 0, ^xC0000000		; overflow
	.long	^x80000000, 1, ^xC0000000
	.long	^x80000000, 0, ^x80000000		; overflow
	.long	^x7FFFFFFF, ^x80000000, ^xC0000000
	.long	^x7FFFFFFF, ^x7FFFFFFF, ^xC0000000
	.long	0, 0, ^x80000000			; divisor 0
	.long	0, 5, 0
	.long	0, 0, ^xFFFFFFFF
	.long	-7, 12, 3
tabe:	.long	0
