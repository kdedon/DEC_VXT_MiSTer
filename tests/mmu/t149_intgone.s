; t149_intgone - the strings of t143 and the code between them while devices at four levels
; ask for interrupts and take the requests back at any moment, also when the CPU has
; decided on one: it then goes on as if nothing had come, or takes what is left, at its own
; level through its own vector. Results and strings must be as without interrupts, and
; every interrupt acknowledged must have been handled.
;@ dump=18000:10 dump=B000:4 dump=B300:3 clocks=60000000
;@ tbdev=6000 devcnt=B200
LOOPS	= 198
	.include "strint.inc"
	.include "strops.inc"
