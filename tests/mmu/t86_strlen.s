; t86_strlen - the string instructions with word lengths 7FFF, 8000 and
; FFFF, mapping off: the length is unsigned (zero-extended). CMPC3 and
; CMPC5 took it sign-extended. Each case logs the PSL and R0-R5 (and
; the last destination bytes for the moves); the strings are zero but for
; a byte at the end, so that every search runs the whole length.
;@ dump=18000:1C5 clocks=100000000
	.org	^x1000
start:	movl	#^xE000, sp
	movl	#^x18000, r11
	movb	#1, @#^x40000		; the table: 0 -> 1, 1 -> 2
	movb	#2, @#^x40001
	movb	#1, @#^x40100		; the MATCHC object
	movl	#^x40200, r6		; the CRC table
	movl	#^x1DB71064, r0
crct:	movl	r0, (r6)+
	addl2	#^x3B6E20C8, r0
	rotl	#3, r0, r0
	cmpl	r6, #^x40240
	blssu	crct
; CMPC3 7FFF, differ at the last byte
	movb	#1, @#^x37FFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x0, r5
	bispsw	#^xF
	cmpc3	#^x7FFF, @#^x20000, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x37FFE
; CMPC3 8000, differ at the last byte
	movb	#1, @#^x37FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1, r5
	bispsw	#^xF
	cmpc3	#^x8000, @#^x20000, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x37FFF
; CMPC3 FFFF, differ at the last byte
	movb	#1, @#^x3FFFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2, r5
	bispsw	#^xF
	cmpc3	#^xFFFF, @#^x20000, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x3FFFE
; CMPC5 7FFF, 7FFF, differ at the last byte
	movb	#1, @#^x37FFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x3, r5
	bispsw	#^xF
	cmpc5	#^x7FFF, @#^x20000, #0, #^x7FFF, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x37FFE
; CMPC5 1, 7FFF, the fill differs at the last byte
	movb	#1, @#^x37FFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x4, r5
	bispsw	#^xF
	cmpc5	#1, @#^x20000, #0, #^x7FFF, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x37FFE
; CMPC5 7FFF, 1, string 1 differs from the fill at the last byte
	movb	#1, @#^x27FFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x5, r5
	bispsw	#^xF
	cmpc5	#^x7FFF, @#^x20000, #0, #1, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x27FFE
; CMPC5 8000, 8000, differ at the last byte
	movb	#1, @#^x37FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x6, r5
	bispsw	#^xF
	cmpc5	#^x8000, @#^x20000, #0, #^x8000, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x37FFF
; CMPC5 1, 8000, the fill differs at the last byte
	movb	#1, @#^x37FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x7, r5
	bispsw	#^xF
	cmpc5	#1, @#^x20000, #0, #^x8000, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x37FFF
; CMPC5 8000, 1, string 1 differs from the fill at the last byte
	movb	#1, @#^x27FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x8, r5
	bispsw	#^xF
	cmpc5	#^x8000, @#^x20000, #0, #1, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x27FFF
; CMPC5 FFFF, FFFF, differ at the last byte
	movb	#1, @#^x3FFFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x9, r5
	bispsw	#^xF
	cmpc5	#^xFFFF, @#^x20000, #0, #^xFFFF, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x3FFFE
; CMPC5 1, FFFF, the fill differs at the last byte
	movb	#1, @#^x3FFFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^xA, r5
	bispsw	#^xF
	cmpc5	#1, @#^x20000, #0, #^xFFFF, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x3FFFE
; CMPC5 FFFF, 1, string 1 differs from the fill at the last byte
	movb	#1, @#^x2FFFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^xB, r5
	bispsw	#^xF
	cmpc5	#^xFFFF, @#^x20000, #0, #1, @#^x30000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	clrb	@#^x2FFFE
; LOCC 7FFF
	movb	#1, @#^x27FFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^xC, r5
	bispsw	#^xF
	locc	#1, #^x7FFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SKPC 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^xD, r5
	bispsw	#^xF
	skpc	#0, #^x7FFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SCANC 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^xE, r5
	bispsw	#^xF
	scanc	#^x7FFF, @#^x20000, @#^x40000, #2
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SPANC 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^xF, r5
	bispsw	#^xF
	spanc	#^x7FFF, @#^x20000, @#^x40000, #1
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MATCHC 1, 7FFF: found at the end
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x10, r5
	bispsw	#^xF
	matchc	#1, @#^x40100, #^x7FFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MATCHC 7FFF, 7FFF: equal
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x11, r5
	bispsw	#^xF
	matchc	#^x7FFF, @#^x20000, #^x7FFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MOVTUC 7FFF, escape at the last byte
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x12, r5
	bispsw	#^xF
	movtuc	#^x7FFF, @#^x20000, #2, @#^x40000, #^x7FFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFB, (r11)+
	movl	@#^x57FFF, (r11)+
; CRC 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x13, r5
	bispsw	#^xF
	crc	@#^x40200, #-1, #^x7FFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MOVC3 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x14, r5
	bispsw	#^xF
	movc3	#^x7FFF, @#^x20000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x57FFB, (r11)+
	movl	@#^x57FFF, (r11)+
; MOVC5 7FFF, 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x15, r5
	bispsw	#^xF
	movc5	#^x7FFF, @#^x20000, #^x55, #^x7FFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x57FFB, (r11)+
	movl	@#^x57FFF, (r11)+
; MOVC5 0, 7FFF: fill
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x16, r5
	bispsw	#^xF
	movc5	#0, @#^x20000, #^x66, #^x7FFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFB, (r11)+
	movl	@#^x57FFF, (r11)+
; MOVC5 7FFF, 2
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x17, r5
	bispsw	#^xF
	movc5	#^x7FFF, @#^x20000, #^x77, #2, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
; MOVTC 7FFF, 7FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x18, r5
	bispsw	#^xF
	movtc	#^x7FFF, @#^x20000, #^x99, @#^x40000, #^x7FFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFB, (r11)+
	movl	@#^x57FFF, (r11)+
; MOVTC 1, 7FFF: fill
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x19, r5
	bispsw	#^xF
	movtc	#1, @#^x20000, #^x88, @#^x40000, #^x7FFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFB, (r11)+
	movl	@#^x57FFF, (r11)+
; MOVTC 7FFF, 3
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1A, r5
	bispsw	#^xF
	movtc	#^x7FFF, @#^x20000, #^xAA, @#^x40000, #3, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	clrb	@#^x27FFE
; LOCC 8000
	movb	#1, @#^x27FFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1B, r5
	bispsw	#^xF
	locc	#1, #^x8000, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SKPC 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1C, r5
	bispsw	#^xF
	skpc	#0, #^x8000, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SCANC 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1D, r5
	bispsw	#^xF
	scanc	#^x8000, @#^x20000, @#^x40000, #2
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SPANC 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1E, r5
	bispsw	#^xF
	spanc	#^x8000, @#^x20000, @#^x40000, #1
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MATCHC 1, 8000: found at the end
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x1F, r5
	bispsw	#^xF
	matchc	#1, @#^x40100, #^x8000, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MATCHC 8000, 8000: equal
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x20, r5
	bispsw	#^xF
	matchc	#^x8000, @#^x20000, #^x8000, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MOVTUC 8000, escape at the last byte
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x21, r5
	bispsw	#^xF
	movtuc	#^x8000, @#^x20000, #2, @#^x40000, #^x8000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFC, (r11)+
	movl	@#^x58000, (r11)+
; CRC 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x22, r5
	bispsw	#^xF
	crc	@#^x40200, #-1, #^x8000, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MOVC3 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x23, r5
	bispsw	#^xF
	movc3	#^x8000, @#^x20000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x57FFC, (r11)+
	movl	@#^x58000, (r11)+
; MOVC5 8000, 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x24, r5
	bispsw	#^xF
	movc5	#^x8000, @#^x20000, #^x55, #^x8000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x57FFC, (r11)+
	movl	@#^x58000, (r11)+
; MOVC5 0, 8000: fill
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x25, r5
	bispsw	#^xF
	movc5	#0, @#^x20000, #^x66, #^x8000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFC, (r11)+
	movl	@#^x58000, (r11)+
; MOVC5 8000, 2
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x26, r5
	bispsw	#^xF
	movc5	#^x8000, @#^x20000, #^x77, #2, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
; MOVTC 8000, 8000
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x27, r5
	bispsw	#^xF
	movtc	#^x8000, @#^x20000, #^x99, @#^x40000, #^x8000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFC, (r11)+
	movl	@#^x58000, (r11)+
; MOVTC 1, 8000: fill
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x28, r5
	bispsw	#^xF
	movtc	#1, @#^x20000, #^x88, @#^x40000, #^x8000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x57FFC, (r11)+
	movl	@#^x58000, (r11)+
; MOVTC 8000, 3
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x29, r5
	bispsw	#^xF
	movtc	#^x8000, @#^x20000, #^xAA, @#^x40000, #3, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	clrb	@#^x27FFF
; LOCC FFFF
	movb	#1, @#^x2FFFE
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2A, r5
	bispsw	#^xF
	locc	#1, #^xFFFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SKPC FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2B, r5
	bispsw	#^xF
	skpc	#0, #^xFFFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SCANC FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2C, r5
	bispsw	#^xF
	scanc	#^xFFFF, @#^x20000, @#^x40000, #2
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; SPANC FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2D, r5
	bispsw	#^xF
	spanc	#^xFFFF, @#^x20000, @#^x40000, #1
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MATCHC 1, FFFF: found at the end
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2E, r5
	bispsw	#^xF
	matchc	#1, @#^x40100, #^xFFFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MATCHC FFFF, FFFF: equal
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x2F, r5
	bispsw	#^xF
	matchc	#^xFFFF, @#^x20000, #^xFFFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MOVTUC FFFF, escape at the last byte
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x30, r5
	bispsw	#^xF
	movtuc	#^xFFFF, @#^x20000, #2, @#^x40000, #^xFFFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x5FFFB, (r11)+
	movl	@#^x5FFFF, (r11)+
; CRC FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x31, r5
	bispsw	#^xF
	crc	@#^x40200, #-1, #^xFFFF, @#^x20000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
; MOVC3 FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x32, r5
	bispsw	#^xF
	movc3	#^xFFFF, @#^x20000, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x5FFFB, (r11)+
	movl	@#^x5FFFF, (r11)+
; MOVC5 FFFF, FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x33, r5
	bispsw	#^xF
	movc5	#^xFFFF, @#^x20000, #^x55, #^xFFFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x5FFFB, (r11)+
	movl	@#^x5FFFF, (r11)+
; MOVC5 0, FFFF: fill
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x34, r5
	bispsw	#^xF
	movc5	#0, @#^x20000, #^x66, #^xFFFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x5FFFB, (r11)+
	movl	@#^x5FFFF, (r11)+
; MOVC5 FFFF, 2
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x35, r5
	bispsw	#^xF
	movc5	#^xFFFF, @#^x20000, #^x77, #2, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
; MOVTC FFFF, FFFF
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x36, r5
	bispsw	#^xF
	movtc	#^xFFFF, @#^x20000, #^x99, @#^x40000, #^xFFFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x5FFFB, (r11)+
	movl	@#^x5FFFF, (r11)+
; MOVTC 1, FFFF: fill
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x37, r5
	bispsw	#^xF
	movtc	#1, @#^x20000, #^x88, @#^x40000, #^xFFFF, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	movl	@#^x5FFFB, (r11)+
	movl	@#^x5FFFF, (r11)+
; MOVTC FFFF, 3
	movl	#^x11111111, r0
	movl	#^x22222222, r1
	movl	#^x33333333, r2
	movl	#^x44444444, r3
	movl	#^x55555555, r4
	movl	#^x38, r5
	bispsw	#^xF
	movtc	#^xFFFF, @#^x20000, #^xAA, @#^x40000, #3, @#^x50000
	movpsl	(r11)+
	movq	r0, (r11)+
	movq	r2, (r11)+
	movq	r4, (r11)+
	movl	@#^x50000, (r11)+
	clrb	@#^x2FFFE
	halt
