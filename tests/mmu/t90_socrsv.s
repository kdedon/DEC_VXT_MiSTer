; t90_socrsv - the SOC cache control register (KA660 TM table 4-1) and the
; reserved processor registers of KA660 TM table 3-3. CCR reads 10 after
; reset; WWP, ENA and DIA read back, FLU reads as zero, <4> as one. The
; category 5 registers 05-07, 0E-0F, 16-17, 2C-36 and 3B-3C read as zero and
; ignore writes; 40 (category 6) is a reserved operand. R7 counts the
; faults, R9 ORs the values read from the reserved registers, R10 counts
; them.
;@ noref board=skip
;@ expect=R7:1,R9:0,R10:14
;@ rtl=18000:00000010,18004:0000001D,18008:00000010,1800C:00000011
;@ rtl=18010:00000014,18014:00000014,18018:00000015,1801C:00000010
;@ rtl=18020:00000001,18024:0000600D
LOG	= ^x18000
SCBB	= ^x11
CCR	= ^x25

	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x200
	blss	scbfill
	movab	resop_h, @#^x18
	mtpr	#0, #SCBB
	movl	#LOG, r11
	clrl	r7
	clrl	r9
	clrl	r10
	mfpr	#CCR, (r11)+			; reset value
	mtpr	#-1, #CCR
	mfpr	#CCR, (r11)+
	mtpr	#0, #CCR
	mfpr	#CCR, (r11)+
	mtpr	#1, #CCR			; the ROM's sequence
	mfpr	#CCR, (r11)+
	mtpr	#2, #CCR
	mtpr	#4, #CCR
	mfpr	#CCR, (r11)+
	mtpr	#6, #CCR
	mfpr	#CCR, (r11)+
	mtpr	#7, #CCR
	mfpr	#CCR, (r11)+
	mtpr	#0, #CCR
	mfpr	#CCR, (r11)+
	movab	bad, r8
	movab	rsv, r6
loop:	movzbl	(r6)+, r2
	beql	done
	movl	#^x5A5A5A5A, r0
	mtpr	#-1, r2
	mfpr	r2, r0
	bisl2	r0, r9
	incl	r10
	brb	loop
done:	movab	f1, r8
	mfpr	#^x40, r0			; category 6
	movl	#^xBAD, r9
f1:	movl	r7, (r11)+
	movl	#^x600D, (r11)+
	halt

rsv:	.byte	^x05, ^x06, ^x07, ^x0E, ^x0F, ^x16, ^x17
	.byte	^x2C, ^x2D, ^x2E, ^x2F, ^x30, ^x31, ^x32, ^x33
	.byte	^x34, ^x35, ^x36, ^x3B, ^x3C, 0

	.align	4
resop_h:
	incl	r7
	movl	r8, (sp)
	rei
	.align	4
unexp:
bad:	movl	#^xBAD, r9
	halt
