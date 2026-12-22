; t103_fieldstep - a bit field in a register whose value the last operand
; specifier changes, by -(Rn), (Rn)+ or @(Rn)+: the field is an operand of its
; own, read before that specifier (SRM chapter 2, "Instruction
; interpretation"). Also with the field going on in R(n+1), either of them
; stepped, and with the register stepped by the first specifier too, which
; does count.
;@ dump=8000:C0
	.org ^x1000
start:	movl	#^xE000, sp
	movl	#^x8000, r11
	movl	#^x9104, r0			; fill the operands' memory
	movl	#^x9200, @#^x9100
	movl	#^x9204, @#^x9104
	movl	#^x9208, @#^x9108
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extv	#0, #3, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extv	#0, #3, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extv	#0, #3, r3, @(r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#0, #3, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#0, #3, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#0, #3, r3, @(r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#0, #3, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#0, #3, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#0, #3, r3, @(r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpzv	#0, #3, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpzv	#0, #3, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpzv	#0, #3, r3, @(r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	ffs	#2, #30, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	ffs	#2, #30, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	ffc	#2, #30, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	ffc	#2, #30, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#20, #25, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#20, #25, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#20, #25, r3, -(r4)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#20, #25, r3, (r4)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#20, #25, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#20, #25, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#20, #25, r3, -(r4)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	cmpv	#20, #25, r3, (r4)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#2, #9, r3, 4(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#2, #9, r3, r3
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9200, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	(r3)+, #9, r3, -(r3)
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9300, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	(r3)+, #7, r3, (r3)+
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	movl	#^x9104, r3
	movl	#^x9104, r4
	movl	#4, r5
	extzv	#2, #9, r3, @#^x9104
	movpsl	(r11)+
	movl	r3, (r11)+
	movl	r4, (r11)+
	bsbw	look
	halt
; the memory operands so far, summed into the log
look:	movl	@#^x9100, r0
	rotl	#3, r0, r0
	xorl2	@#^x9104, r0
	rotl	#3, r0, r0
	xorl2	@#^x9108, r0
	rotl	#3, r0, r0
	xorl2	@#^x9200, r0
	xorl2	@#^x9204, r0
	movl	r0, (r11)+
	movl	#^x9200, @#^x9100
	movl	#^x9204, @#^x9104
	movl	#^x9208, @#^x9108
	clrl	@#^x9200
	clrl	@#^x9204
	clrl	@#^x9300
	rsb
