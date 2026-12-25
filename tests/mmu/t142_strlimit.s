; t142_strlimit - MOVC3, CMPC3, MOVC5 at 4094 to 4097 bytes, the longest the pipeline
; runs itself and the first it hands over, at four alignments; MOVC3 also to its own
; last byte and right behind it. Each step logs a sum over codes, R0 to R5 and memory.
;@ dump=18000:60 clocks=60000000
A	= ^x20000
B	= ^x30000
PS	= ^x17000
	.org	^x1000
start:	movl	#^xE000, sp
	movl	#^x18000, r11
	clrl	r9
	clrl	r10
case:	movl	#A, r1				; fresh data
	movl	#^x1234567, r2
fill:	addl2	#^x6A09E667, r2
	rotl	#7, r2, r2
	movl	r2, (r1)+
	cmpl	r1, #A+^x2020
	blssu	fill
	movl	#B, r1
fil2:	mnegl	r1, (r1)+
	cmpl	r1, #B+^x1020
	blssu	fil2
	extzv	#0, #2, r10, r6
	addl2	#4094, r6			; the length
	ashl	#-2, r10, r0
	movzbl	srct[r0], r7
	movzbl	dstt[r0], r8
	addl2	#A+8, r7
	addl2	#B+8, r8
	bispsw	#^xF
	movc3	r6, (r7), (r8)
	movpsl	@#PS
	jsb	sumb
	bispsw	#^xF
	cmpc3	r6, (r7), (r8)			; equal
	movpsl	@#PS
	jsb	sum0
	addl3	r8, r6, r0
	xorb2	#^x80, -(r0)			; the last byte differs
	bispsw	#^xF
	cmpc3	r6, (r7), (r8)
	movpsl	@#PS
	jsb	sum0
	subl3	#3, r6, r0
	bispsw	#^xF
	movc5	r0, (r7), #^xA5, r6, (r8)	; three bytes of fill
	movpsl	@#PS
	jsb	sumb
	addl3	r7, r6, r0
	decl	r0
	bispsw	#^xF
	movc3	r6, (r7), (r0)			; one byte in common
	movpsl	@#PS
	jsb	suma
	addl3	r7, r6, r0
	bispsw	#^xF
	movc3	r6, (r7), (r0)			; none
	movpsl	@#PS
	jsb	suma
	incl	r10
	cmpl	r10, #16
	bgequ	done
	brw	case
done:	halt
suma:	jsb	regs
	movl	#A+^xF00, r1
	brb	mem
sumb:	jsb	regs
	movl	#B, r1
mem:	addl3	#^x1120, r1, r2
mem1:	rotl	#1, r9, r9
	xorl2	(r1)+, r9
	cmpl	r1, r2
	blssu	mem1
	movl	r9, (r11)+
	rsb
sum0:	jsb	regs
	movl	r9, (r11)+
	rsb
regs:	rotl	#1, r9, r9
	xorl2	@#PS, r9
	rotl	#1, r9, r9
	xorl2	r0, r9
	rotl	#1, r9, r9
	xorl2	r1, r9
	rotl	#1, r9, r9
	xorl2	r2, r9
	rotl	#1, r9, r9
	xorl2	r3, r9
	rotl	#1, r9, r9
	xorl2	r4, r9
	rotl	#1, r9, r9
	xorl2	r5, r9
	rsb
srct:	.byte	0, 1, 5, 3
dstt:	.byte	0, 0, 2, 6
