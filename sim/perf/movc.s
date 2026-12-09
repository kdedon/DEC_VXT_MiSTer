; movc.s - MOVC5 fill and MOVC3 copy rate: NPASS moves of LEN bytes, so
; the MOVC opcode's clocks / (NPASS*LEN) are clocks per byte. run_perf.py
; builds four variants: SRC and DST changed (aligned or not), and for a
; fill the lines marked ;F instead of those marked ;C. Prints "MOVC DONE
; OK" if the last move's result is right, and halts. Kernel mode, mapping off.
;
;   python3 tools/vasm.py sim/perf/movc.s -o movc.bin    (load at 1000)

TXCS	= ^x22
TXDB	= ^x23
NPASS	= 16
LEN	= 16384
SRC	= ^x200000
DST	= ^x300000

	.org	^x1000
start:	movl	#^x100000, sp
	movl	#SRC, r7		; source data
	movl	#^x03020100, r0
pat:	movl	r0, (r7)+
	addl2	#^x04040404, r0
	cmpl	r7, #SRC+<NPASS*LEN>+256
	blssu	pat
	movl	#SRC, r8		; each pass a new source and
	movl	#DST, r9		; destination: not in the cache
	movl	#NPASS, r10
loop:
	movc3	#LEN, (r8), (r9)	;C
;F	movc5	#0, (r8), #^xA5, #LEN, (r9)
	addl2	#LEN, r8
	addl2	#LEN, r9
	sobgtr	r10, loop
	subl2	#LEN, r8
	subl2	#LEN, r9
	moval	m_bad, r6
	cmpc3	#LEN, (r8), (r9)	;C
	bneq	pr			;C
;F	skpc	#^xA5, #LEN, (r9)
;F	bneq	pr
	moval	m_done, r6
pr:	movzbl	(r6)+, r0
	beql	pr_end
pc1:	mfpr	#TXCS, r1
	bbc	#7, r1, pc1
	mtpr	r0, #TXDB
	brb	pr
pr_end:	halt

m_done:	.asciz	"MOVC DONE OK\r\n"
m_bad:	.asciz	"MOVC DONE BAD\r\n"
