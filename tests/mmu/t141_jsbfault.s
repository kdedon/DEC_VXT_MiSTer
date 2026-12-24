; t141_jsbfault - the stack reference of an instruction faults while the page it goes
; to is not accessible either: each fault must report its own address and parameter,
; the stack's first, with the PC of the instruction. In user mode, 15 instructions; the
; stack page past the length, not valid, without access, accessible; the target
; page not valid, without access, accessible.
;@ dump=18000:4000
	.include "mmsetup.inc"
T	= ^x9000			; the target page, 48
TPTE	= S0+P0PT+^x120
SPTE	= S0+P1PT+^x3C			; the stack page: 7FFE1E00
TOP	= ^x7FFE2000
LOW	= ^x7FFE1F00
test:	movl	#S0+done, @#S0+^x40
	movl	#S0+fix, r10
	clrl	r6
nxti:	clrl	r7
nxts:	clrl	r8
nxtt:	mtpr	#^x1FFF00, #P1LR
	movl	#PTE_V+PR_UW+^x10F, @#SPTE
	mtpr	#0, #TBIA
	movl	#LOW, r0			; what the pops find
	movl	S0+tab+4[r6], r2
	movl	#T+2, (r0)
	movl	#^x03C00000, 4(r0)
	bicl3	#^xFFFFFFFE, r2, r3
	beql	a1
	clrl	(r0)				; RET's frame
	clrl	4(r0)
	movl	#^x1111, 8(r0)
	movl	#^x2222, 12(r0)
	movl	#T+2, 16(r0)
a1:	movl	#^x3333, ap
	movl	r0, fp
	movl	#TOP, r1
	bbc	#1, r2, a2
	movl	#LOW, r1
a2:	bbc	#2, r2, a3
	addl2	#8, r1
a3:	mtpr	r1, #USP
	casel	r7, #0, #2
a4:	.word	len-a4, inv-a4, noa-a4
	brb	tgt
len:	mtpr	#^x1FFF10, #P1LR
	brb	tgt
inv:	movl	#PR_UW+^x10F, @#SPTE
	brb	tgt
noa:	movl	#PTE_V+PR_KW+^x10F, @#SPTE
tgt:	movl	#PTE_V+PR_UW+^x48, r2
	tstl	r8
	bneq	a5
	movl	#PR_UW+^x48, r2
a5:	cmpl	r8, #1
	bneq	a6
	movl	#PTE_V+PR_NA+^x48, r2
a6:	movl	r2, @#TPTE
	mtpr	#0, #TBIA
	movl	#^x100, r0
	movl	#^x101, r1
	movl	#^x102, r2
	movl	#^x103, r3
	movl	#^x104, r4
	movl	#^x105, r5
	pushl	#^x03C00000
	pushl	S0+tab[r6]
	rei

	.align	4
done:	addl2	#4, sp				; CHMK in the target page: log and go on
	movl	(sp)+, (r11)+
	movl	(sp)+, (r11)+
	mfpr	#USP, r1
	movl	r1, (r11)+
	movl	(r1), (r11)+
	addl2	r3, r0
	addl2	r5, r0
	movl	r0, (r11)+
	aoblss	#3, r8, d1
	aoblss	#4, r7, d2
	addl2	#2, r6
	cmpl	r6, #30
	blss	d3
	clrl	r9
	halt
d1:	brw	nxtt
d2:	brw	nxts
d3:	brw	nxti

fix:	bicl2	#^x1FF, -16(r11)		; which address of the page is free
	bbs	#30, -16(r11), f1		; the page of the logged address
	movl	#PTE_V+PR_UW+^x48, @#TPTE
	brb	f2
f1:	mtpr	#^x1FFF00, #P1LR
	movl	#PTE_V+PR_UW+^x10F, @#SPTE
f2:	mtpr	#0, #TBIA
	rsb

	.align	4
; the code; 1: a call frame on the stack, 2: SP in the page, 4: SP 8 higher
tab:	.long	ijsb, 0, ibsbb, 0, ibsbw, 0, icalls, 0, icalls, 4, icallg, 0
	.long	irsb, 2, iret, 3, irei, 2, ijmp, 0, ibrb, 0, icase, 0
	.long	ipushr, 0, ipopr, 2, ijsbd, 0

ijsb:	jsb	@#T+2
ijsbd:	movl	#T+2, r1
	jsb	(r1)
icalls:	calls	#0, @#T
icallg:	callg	@#T, @#T
irsb:	rsb
iret:	ret
irei:	rei
ijmp:	movl	r1, -(sp)
	jmp	@#T+2
ipushr:	pushr	#^x3F
	jmp	@#T+2
ipopr:	popr	#^x3F
	jmp	@#T+2

	.org	^x8FD0
ibsbb:	bsbb	tcode
	.align	4
ibsbw:	bsbw	tcode
	.align	4
ibrb:	movl	r1, -(sp)
	brb	tcode
	.align	4
icase:	movl	r1, -(sp)
	caseb	#0, #0, #0
i7:	.word	tcode-i7
	.org	^x9000
	.word	0
tcode:	chmk	#0
