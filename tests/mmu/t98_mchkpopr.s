; t98_mchkpopr - a machine check on a POPR pop (stack in non-existent
; memory); the next PUSHR must not write the lost pop's data into R1.
;@ noref board=skip
;@ expect=R9:0,R7:1,R1:22222222,R0:5
SCBB	= ^x11
	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x200
	blss	scbfill
	movab	mchk_h+1, @#^x04
	mtpr	#0, #SCBB
	clrl	r7
	clrl	r9
	mtpr	#^x02000100, #0			; KSP in non-existent memory
	pushl	#0
	pushab	k1
	rei
k1:	movab	n1, r8
	popr	#^x02				; machine check on the pop of R1
	movl	#^xBAD, r9
n1:	movl	#^x22222222, r1
	movl	#5, r0
	pushr	#^x01
	halt
	.align	4
mchk_h:	incl	r7
	addl2	#20, sp
	movl	r8, (sp)
	mtpr	#^xD000, #0			; a kernel stack that exists
	rei
	.align	4
unexp:	movl	#^xBAD, r9
	halt
