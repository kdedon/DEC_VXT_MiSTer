; t87_callret - CALLS, CALLG and RET with every register in the entry mask,
; in user mode, on a stack across P0 pages 44/45 (physical 8800-8BFF).
; Loop 1: page 44 invalid, the stack pointer 4*m+(m&3) above the boundary,
; m = 0..18: the translation-not-valid fault comes at each of the pushes
; in turn (or none), the fix-up makes the page valid and CALLS restarts.
; Loop 2: the procedure makes page 45 invalid before its RET: the fault
; comes at each of the pops in turn. Then a reserved entry mask (CALLS), a
; saved PSW<15:8> not zero (RET), CALLG with an argument list, and DV, IV,
; FU across the call. Records: PSL, FP, AP, SP and the frame as the
; procedure sees it, the registers after the return.
;@ dump=18000:C8 dump=8800:700 dump=B000:40 dump=B800:80
;@ page=18004,18018,1802C,18040,18054,18068,1807C,18090,180A4,180B8,180CC,180E0,180F4,18108,1811C,18130,18144,18158,1816C,18180,18194,181A8,181BC,181D0,181E4,181F8,1820C,18220,18234,18248,1825C,18270,18284,18298,182AC,182C0,182D4
	.include "mmsetup.inc"
KK	= ^xB000		; the loop's m
RECP	= ^xB004		; the record of this call
SCR	= ^xB010		; registers after the return
test:
	movl	#S0+chmk_h, @#S0+^x40
	movl	#S0+fix_pg, r10
	clrl	r8
	mtpr	#^x8C00, #USP
	pushl	#^x03C00000		; user mode, IPL 0
	pushl	#user
	rei

; CHMK #1: page 44 invalid, #2: page 45 invalid, #3: both valid, #0: the end
	.align	4
chmk_h:	cmpl	(sp), #3
	bneq	chmk_1
	bisl2	#PTE_V, @#S0+P0PT+<^x44*4>
	bisl2	#PTE_V, @#S0+P0PT+<^x45*4>
	brb	chmk_r
chmk_1:	cmpl	(sp), #1
	bneq	chmk_2
	bicl2	#PTE_V, @#S0+P0PT+<^x44*4>
	mtpr	#^x8800, #TBIS
	brb	chmk_r
chmk_2:	cmpl	(sp), #2
	bneq	chmk_0
	bicl2	#PTE_V, @#S0+P0PT+<^x45*4>
	mtpr	#^x8A00, #TBIS
chmk_r:	addl2	#4, sp
	rei
chmk_0:	halt

; fix-up: both pages valid; with R8 set, resume there (reserved operand)
fix_pg:	bisl2	#PTE_V, @#S0+P0PT+<^x44*4>
	bisl2	#PTE_V, @#S0+P0PT+<^x45*4>
	tstl	r8
	beql	fix_r
	movl	r8, 4(sp)
	clrl	r8
fix_r:	rsb

; user mode from here (P0 page n is physical page n)
user:	clrl	@#KK
loop1:	movl	@#KK, r0
	mull3	#^xA0, r0, r1
	addl3	#^x8C00, r1, @#RECP
	bsbw	setsp
	bsbw	setregs
	chmk	#1
	calls	#^x10003, proc_c
	bsbw	saveregs
	incl	@#KK
	cmpl	@#KK, #19
	blss	loop1

	clrl	@#KK
loop2:	chmk	#3
	movl	@#KK, r0
	mull3	#^xA0, r0, r1
	addl3	#^x9800, r1, @#RECP
	bsbw	setsp
	bsbw	setregs
	bispsw	#^x40			; FU: cleared by CALLS, back after RET
	calls	#^x203, proc_r
	bsbw	saveregs
	incl	@#KK
	cmpl	@#KK, #19
	blss	loop2

; reserved entry mask: CALLS faults, nothing pushed
	chmk	#3
	movl	#^x8B80, sp
	movl	#^xB800, @#RECP
	bsbw	setregs
	movl	#res1, r8
	calls	#0, proc_bad
res1:	movl	sp, @#^xB040
; RET with saved PSW<15:8> not zero
	movl	#^xB880, @#RECP
	movl	#res2, r8
	calls	#1, proc_psw
	movl	sp, @#^xB044
; CALLG: AP is the argument list, nothing to pop
	movl	#^xB900, @#RECP
	bsbw	setregs
	callg	arglst, proc_c
	movl	sp, @#^xB048
	movl	r0, @#^xB04C
	chmk	#0

; SP = 8A00 + 4*m + (m&3), R0 = m
setsp:	movl	(sp)+, r2
	ashl	#2, r0, r1
	bicl3	#^xFFFFFFFC, r0, r3
	addl2	r3, r1
	addl3	#^x8A00, r1, sp
	jmp	(r2)

setregs:
	movl	#^x10000001, r0
	movl	#^x20000002, r1
	movl	#^x30000003, r2
	movl	#^x40000004, r3
	movl	#^x50000005, r4
	movl	#^x60000006, r5
	movl	#^x70000007, r6
	movl	#^x80000008, r7
	rsb

saveregs:
	movl	r0, @#SCR
	movl	r1, @#SCR+4
	movl	r2, @#SCR+8
	movl	r3, @#SCR+^xC
	movl	r4, @#SCR+^x10
	movl	r5, @#SCR+^x14
	movl	r6, @#SCR+^x18
	movl	r7, @#SCR+^x1C
	movl	r8, @#SCR+^x20
	movl	r9, @#SCR+^x24
	movl	r10, @#SCR+^x28
	movl	r11, @#SCR+^x2C
	movl	sp, @#SCR+^x30
	movl	ap, @#SCR+^x34
	movl	fp, @#SCR+^x38
	movpsl	@#SCR+^x3C
	movl	@#RECP, r6
	movc3	#^x40, @#SCR, ^x60(r6)
	rsb

; the procedure: what it sees, then R0-R7 changed (R8-R11 belong to the
; fault handlers)
proc_c:	.word	^xCFFF
	movl	@#RECP, r6
	movpsl	(r6)+
	movl	fp, (r6)+
	movl	ap, (r6)+
	movl	sp, (r6)+
	movc3	#^x50, (fp), (r6)
	movl	#^x66666666, r6
	movl	#^x77777777, r7
	ret

proc_r:	.word	^x07FF			; (R11 would rewind the fault log)
	movl	@#RECP, r6
	movpsl	(r6)+
	movl	fp, (r6)+
	movl	ap, (r6)+
	movl	sp, (r6)+
	movc3	#^x50, (fp), (r6)
	movl	#^x66666666, r6
	movl	#^x77777777, r7
	chmk	#2
	ret

proc_bad:
	.word	^x1003
	movl	#^xBAD, r9
	ret

proc_psw:
	.word	^x00F0
	bisl2	#^x100, 4(fp)
	ret
res2:	bicl2	#^x100, 4(fp)
	movl	#^x55, r5
	ret

	.align	4
arglst:	.long	2, ^x1111, ^x2222
