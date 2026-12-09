; t84_socipr - the SOC processor registers (KA660 TM table 3-3, KA48
; names): what reads back after a write, the registers that are not
; implemented (read as zero, writes ignored) and the ones that do not exist
; (reserved operand fault; the VAX 8600 ones among them). The log gets the
; value read; R7 counts the faults.
;@ noref board=skip
;@ expect=R7:6,R9:0
;@ rtl=18000:1400000E,18004:00000040,18008:00000000,1800C:0000001D,18010:00000010
;@ rtl=18014:00000000,18018:00000000,1801C:00000000,18020:12345678,18024:87654321
;@ rtl=18028:04000600,1802C:00000000,18030:00000000,18034:00000000,18038:00000000
;@ rtl=1803C:00000000,18040:00000000,18044:0000600D
LOG	= ^x18000
SCBB	= ^x11

	.org	^x1000
start:	movl	#^xE000, sp		; interrupt stack (PSL<IS> is set)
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
	mfpr	#^x3E, (r11)+			; SID: SOC
	mtpr	#^x40, #^x18			; ICCS: IE only
	mfpr	#^x18, (r11)+
	mtpr	#0, #^x18
	mfpr	#^x18, (r11)+
	mtpr	#-1, #^x25			; CCR: <3:2,0>, <4> set
	mfpr	#^x25, (r11)+
	mtpr	#0, #^x25
	mfpr	#^x25, (r11)+
	mtpr	#-1, #^x26			; MCESR
	mfpr	#^x26, (r11)+
	mtpr	#-1, #^x27			; CAER
	mfpr	#^x27, (r11)+
	mtpr	#-1, #^x28			; ACCS
	mfpr	#^x28, (r11)+
	mtpr	#^x12345678, #^x29		; CONISP
	mfpr	#^x29, (r11)+
	mtpr	#^x87654321, #^x2A		; SAVPC
	mfpr	#^x2A, (r11)+
	mtpr	#^x04000600, #^x2B		; SAVPSL
	mfpr	#^x2B, (r11)+
	mtpr	#-1, #^x19			; NICR
	mfpr	#^x19, (r11)+
	mfpr	#^x1A, (r11)+			; ICR
	mtpr	#-1, #^x1B			; TODR
	mfpr	#^x1B, (r11)+
	mtpr	#-1, #^x20			; RXCS
	mfpr	#^x20, (r11)+
	mtpr	#-1, #^x23			; TXDB
	mfpr	#^x22, (r11)+			; TXCS
	mtpr	#-1, #^x7F			; PCSTS
	mfpr	#^x7F, (r11)+
	mtpr	#-1, #^x37			; IORESET
	movab	f1, r8
	mtpr	#0, #^x3E			; SID: read only
	movl	#^xBAD, r9
f1:	movab	f2, r8
	mtpr	#0, #^x40			; 8600 PAMACC
	movl	#^xBAD, r9
f2:	movab	f3, r8
	mtpr	#0, #^x4A			; 8600 EHSR
	movl	#^xBAD, r9
f3:	movab	f4, r8
	mfpr	#^x42, r0			; 8600 CSWP
	movl	#^xBAD, r9
f4:	movab	f5, r8
	mfpr	#^x14, r0			; SIRR: write only
	movl	#^xBAD, r9
f5:	movab	f6, r8
	mfpr	#^x3F, r0			; TBCHK: write only
	movl	#^xBAD, r9
f6:	movl	#^x600D, (r11)+
	halt

	.align	4
resop_h:
	incl	r7
	movl	r8, (sp)
	rei
	.align	4
unexp:	movl	#^xBAD, r9
	halt
