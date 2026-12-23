; t124_entryword - the entry word of CALLS and CALLG read as a word at an address
; 2 mod 4, right after a read across a longword whose second longword is ^xC000:
; the read leaves <31:30> of the word's longword set. The frame, the saved
; registers and SP must be as with a clean entry word.
;@ dump=8000:C
	.org ^x1000
start:	movl	#^xE000, sp
	movl	#^x66, r6
	movl	#^x77, r7
	movl	@#^x9002, r1		; across 9000/9004
	calls	#1, sub			; entry word at 2 mod 4
	movl	sp, @#^x8000
	movl	r6, @#^x8004
	movl	r7, @#^x8008
	movl	@#^x9002, r1
	callg	@#^x9100, sub2
	movl	sp, @#^x800C
	movl	r6, @#^x8010
	movl	r7, @#^x8014
	halt
	.align	2
	.word	0
sub:	.word	^xC0			; R6, R7
	movl	4(fp), @#^x8018		; the mask/PSW longword
	movl	(ap), @#^x801C		; the count
	movl	20(fp), @#^x8020	; saved R6
	clrl	r6
	clrl	r7
	ret
	.word	0
sub2:	.word	^xC0
	movl	4(fp), @#^x8024
	movl	20(fp), @#^x8028
	movl	ap, @#^x802C
	clrl	r6
	clrl	r7
	ret
	.org ^x9000
	.long	^x11223344, ^x0000C000
	.org ^x9100
	.long	0
