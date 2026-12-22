; t102_insque_n - INSQUE's condition codes do not depend on the overflow of
; an instruction before it: N is the signed comparison of the entry's links.
; Once after an ADDL3 that overflows, once after one that does not.
;@ dump=8000:4
	.org ^x1000
start:	movl	#^xE000, sp
	movl	#^x9000, r1		; the queue's head
	movl	r1, (r1)
	movl	r1, 4(r1)
	movl	#^x9100, r2
	addl3	#^x7fffffff, #1, r3	; V set
	insque	(r2), (r1)
	movpsl	@#^x8000
	movl	#^x9200, r2
	addl3	#1, #1, r3		; V clear
	insque	(r2), (r1)
	movpsl	@#^x8004
	halt
