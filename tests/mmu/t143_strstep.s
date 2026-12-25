; t143_strstep - every string instruction that stops with PSL<FPD>, short ones, half of
; them traced, under interrupts and page faults. With FPDIRQ set the bench interrupts each
; one again as soon as it goes on: it must do a step first or never ends. Every other
; interrupt takes away the page the string needs next. The trace faults are counted,
; one for each traced instruction however often it stopped.
;@ dump=18000:10 dump=B000:4 dump=B300:1 clocks=60000000
;@ tbirq=4000:5:120:5F3:4
LOOPS	= 99
	.include "strint.inc"
	.include "strops.inc"
