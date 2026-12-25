; t143_strstep - every string instruction that stops with PSL<FPD>, short ones, half of
; them traced, under interrupts and page faults. With FPDIRQ set the bench interrupts each
; one again as soon as it goes on: it must do a step first or never ends. Every other
; interrupt takes away the page the string needs next. The trace faults are counted,
; one for each traced instruction however often it stopped.
;@ dump=18000:10 dump=B000:4 dump=B300:1 clocks=60000000
;@ tbirq=4000:5:120:5F3:4
LOOPS	= 99
	.include "strint.inc"
ops:	movl	#1, @#^xB304			; NEXTPG
	bicl2	#^xFFFFFFC0, r6			; 0 to 63 bytes
	bicl2	#^xFFFFFFC0, r9
	divl3	#11, r11, r1
	mull2	#11, r1
	subl3	r1, r11, r1			; the opcodes in turn
	movl	r1, r10
	bbc	#1, r0, o0
	bispsw	#^x10
o0:	casel	r10, #0, #10
ctab:	.word	c0-ctab, c1-ctab, c2-ctab, c3-ctab, c4-ctab, c5-ctab
	.word	c6-ctab, c7-ctab, c8-ctab, c9-ctab, c10-ctab
c0:	movc3	r6, (r7), (r8)
	brw	stop
c1:	movc3	r6, (r7), 5(r7)			; backwards
	brw	stop
c2:	movc5	r6, (r7), #3, r9, (r8)
	brw	stop
c3:	movc3	r6, (r7), (r8)
	cmpc3	r6, (r7), (r8)
	brw	stop
c4:	movc5	r6, (r7), #2, r9, (r8)
	cmpc5	r6, (r7), #2, r9, (r8)
	brw	stop
c5:	movc5	#0, (r7), #1, r6, (r7)
	scanc	r6, (r7), tab, #8
	brw	stop
c6:	movc5	#0, (r7), #1, r6, (r7)
	spanc	r6, (r7), tab, #2
	brw	stop
c7:	movc5	#0, (r7), #1, r6, (r7)
	locc	#2, r6, (r7)
	skpc	#1, r6, (r7)
	brw	stop
c8:	movc5	#0, (r7), #1, #72, (r7)		; found late, after long partial matches
	movc5	#0, (r8), #1, #64, (r8)
	movb	#2, 71(r7)
	movb	#2, 63(r8)
	matchc	#64, (r8), #72, (r7)
	brw	stop
c9:	movtuc	r6, (r7), #9, tab, r9, (r8)
	brw	stop
c10:	crc	crct, #-1, r6, (r7)
stop:	bicpsw	#^x10
	brw	next
tab:	.byte	5, 6, 7, 8, 5, 6, 7, 8
	.align	2
crct:	.long	^x00000000, ^x1DB71064, ^x3B6E20C8, ^x26D930AC, ^x76DC4190, ^x6B6B51F4, ^x4DB26158, ^x5005713C
	.long	^xEDB88320, ^xF00F9344, ^xD6D6A3E8, ^xCB61B38C, ^x9B64C2B0, ^x86D3D2D4, ^xA00AE278, ^xBDBDF21C
