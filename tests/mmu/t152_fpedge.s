; t152_fpedge - F, D and G floating at the ends of the exponent range, at rounding halves
; and conversion limits, FU clear and set, against the reference
;@ dump=1FFF0:4 dump=20000:17FA clocks=30000000 rtl=1FFF8:0000600D,1FFF0:0,1FFF4:0
	.org	^x1000
start:	movl	#^xE000, sp
	clrl	r0
	movab	unexp, r1
fill:	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	fill
	movab	arith, @#^x34
	movab	resop, @#^x18
	mtpr	#0, #^x11
	movl	#^x20000, r9
	movab	e3, r10
	bicpsw	#^x40
	addf3	d1, d2, (r9)
e3:	movpsl	16(r9)
	addl2	#24, r9
	movab	e6, r10
	bispsw	#^x40
	addf3	d4, d5, (r9)
e6:	movpsl	16(r9)
	addl2	#24, r9
	movab	e9, r10
	bicpsw	#^x40
	subf3	d7, d8, (r9)
e9:	movpsl	16(r9)
	addl2	#24, r9
	movab	e12, r10
	bicpsw	#^x40
	addf3	d10, d11, (r9)
e12:	movpsl	16(r9)
	addl2	#24, r9
	movab	e15, r10
	bispsw	#^x40
	addf3	d13, d14, (r9)
e15:	movpsl	16(r9)
	addl2	#24, r9
	movab	e18, r10
	bicpsw	#^x40
	subf3	d16, d17, (r9)
e18:	movpsl	16(r9)
	addl2	#24, r9
	movab	e21, r10
	bicpsw	#^x40
	addf3	d19, d20, (r9)
e21:	movpsl	16(r9)
	addl2	#24, r9
	movab	e24, r10
	bispsw	#^x40
	addf3	d22, d23, (r9)
e24:	movpsl	16(r9)
	addl2	#24, r9
	movab	e27, r10
	bicpsw	#^x40
	subf3	d25, d26, (r9)
e27:	movpsl	16(r9)
	addl2	#24, r9
	movab	e30, r10
	bicpsw	#^x40
	addf3	d28, d29, (r9)
e30:	movpsl	16(r9)
	addl2	#24, r9
	movab	e33, r10
	bispsw	#^x40
	addf3	d31, d32, (r9)
e33:	movpsl	16(r9)
	addl2	#24, r9
	movab	e36, r10
	bicpsw	#^x40
	subf3	d34, d35, (r9)
e36:	movpsl	16(r9)
	addl2	#24, r9
	movab	e39, r10
	bicpsw	#^x40
	addf3	d37, d38, (r9)
e39:	movpsl	16(r9)
	addl2	#24, r9
	movab	e42, r10
	bispsw	#^x40
	addf3	d40, d41, (r9)
e42:	movpsl	16(r9)
	addl2	#24, r9
	movab	e45, r10
	bicpsw	#^x40
	subf3	d43, d44, (r9)
e45:	movpsl	16(r9)
	addl2	#24, r9
	movab	e48, r10
	bicpsw	#^x40
	addf3	d46, d47, (r9)
e48:	movpsl	16(r9)
	addl2	#24, r9
	movab	e51, r10
	bispsw	#^x40
	addf3	d49, d50, (r9)
e51:	movpsl	16(r9)
	addl2	#24, r9
	movab	e54, r10
	bicpsw	#^x40
	subf3	d52, d53, (r9)
e54:	movpsl	16(r9)
	addl2	#24, r9
	movab	e57, r10
	bicpsw	#^x40
	addf3	d55, d56, (r9)
e57:	movpsl	16(r9)
	addl2	#24, r9
	movab	e60, r10
	bispsw	#^x40
	addf3	d58, d59, (r9)
e60:	movpsl	16(r9)
	addl2	#24, r9
	movab	e63, r10
	bicpsw	#^x40
	subf3	d61, d62, (r9)
e63:	movpsl	16(r9)
	addl2	#24, r9
	movab	e66, r10
	bicpsw	#^x40
	addf3	d64, d65, (r9)
e66:	movpsl	16(r9)
	addl2	#24, r9
	movab	e69, r10
	bispsw	#^x40
	addf3	d67, d68, (r9)
e69:	movpsl	16(r9)
	addl2	#24, r9
	movab	e72, r10
	bicpsw	#^x40
	subf3	d70, d71, (r9)
e72:	movpsl	16(r9)
	addl2	#24, r9
	movab	e75, r10
	bicpsw	#^x40
	addf3	d73, d74, (r9)
e75:	movpsl	16(r9)
	addl2	#24, r9
	movab	e78, r10
	bispsw	#^x40
	addf3	d76, d77, (r9)
e78:	movpsl	16(r9)
	addl2	#24, r9
	movab	e81, r10
	bicpsw	#^x40
	subf3	d79, d80, (r9)
e81:	movpsl	16(r9)
	addl2	#24, r9
	movab	e84, r10
	bicpsw	#^x40
	addf3	d82, d83, (r9)
e84:	movpsl	16(r9)
	addl2	#24, r9
	movab	e87, r10
	bispsw	#^x40
	addf3	d85, d86, (r9)
e87:	movpsl	16(r9)
	addl2	#24, r9
	movab	e90, r10
	bicpsw	#^x40
	subf3	d88, d89, (r9)
e90:	movpsl	16(r9)
	addl2	#24, r9
	movab	e93, r10
	bicpsw	#^x40
	addf3	d91, d92, (r9)
e93:	movpsl	16(r9)
	addl2	#24, r9
	movab	e96, r10
	bispsw	#^x40
	addf3	d94, d95, (r9)
e96:	movpsl	16(r9)
	addl2	#24, r9
	movab	e99, r10
	bicpsw	#^x40
	subf3	d97, d98, (r9)
e99:	movpsl	16(r9)
	addl2	#24, r9
	movab	e102, r10
	bicpsw	#^x40
	addf3	d100, d101, (r9)
e102:	movpsl	16(r9)
	addl2	#24, r9
	movab	e105, r10
	bispsw	#^x40
	addf3	d103, d104, (r9)
e105:	movpsl	16(r9)
	addl2	#24, r9
	movab	e108, r10
	bicpsw	#^x40
	subf3	d106, d107, (r9)
e108:	movpsl	16(r9)
	addl2	#24, r9
	movab	e111, r10
	bicpsw	#^x40
	addf3	d109, d110, (r9)
e111:	movpsl	16(r9)
	addl2	#24, r9
	movab	e114, r10
	bispsw	#^x40
	addf3	d112, d113, (r9)
e114:	movpsl	16(r9)
	addl2	#24, r9
	movab	e117, r10
	bicpsw	#^x40
	subf3	d115, d116, (r9)
e117:	movpsl	16(r9)
	addl2	#24, r9
	movab	e120, r10
	bicpsw	#^x40
	addf3	d118, d119, (r9)
e120:	movpsl	16(r9)
	addl2	#24, r9
	movab	e123, r10
	bispsw	#^x40
	addf3	d121, d122, (r9)
e123:	movpsl	16(r9)
	addl2	#24, r9
	movab	e126, r10
	bicpsw	#^x40
	subf3	d124, d125, (r9)
e126:	movpsl	16(r9)
	addl2	#24, r9
	movab	e129, r10
	bicpsw	#^x40
	addf3	d127, d128, (r9)
e129:	movpsl	16(r9)
	addl2	#24, r9
	movab	e132, r10
	bispsw	#^x40
	addf3	d130, d131, (r9)
e132:	movpsl	16(r9)
	addl2	#24, r9
	movab	e135, r10
	bicpsw	#^x40
	subf3	d133, d134, (r9)
e135:	movpsl	16(r9)
	addl2	#24, r9
	movab	e138, r10
	bicpsw	#^x40
	addf3	d136, d137, (r9)
e138:	movpsl	16(r9)
	addl2	#24, r9
	movab	e141, r10
	bispsw	#^x40
	addf3	d139, d140, (r9)
e141:	movpsl	16(r9)
	addl2	#24, r9
	movab	e144, r10
	bicpsw	#^x40
	subf3	d142, d143, (r9)
e144:	movpsl	16(r9)
	addl2	#24, r9
	movab	e147, r10
	bicpsw	#^x40
	addf3	d145, d146, (r9)
e147:	movpsl	16(r9)
	addl2	#24, r9
	movab	e150, r10
	bispsw	#^x40
	addf3	d148, d149, (r9)
e150:	movpsl	16(r9)
	addl2	#24, r9
	movab	e153, r10
	bicpsw	#^x40
	subf3	d151, d152, (r9)
e153:	movpsl	16(r9)
	addl2	#24, r9
	movab	e156, r10
	bicpsw	#^x40
	addf3	d154, d155, (r9)
e156:	movpsl	16(r9)
	addl2	#24, r9
	movab	e159, r10
	bispsw	#^x40
	addf3	d157, d158, (r9)
e159:	movpsl	16(r9)
	addl2	#24, r9
	movab	e162, r10
	bicpsw	#^x40
	subf3	d160, d161, (r9)
e162:	movpsl	16(r9)
	addl2	#24, r9
	movab	e165, r10
	bicpsw	#^x40
	addf3	d163, d164, (r9)
e165:	movpsl	16(r9)
	addl2	#24, r9
	movab	e168, r10
	bispsw	#^x40
	addf3	d166, d167, (r9)
e168:	movpsl	16(r9)
	addl2	#24, r9
	movab	e171, r10
	bicpsw	#^x40
	subf3	d169, d170, (r9)
e171:	movpsl	16(r9)
	addl2	#24, r9
	movab	e174, r10
	bicpsw	#^x40
	addf3	d172, d173, (r9)
e174:	movpsl	16(r9)
	addl2	#24, r9
	movab	e177, r10
	bispsw	#^x40
	addf3	d175, d176, (r9)
e177:	movpsl	16(r9)
	addl2	#24, r9
	movab	e180, r10
	bicpsw	#^x40
	subf3	d178, d179, (r9)
e180:	movpsl	16(r9)
	addl2	#24, r9
	movab	e183, r10
	bicpsw	#^x40
	addf3	d181, d182, (r9)
e183:	movpsl	16(r9)
	addl2	#24, r9
	movab	e186, r10
	bispsw	#^x40
	addf3	d184, d185, (r9)
e186:	movpsl	16(r9)
	addl2	#24, r9
	movab	e189, r10
	bicpsw	#^x40
	subf3	d187, d188, (r9)
e189:	movpsl	16(r9)
	addl2	#24, r9
	movab	e192, r10
	bicpsw	#^x40
	addf3	d190, d191, (r9)
e192:	movpsl	16(r9)
	addl2	#24, r9
	movab	e195, r10
	bispsw	#^x40
	addf3	d193, d194, (r9)
e195:	movpsl	16(r9)
	addl2	#24, r9
	movab	e198, r10
	bicpsw	#^x40
	subf3	d196, d197, (r9)
e198:	movpsl	16(r9)
	addl2	#24, r9
	movab	e201, r10
	bicpsw	#^x40
	addf3	d199, d200, (r9)
e201:	movpsl	16(r9)
	addl2	#24, r9
	movab	e204, r10
	bispsw	#^x40
	addf3	d202, d203, (r9)
e204:	movpsl	16(r9)
	addl2	#24, r9
	movab	e207, r10
	bicpsw	#^x40
	subf3	d205, d206, (r9)
e207:	movpsl	16(r9)
	addl2	#24, r9
	movab	e210, r10
	bicpsw	#^x40
	addf3	d208, d209, (r9)
e210:	movpsl	16(r9)
	addl2	#24, r9
	movab	e213, r10
	bispsw	#^x40
	addf3	d211, d212, (r9)
e213:	movpsl	16(r9)
	addl2	#24, r9
	movab	e216, r10
	bicpsw	#^x40
	subf3	d214, d215, (r9)
e216:	movpsl	16(r9)
	addl2	#24, r9
	movab	e219, r10
	bicpsw	#^x40
	mulf3	d217, d218, (r9)
e219:	movpsl	16(r9)
	addl2	#24, r9
	movab	e222, r10
	bicpsw	#^x40
	divf3	d220, d221, (r9)
e222:	movpsl	16(r9)
	addl2	#24, r9
	movab	e225, r10
	bicpsw	#^x40
	divf3	d223, d224, (r9)
e225:	movpsl	16(r9)
	addl2	#24, r9
	movab	e228, r10
	bispsw	#^x40
	mulf3	d226, d227, (r9)
e228:	movpsl	16(r9)
	addl2	#24, r9
	movab	e231, r10
	bispsw	#^x40
	divf3	d229, d230, (r9)
e231:	movpsl	16(r9)
	addl2	#24, r9
	movab	e234, r10
	bispsw	#^x40
	divf3	d232, d233, (r9)
e234:	movpsl	16(r9)
	addl2	#24, r9
	movab	e237, r10
	bicpsw	#^x40
	mulf3	d235, d236, (r9)
e237:	movpsl	16(r9)
	addl2	#24, r9
	movab	e240, r10
	bicpsw	#^x40
	divf3	d238, d239, (r9)
e240:	movpsl	16(r9)
	addl2	#24, r9
	movab	e243, r10
	bicpsw	#^x40
	divf3	d241, d242, (r9)
e243:	movpsl	16(r9)
	addl2	#24, r9
	movab	e246, r10
	bispsw	#^x40
	mulf3	d244, d245, (r9)
e246:	movpsl	16(r9)
	addl2	#24, r9
	movab	e249, r10
	bispsw	#^x40
	divf3	d247, d248, (r9)
e249:	movpsl	16(r9)
	addl2	#24, r9
	movab	e252, r10
	bispsw	#^x40
	divf3	d250, d251, (r9)
e252:	movpsl	16(r9)
	addl2	#24, r9
	movab	e255, r10
	bicpsw	#^x40
	mulf3	d253, d254, (r9)
e255:	movpsl	16(r9)
	addl2	#24, r9
	movab	e258, r10
	bicpsw	#^x40
	divf3	d256, d257, (r9)
e258:	movpsl	16(r9)
	addl2	#24, r9
	movab	e261, r10
	bicpsw	#^x40
	divf3	d259, d260, (r9)
e261:	movpsl	16(r9)
	addl2	#24, r9
	movab	e264, r10
	bispsw	#^x40
	mulf3	d262, d263, (r9)
e264:	movpsl	16(r9)
	addl2	#24, r9
	movab	e267, r10
	bispsw	#^x40
	divf3	d265, d266, (r9)
e267:	movpsl	16(r9)
	addl2	#24, r9
	movab	e270, r10
	bispsw	#^x40
	divf3	d268, d269, (r9)
e270:	movpsl	16(r9)
	addl2	#24, r9
	movab	e273, r10
	bicpsw	#^x40
	mulf3	d271, d272, (r9)
e273:	movpsl	16(r9)
	addl2	#24, r9
	movab	e276, r10
	bicpsw	#^x40
	divf3	d274, d275, (r9)
e276:	movpsl	16(r9)
	addl2	#24, r9
	movab	e279, r10
	bicpsw	#^x40
	divf3	d277, d278, (r9)
e279:	movpsl	16(r9)
	addl2	#24, r9
	movab	e282, r10
	bispsw	#^x40
	mulf3	d280, d281, (r9)
e282:	movpsl	16(r9)
	addl2	#24, r9
	movab	e285, r10
	bispsw	#^x40
	divf3	d283, d284, (r9)
e285:	movpsl	16(r9)
	addl2	#24, r9
	movab	e288, r10
	bispsw	#^x40
	divf3	d286, d287, (r9)
e288:	movpsl	16(r9)
	addl2	#24, r9
	movab	e291, r10
	bicpsw	#^x40
	mulf3	d289, d290, (r9)
e291:	movpsl	16(r9)
	addl2	#24, r9
	movab	e294, r10
	bicpsw	#^x40
	divf3	d292, d293, (r9)
e294:	movpsl	16(r9)
	addl2	#24, r9
	movab	e297, r10
	bicpsw	#^x40
	divf3	d295, d296, (r9)
e297:	movpsl	16(r9)
	addl2	#24, r9
	movab	e300, r10
	bispsw	#^x40
	mulf3	d298, d299, (r9)
e300:	movpsl	16(r9)
	addl2	#24, r9
	movab	e303, r10
	bispsw	#^x40
	divf3	d301, d302, (r9)
e303:	movpsl	16(r9)
	addl2	#24, r9
	movab	e306, r10
	bispsw	#^x40
	divf3	d304, d305, (r9)
e306:	movpsl	16(r9)
	addl2	#24, r9
	movab	e309, r10
	bicpsw	#^x40
	mulf3	d307, d308, (r9)
e309:	movpsl	16(r9)
	addl2	#24, r9
	movab	e312, r10
	bicpsw	#^x40
	divf3	d310, d311, (r9)
e312:	movpsl	16(r9)
	addl2	#24, r9
	movab	e315, r10
	bicpsw	#^x40
	divf3	d313, d314, (r9)
e315:	movpsl	16(r9)
	addl2	#24, r9
	movab	e318, r10
	bispsw	#^x40
	mulf3	d316, d317, (r9)
e318:	movpsl	16(r9)
	addl2	#24, r9
	movab	e321, r10
	bispsw	#^x40
	divf3	d319, d320, (r9)
e321:	movpsl	16(r9)
	addl2	#24, r9
	movab	e324, r10
	bispsw	#^x40
	divf3	d322, d323, (r9)
e324:	movpsl	16(r9)
	addl2	#24, r9
	movab	e327, r10
	bicpsw	#^x40
	mulf3	d325, d326, (r9)
e327:	movpsl	16(r9)
	addl2	#24, r9
	movab	e330, r10
	bicpsw	#^x40
	divf3	d328, d329, (r9)
e330:	movpsl	16(r9)
	addl2	#24, r9
	movab	e333, r10
	bicpsw	#^x40
	divf3	d331, d332, (r9)
e333:	movpsl	16(r9)
	addl2	#24, r9
	movab	e336, r10
	bispsw	#^x40
	mulf3	d334, d335, (r9)
e336:	movpsl	16(r9)
	addl2	#24, r9
	movab	e339, r10
	bispsw	#^x40
	divf3	d337, d338, (r9)
e339:	movpsl	16(r9)
	addl2	#24, r9
	movab	e342, r10
	bispsw	#^x40
	divf3	d340, d341, (r9)
e342:	movpsl	16(r9)
	addl2	#24, r9
	movab	e345, r10
	bicpsw	#^x40
	mulf3	d343, d344, (r9)
e345:	movpsl	16(r9)
	addl2	#24, r9
	movab	e348, r10
	bicpsw	#^x40
	divf3	d346, d347, (r9)
e348:	movpsl	16(r9)
	addl2	#24, r9
	movab	e351, r10
	bicpsw	#^x40
	divf3	d349, d350, (r9)
e351:	movpsl	16(r9)
	addl2	#24, r9
	movab	e354, r10
	bispsw	#^x40
	mulf3	d352, d353, (r9)
e354:	movpsl	16(r9)
	addl2	#24, r9
	movab	e357, r10
	bispsw	#^x40
	divf3	d355, d356, (r9)
e357:	movpsl	16(r9)
	addl2	#24, r9
	movab	e360, r10
	bispsw	#^x40
	divf3	d358, d359, (r9)
e360:	movpsl	16(r9)
	addl2	#24, r9
	movab	e363, r10
	bicpsw	#^x40
	mulf3	d361, d362, (r9)
e363:	movpsl	16(r9)
	addl2	#24, r9
	movab	e366, r10
	bicpsw	#^x40
	divf3	d364, d365, (r9)
e366:	movpsl	16(r9)
	addl2	#24, r9
	movab	e369, r10
	bicpsw	#^x40
	divf3	d367, d368, (r9)
e369:	movpsl	16(r9)
	addl2	#24, r9
	movab	e372, r10
	bispsw	#^x40
	mulf3	d370, d371, (r9)
e372:	movpsl	16(r9)
	addl2	#24, r9
	movab	e375, r10
	bispsw	#^x40
	divf3	d373, d374, (r9)
e375:	movpsl	16(r9)
	addl2	#24, r9
	movab	e378, r10
	bispsw	#^x40
	divf3	d376, d377, (r9)
e378:	movpsl	16(r9)
	addl2	#24, r9
	movab	e381, r10
	bicpsw	#^x40
	mulf3	d379, d380, (r9)
e381:	movpsl	16(r9)
	addl2	#24, r9
	movab	e384, r10
	bicpsw	#^x40
	divf3	d382, d383, (r9)
e384:	movpsl	16(r9)
	addl2	#24, r9
	movab	e387, r10
	bicpsw	#^x40
	divf3	d385, d386, (r9)
e387:	movpsl	16(r9)
	addl2	#24, r9
	movab	e390, r10
	bispsw	#^x40
	mulf3	d388, d389, (r9)
e390:	movpsl	16(r9)
	addl2	#24, r9
	movab	e393, r10
	bispsw	#^x40
	divf3	d391, d392, (r9)
e393:	movpsl	16(r9)
	addl2	#24, r9
	movab	e396, r10
	bispsw	#^x40
	divf3	d394, d395, (r9)
e396:	movpsl	16(r9)
	addl2	#24, r9
	movab	e399, r10
	bicpsw	#^x40
	mulf3	d397, d398, (r9)
e399:	movpsl	16(r9)
	addl2	#24, r9
	movab	e402, r10
	bicpsw	#^x40
	divf3	d400, d401, (r9)
e402:	movpsl	16(r9)
	addl2	#24, r9
	movab	e405, r10
	bicpsw	#^x40
	divf3	d403, d404, (r9)
e405:	movpsl	16(r9)
	addl2	#24, r9
	movab	e408, r10
	bispsw	#^x40
	mulf3	d406, d407, (r9)
e408:	movpsl	16(r9)
	addl2	#24, r9
	movab	e411, r10
	bispsw	#^x40
	divf3	d409, d410, (r9)
e411:	movpsl	16(r9)
	addl2	#24, r9
	movab	e414, r10
	bispsw	#^x40
	divf3	d412, d413, (r9)
e414:	movpsl	16(r9)
	addl2	#24, r9
	movab	e417, r10
	bicpsw	#^x40
	mulf3	d415, d416, (r9)
e417:	movpsl	16(r9)
	addl2	#24, r9
	movab	e420, r10
	bicpsw	#^x40
	divf3	d418, d419, (r9)
e420:	movpsl	16(r9)
	addl2	#24, r9
	movab	e423, r10
	bicpsw	#^x40
	divf3	d421, d422, (r9)
e423:	movpsl	16(r9)
	addl2	#24, r9
	movab	e426, r10
	bispsw	#^x40
	mulf3	d424, d425, (r9)
e426:	movpsl	16(r9)
	addl2	#24, r9
	movab	e429, r10
	bispsw	#^x40
	divf3	d427, d428, (r9)
e429:	movpsl	16(r9)
	addl2	#24, r9
	movab	e432, r10
	bispsw	#^x40
	divf3	d430, d431, (r9)
e432:	movpsl	16(r9)
	addl2	#24, r9
	movab	e435, r10
	bicpsw	#^x40
	mulf3	d433, d434, (r9)
e435:	movpsl	16(r9)
	addl2	#24, r9
	movab	e438, r10
	bicpsw	#^x40
	divf3	d436, d437, (r9)
e438:	movpsl	16(r9)
	addl2	#24, r9
	movab	e441, r10
	bicpsw	#^x40
	divf3	d439, d440, (r9)
e441:	movpsl	16(r9)
	addl2	#24, r9
	movab	e444, r10
	bispsw	#^x40
	mulf3	d442, d443, (r9)
e444:	movpsl	16(r9)
	addl2	#24, r9
	movab	e447, r10
	bispsw	#^x40
	divf3	d445, d446, (r9)
e447:	movpsl	16(r9)
	addl2	#24, r9
	movab	e450, r10
	bispsw	#^x40
	divf3	d448, d449, (r9)
e450:	movpsl	16(r9)
	addl2	#24, r9
	movab	e453, r10
	bicpsw	#^x40
	mulf3	d451, d452, (r9)
e453:	movpsl	16(r9)
	addl2	#24, r9
	movab	e456, r10
	bicpsw	#^x40
	divf3	d454, d455, (r9)
e456:	movpsl	16(r9)
	addl2	#24, r9
	movab	e459, r10
	bicpsw	#^x40
	divf3	d457, d458, (r9)
e459:	movpsl	16(r9)
	addl2	#24, r9
	movab	e462, r10
	bispsw	#^x40
	mulf3	d460, d461, (r9)
e462:	movpsl	16(r9)
	addl2	#24, r9
	movab	e465, r10
	bispsw	#^x40
	divf3	d463, d464, (r9)
e465:	movpsl	16(r9)
	addl2	#24, r9
	movab	e468, r10
	bispsw	#^x40
	divf3	d466, d467, (r9)
e468:	movpsl	16(r9)
	addl2	#24, r9
	movab	e471, r10
	bicpsw	#^x40
	mulf3	d469, d470, (r9)
e471:	movpsl	16(r9)
	addl2	#24, r9
	movab	e474, r10
	bicpsw	#^x40
	divf3	d472, d473, (r9)
e474:	movpsl	16(r9)
	addl2	#24, r9
	movab	e477, r10
	bicpsw	#^x40
	divf3	d475, d476, (r9)
e477:	movpsl	16(r9)
	addl2	#24, r9
	movab	e480, r10
	bispsw	#^x40
	mulf3	d478, d479, (r9)
e480:	movpsl	16(r9)
	addl2	#24, r9
	movab	e483, r10
	bispsw	#^x40
	divf3	d481, d482, (r9)
e483:	movpsl	16(r9)
	addl2	#24, r9
	movab	e486, r10
	bispsw	#^x40
	divf3	d484, d485, (r9)
e486:	movpsl	16(r9)
	addl2	#24, r9
	movab	e489, r10
	bicpsw	#^x40
	mulf3	d487, d488, (r9)
e489:	movpsl	16(r9)
	addl2	#24, r9
	movab	e492, r10
	bicpsw	#^x40
	divf3	d490, d491, (r9)
e492:	movpsl	16(r9)
	addl2	#24, r9
	movab	e495, r10
	bicpsw	#^x40
	divf3	d493, d494, (r9)
e495:	movpsl	16(r9)
	addl2	#24, r9
	movab	e498, r10
	bispsw	#^x40
	mulf3	d496, d497, (r9)
e498:	movpsl	16(r9)
	addl2	#24, r9
	movab	e501, r10
	bispsw	#^x40
	divf3	d499, d500, (r9)
e501:	movpsl	16(r9)
	addl2	#24, r9
	movab	e504, r10
	bispsw	#^x40
	divf3	d502, d503, (r9)
e504:	movpsl	16(r9)
	addl2	#24, r9
	movab	e507, r10
	bicpsw	#^x40
	divf3	d505, d506, (r9)
e507:	movpsl	16(r9)
	addl2	#24, r9
	movab	e510, r10
	bicpsw	#^x40
	divf3	d508, d509, (r9)
e510:	movpsl	16(r9)
	addl2	#24, r9
	movab	e513, r10
	bicpsw	#^x40
	divf3	d511, d512, (r9)
e513:	movpsl	16(r9)
	addl2	#24, r9
	movab	e516, r10
	bicpsw	#^x40
	divf3	d514, d515, (r9)
e516:	movpsl	16(r9)
	addl2	#24, r9
	movab	e519, r10
	bicpsw	#^x40
	divf3	d517, d518, (r9)
e519:	movpsl	16(r9)
	addl2	#24, r9
	movab	e522, r10
	bicpsw	#^x40
	divf3	d520, d521, (r9)
e522:	movpsl	16(r9)
	addl2	#24, r9
	movab	e525, r10
	bicpsw	#^x40
	divf3	d523, d524, (r9)
e525:	movpsl	16(r9)
	addl2	#24, r9
	movab	e528, r10
	bicpsw	#^x40
	divf3	d526, d527, (r9)
e528:	movpsl	16(r9)
	addl2	#24, r9
	movab	e530, r10
	bicpsw	#^x40
	cvtfb	d529, (r9)
e530:	movpsl	16(r9)
	addl2	#24, r9
	movab	e532, r10
	bicpsw	#^x40
	cvtfw	d531, (r9)
e532:	movpsl	16(r9)
	addl2	#24, r9
	movab	e534, r10
	bicpsw	#^x40
	cvtfl	d533, (r9)
e534:	movpsl	16(r9)
	addl2	#24, r9
	movab	e536, r10
	bicpsw	#^x40
	cvtrfl	d535, (r9)
e536:	movpsl	16(r9)
	addl2	#24, r9
	movab	e538, r10
	bicpsw	#^x40
	cvtfb	d537, (r9)
e538:	movpsl	16(r9)
	addl2	#24, r9
	movab	e540, r10
	bicpsw	#^x40
	cvtfw	d539, (r9)
e540:	movpsl	16(r9)
	addl2	#24, r9
	movab	e542, r10
	bicpsw	#^x40
	cvtfl	d541, (r9)
e542:	movpsl	16(r9)
	addl2	#24, r9
	movab	e544, r10
	bicpsw	#^x40
	cvtrfl	d543, (r9)
e544:	movpsl	16(r9)
	addl2	#24, r9
	movab	e546, r10
	bicpsw	#^x40
	cvtfb	d545, (r9)
e546:	movpsl	16(r9)
	addl2	#24, r9
	movab	e548, r10
	bicpsw	#^x40
	cvtfw	d547, (r9)
e548:	movpsl	16(r9)
	addl2	#24, r9
	movab	e550, r10
	bicpsw	#^x40
	cvtfl	d549, (r9)
e550:	movpsl	16(r9)
	addl2	#24, r9
	movab	e552, r10
	bicpsw	#^x40
	cvtrfl	d551, (r9)
e552:	movpsl	16(r9)
	addl2	#24, r9
	movab	e554, r10
	bicpsw	#^x40
	cvtfb	d553, (r9)
e554:	movpsl	16(r9)
	addl2	#24, r9
	movab	e556, r10
	bicpsw	#^x40
	cvtfw	d555, (r9)
e556:	movpsl	16(r9)
	addl2	#24, r9
	movab	e558, r10
	bicpsw	#^x40
	cvtfl	d557, (r9)
e558:	movpsl	16(r9)
	addl2	#24, r9
	movab	e560, r10
	bicpsw	#^x40
	cvtrfl	d559, (r9)
e560:	movpsl	16(r9)
	addl2	#24, r9
	movab	e562, r10
	bicpsw	#^x40
	cvtfb	d561, (r9)
e562:	movpsl	16(r9)
	addl2	#24, r9
	movab	e564, r10
	bicpsw	#^x40
	cvtfw	d563, (r9)
e564:	movpsl	16(r9)
	addl2	#24, r9
	movab	e566, r10
	bicpsw	#^x40
	cvtfl	d565, (r9)
e566:	movpsl	16(r9)
	addl2	#24, r9
	movab	e568, r10
	bicpsw	#^x40
	cvtrfl	d567, (r9)
e568:	movpsl	16(r9)
	addl2	#24, r9
	movab	e570, r10
	bicpsw	#^x40
	cvtfb	d569, (r9)
e570:	movpsl	16(r9)
	addl2	#24, r9
	movab	e572, r10
	bicpsw	#^x40
	cvtfw	d571, (r9)
e572:	movpsl	16(r9)
	addl2	#24, r9
	movab	e574, r10
	bicpsw	#^x40
	cvtfl	d573, (r9)
e574:	movpsl	16(r9)
	addl2	#24, r9
	movab	e576, r10
	bicpsw	#^x40
	cvtrfl	d575, (r9)
e576:	movpsl	16(r9)
	addl2	#24, r9
	movab	e578, r10
	bicpsw	#^x40
	cvtfb	d577, (r9)
e578:	movpsl	16(r9)
	addl2	#24, r9
	movab	e580, r10
	bicpsw	#^x40
	cvtfw	d579, (r9)
e580:	movpsl	16(r9)
	addl2	#24, r9
	movab	e582, r10
	bicpsw	#^x40
	cvtfl	d581, (r9)
e582:	movpsl	16(r9)
	addl2	#24, r9
	movab	e584, r10
	bicpsw	#^x40
	cvtrfl	d583, (r9)
e584:	movpsl	16(r9)
	addl2	#24, r9
	movab	e586, r10
	bicpsw	#^x40
	cvtfb	d585, (r9)
e586:	movpsl	16(r9)
	addl2	#24, r9
	movab	e588, r10
	bicpsw	#^x40
	cvtfw	d587, (r9)
e588:	movpsl	16(r9)
	addl2	#24, r9
	movab	e590, r10
	bicpsw	#^x40
	cvtfl	d589, (r9)
e590:	movpsl	16(r9)
	addl2	#24, r9
	movab	e592, r10
	bicpsw	#^x40
	cvtrfl	d591, (r9)
e592:	movpsl	16(r9)
	addl2	#24, r9
	movab	e594, r10
	bicpsw	#^x40
	cvtfb	d593, (r9)
e594:	movpsl	16(r9)
	addl2	#24, r9
	movab	e596, r10
	bicpsw	#^x40
	cvtfw	d595, (r9)
e596:	movpsl	16(r9)
	addl2	#24, r9
	movab	e598, r10
	bicpsw	#^x40
	cvtfl	d597, (r9)
e598:	movpsl	16(r9)
	addl2	#24, r9
	movab	e600, r10
	bicpsw	#^x40
	cvtrfl	d599, (r9)
e600:	movpsl	16(r9)
	addl2	#24, r9
	movab	e602, r10
	bicpsw	#^x40
	cvtfb	d601, (r9)
e602:	movpsl	16(r9)
	addl2	#24, r9
	movab	e604, r10
	bicpsw	#^x40
	cvtfw	d603, (r9)
e604:	movpsl	16(r9)
	addl2	#24, r9
	movab	e606, r10
	bicpsw	#^x40
	cvtfl	d605, (r9)
e606:	movpsl	16(r9)
	addl2	#24, r9
	movab	e608, r10
	bicpsw	#^x40
	cvtrfl	d607, (r9)
e608:	movpsl	16(r9)
	addl2	#24, r9
	movab	e610, r10
	bicpsw	#^x40
	cvtfb	d609, (r9)
e610:	movpsl	16(r9)
	addl2	#24, r9
	movab	e612, r10
	bicpsw	#^x40
	cvtfw	d611, (r9)
e612:	movpsl	16(r9)
	addl2	#24, r9
	movab	e614, r10
	bicpsw	#^x40
	cvtfl	d613, (r9)
e614:	movpsl	16(r9)
	addl2	#24, r9
	movab	e616, r10
	bicpsw	#^x40
	cvtrfl	d615, (r9)
e616:	movpsl	16(r9)
	addl2	#24, r9
	movab	e618, r10
	bicpsw	#^x40
	cvtfb	d617, (r9)
e618:	movpsl	16(r9)
	addl2	#24, r9
	movab	e620, r10
	bicpsw	#^x40
	cvtfw	d619, (r9)
e620:	movpsl	16(r9)
	addl2	#24, r9
	movab	e622, r10
	bicpsw	#^x40
	cvtfl	d621, (r9)
e622:	movpsl	16(r9)
	addl2	#24, r9
	movab	e624, r10
	bicpsw	#^x40
	cvtrfl	d623, (r9)
e624:	movpsl	16(r9)
	addl2	#24, r9
	movab	e626, r10
	bicpsw	#^x40
	cvtfb	d625, (r9)
e626:	movpsl	16(r9)
	addl2	#24, r9
	movab	e628, r10
	bicpsw	#^x40
	cvtfw	d627, (r9)
e628:	movpsl	16(r9)
	addl2	#24, r9
	movab	e630, r10
	bicpsw	#^x40
	cvtfl	d629, (r9)
e630:	movpsl	16(r9)
	addl2	#24, r9
	movab	e632, r10
	bicpsw	#^x40
	cvtrfl	d631, (r9)
e632:	movpsl	16(r9)
	addl2	#24, r9
	movab	e634, r10
	bicpsw	#^x40
	cvtfb	d633, (r9)
e634:	movpsl	16(r9)
	addl2	#24, r9
	movab	e636, r10
	bicpsw	#^x40
	cvtfw	d635, (r9)
e636:	movpsl	16(r9)
	addl2	#24, r9
	movab	e638, r10
	bicpsw	#^x40
	cvtfl	d637, (r9)
e638:	movpsl	16(r9)
	addl2	#24, r9
	movab	e640, r10
	bicpsw	#^x40
	cvtrfl	d639, (r9)
e640:	movpsl	16(r9)
	addl2	#24, r9
	movab	e642, r10
	bicpsw	#^x40
	cvtfb	d641, (r9)
e642:	movpsl	16(r9)
	addl2	#24, r9
	movab	e644, r10
	bicpsw	#^x40
	cvtfw	d643, (r9)
e644:	movpsl	16(r9)
	addl2	#24, r9
	movab	e646, r10
	bicpsw	#^x40
	cvtfl	d645, (r9)
e646:	movpsl	16(r9)
	addl2	#24, r9
	movab	e648, r10
	bicpsw	#^x40
	cvtrfl	d647, (r9)
e648:	movpsl	16(r9)
	addl2	#24, r9
	movab	e650, r10
	bicpsw	#^x40
	cvtfb	d649, (r9)
e650:	movpsl	16(r9)
	addl2	#24, r9
	movab	e652, r10
	bicpsw	#^x40
	cvtfw	d651, (r9)
e652:	movpsl	16(r9)
	addl2	#24, r9
	movab	e654, r10
	bicpsw	#^x40
	cvtfl	d653, (r9)
e654:	movpsl	16(r9)
	addl2	#24, r9
	movab	e656, r10
	bicpsw	#^x40
	cvtrfl	d655, (r9)
e656:	movpsl	16(r9)
	addl2	#24, r9
	movab	e658, r10
	bicpsw	#^x40
	cvtfb	d657, (r9)
e658:	movpsl	16(r9)
	addl2	#24, r9
	movab	e660, r10
	bicpsw	#^x40
	cvtfw	d659, (r9)
e660:	movpsl	16(r9)
	addl2	#24, r9
	movab	e662, r10
	bicpsw	#^x40
	cvtfl	d661, (r9)
e662:	movpsl	16(r9)
	addl2	#24, r9
	movab	e664, r10
	bicpsw	#^x40
	cvtrfl	d663, (r9)
e664:	movpsl	16(r9)
	addl2	#24, r9
	movab	e666, r10
	bicpsw	#^x40
	cvtfb	d665, (r9)
e666:	movpsl	16(r9)
	addl2	#24, r9
	movab	e668, r10
	bicpsw	#^x40
	cvtfw	d667, (r9)
e668:	movpsl	16(r9)
	addl2	#24, r9
	movab	e670, r10
	bicpsw	#^x40
	cvtfl	d669, (r9)
e670:	movpsl	16(r9)
	addl2	#24, r9
	movab	e672, r10
	bicpsw	#^x40
	cvtrfl	d671, (r9)
e672:	movpsl	16(r9)
	addl2	#24, r9
	movab	e674, r10
	bicpsw	#^x40
	cvtfb	d673, (r9)
e674:	movpsl	16(r9)
	addl2	#24, r9
	movab	e676, r10
	bicpsw	#^x40
	cvtfw	d675, (r9)
e676:	movpsl	16(r9)
	addl2	#24, r9
	movab	e678, r10
	bicpsw	#^x40
	cvtfl	d677, (r9)
e678:	movpsl	16(r9)
	addl2	#24, r9
	movab	e680, r10
	bicpsw	#^x40
	cvtrfl	d679, (r9)
e680:	movpsl	16(r9)
	addl2	#24, r9
	movab	e682, r10
	bicpsw	#^x40
	cvtfb	d681, (r9)
e682:	movpsl	16(r9)
	addl2	#24, r9
	movab	e684, r10
	bicpsw	#^x40
	cvtfw	d683, (r9)
e684:	movpsl	16(r9)
	addl2	#24, r9
	movab	e686, r10
	bicpsw	#^x40
	cvtfl	d685, (r9)
e686:	movpsl	16(r9)
	addl2	#24, r9
	movab	e688, r10
	bicpsw	#^x40
	cvtrfl	d687, (r9)
e688:	movpsl	16(r9)
	addl2	#24, r9
	movab	e690, r10
	bicpsw	#^x40
	cvtfb	d689, (r9)
e690:	movpsl	16(r9)
	addl2	#24, r9
	movab	e692, r10
	bicpsw	#^x40
	cvtfw	d691, (r9)
e692:	movpsl	16(r9)
	addl2	#24, r9
	movab	e694, r10
	bicpsw	#^x40
	cvtfl	d693, (r9)
e694:	movpsl	16(r9)
	addl2	#24, r9
	movab	e696, r10
	bicpsw	#^x40
	cvtrfl	d695, (r9)
e696:	movpsl	16(r9)
	addl2	#24, r9
	movab	e698, r10
	bicpsw	#^x40
	cvtfb	d697, (r9)
e698:	movpsl	16(r9)
	addl2	#24, r9
	movab	e700, r10
	bicpsw	#^x40
	cvtfw	d699, (r9)
e700:	movpsl	16(r9)
	addl2	#24, r9
	movab	e702, r10
	bicpsw	#^x40
	cvtfl	d701, (r9)
e702:	movpsl	16(r9)
	addl2	#24, r9
	movab	e704, r10
	bicpsw	#^x40
	cvtrfl	d703, (r9)
e704:	movpsl	16(r9)
	addl2	#24, r9
	movab	e706, r10
	bicpsw	#^x40
	cvtfb	d705, (r9)
e706:	movpsl	16(r9)
	addl2	#24, r9
	movab	e708, r10
	bicpsw	#^x40
	cvtfw	d707, (r9)
e708:	movpsl	16(r9)
	addl2	#24, r9
	movab	e710, r10
	bicpsw	#^x40
	cvtfl	d709, (r9)
e710:	movpsl	16(r9)
	addl2	#24, r9
	movab	e712, r10
	bicpsw	#^x40
	cvtrfl	d711, (r9)
e712:	movpsl	16(r9)
	addl2	#24, r9
	movab	e714, r10
	bicpsw	#^x40
	cvtfb	d713, (r9)
e714:	movpsl	16(r9)
	addl2	#24, r9
	movab	e716, r10
	bicpsw	#^x40
	cvtfw	d715, (r9)
e716:	movpsl	16(r9)
	addl2	#24, r9
	movab	e718, r10
	bicpsw	#^x40
	cvtfl	d717, (r9)
e718:	movpsl	16(r9)
	addl2	#24, r9
	movab	e720, r10
	bicpsw	#^x40
	cvtrfl	d719, (r9)
e720:	movpsl	16(r9)
	addl2	#24, r9
	movab	e722, r10
	bicpsw	#^x40
	cvtfb	d721, (r9)
e722:	movpsl	16(r9)
	addl2	#24, r9
	movab	e724, r10
	bicpsw	#^x40
	cvtfw	d723, (r9)
e724:	movpsl	16(r9)
	addl2	#24, r9
	movab	e726, r10
	bicpsw	#^x40
	cvtfl	d725, (r9)
e726:	movpsl	16(r9)
	addl2	#24, r9
	movab	e728, r10
	bicpsw	#^x40
	cvtrfl	d727, (r9)
e728:	movpsl	16(r9)
	addl2	#24, r9
	movab	e730, r10
	bicpsw	#^x40
	cvtfb	d729, (r9)
e730:	movpsl	16(r9)
	addl2	#24, r9
	movab	e732, r10
	bicpsw	#^x40
	cvtfw	d731, (r9)
e732:	movpsl	16(r9)
	addl2	#24, r9
	movab	e734, r10
	bicpsw	#^x40
	cvtfl	d733, (r9)
e734:	movpsl	16(r9)
	addl2	#24, r9
	movab	e736, r10
	bicpsw	#^x40
	cvtrfl	d735, (r9)
e736:	movpsl	16(r9)
	addl2	#24, r9
	movab	e738, r10
	bicpsw	#^x40
	cvtfb	d737, (r9)
e738:	movpsl	16(r9)
	addl2	#24, r9
	movab	e740, r10
	bicpsw	#^x40
	cvtfw	d739, (r9)
e740:	movpsl	16(r9)
	addl2	#24, r9
	movab	e742, r10
	bicpsw	#^x40
	cvtfl	d741, (r9)
e742:	movpsl	16(r9)
	addl2	#24, r9
	movab	e744, r10
	bicpsw	#^x40
	cvtrfl	d743, (r9)
e744:	movpsl	16(r9)
	addl2	#24, r9
	movab	e746, r10
	bicpsw	#^x40
	cvtfb	d745, (r9)
e746:	movpsl	16(r9)
	addl2	#24, r9
	movab	e748, r10
	bicpsw	#^x40
	cvtfw	d747, (r9)
e748:	movpsl	16(r9)
	addl2	#24, r9
	movab	e750, r10
	bicpsw	#^x40
	cvtfl	d749, (r9)
e750:	movpsl	16(r9)
	addl2	#24, r9
	movab	e752, r10
	bicpsw	#^x40
	cvtrfl	d751, (r9)
e752:	movpsl	16(r9)
	addl2	#24, r9
	movab	e753, r10
	bicpsw	#^x40
	cvtlf	#^x0, (r9)
e753:	movpsl	16(r9)
	addl2	#24, r9
	movab	e754, r10
	bicpsw	#^x40
	cvtlf	#^x1, (r9)
e754:	movpsl	16(r9)
	addl2	#24, r9
	movab	e755, r10
	bicpsw	#^x40
	cvtlf	#^xFFFFFFFF, (r9)
e755:	movpsl	16(r9)
	addl2	#24, r9
	movab	e756, r10
	bicpsw	#^x40
	cvtlf	#^x7FFFFFFF, (r9)
e756:	movpsl	16(r9)
	addl2	#24, r9
	movab	e757, r10
	bicpsw	#^x40
	cvtlf	#^x80000000, (r9)
e757:	movpsl	16(r9)
	addl2	#24, r9
	movab	e758, r10
	bicpsw	#^x40
	cvtlf	#^x1000001, (r9)
e758:	movpsl	16(r9)
	addl2	#24, r9
	movab	e759, r10
	bicpsw	#^x40
	cvtlf	#^xFFFFFF, (r9)
e759:	movpsl	16(r9)
	addl2	#24, r9
	movab	e760, r10
	bicpsw	#^x40
	cvtlf	#^x1FFFFFF, (r9)
e760:	movpsl	16(r9)
	addl2	#24, r9
	movab	e761, r10
	bicpsw	#^x40
	cvtlf	#^xFEFFFFFF, (r9)
e761:	movpsl	16(r9)
	addl2	#24, r9
	movab	e762, r10
	bicpsw	#^x40
	cvtlf	#^x7FFFFF80, (r9)
e762:	movpsl	16(r9)
	addl2	#24, r9
	movab	e763, r10
	bicpsw	#^x40
	cvtlf	#^x7FFFFFC0, (r9)
e763:	movpsl	16(r9)
	addl2	#24, r9
	movab	e764, r10
	bicpsw	#^x40
	cvtlf	#^x7FFFFF7F, (r9)
e764:	movpsl	16(r9)
	addl2	#24, r9
	movab	e765, r10
	bicpsw	#^x40
	cvtlf	#^x55555555, (r9)
e765:	movpsl	16(r9)
	addl2	#24, r9
	movab	e768, r10
	bicpsw	#^x40
	emodf	d766, #^x0, d767, (r9), 4(r9)
e768:	movpsl	16(r9)
	addl2	#24, r9
	movab	e771, r10
	bispsw	#^x40
	emodf	d769, #^x0, d770, (r9), 4(r9)
e771:	movpsl	16(r9)
	addl2	#24, r9
	movab	e774, r10
	bicpsw	#^x40
	emodf	d772, #^x0, d773, (r9), 4(r9)
e774:	movpsl	16(r9)
	addl2	#24, r9
	movab	e777, r10
	bispsw	#^x40
	emodf	d775, #^x0, d776, (r9), 4(r9)
e777:	movpsl	16(r9)
	addl2	#24, r9
	movab	e780, r10
	bicpsw	#^x40
	emodf	d778, #^xFF, d779, (r9), 4(r9)
e780:	movpsl	16(r9)
	addl2	#24, r9
	movab	e783, r10
	bispsw	#^x40
	emodf	d781, #^xFF, d782, (r9), 4(r9)
e783:	movpsl	16(r9)
	addl2	#24, r9
	movab	e786, r10
	bicpsw	#^x40
	emodf	d784, #^x80, d785, (r9), 4(r9)
e786:	movpsl	16(r9)
	addl2	#24, r9
	movab	e789, r10
	bispsw	#^x40
	emodf	d787, #^x80, d788, (r9), 4(r9)
e789:	movpsl	16(r9)
	addl2	#24, r9
	movab	e792, r10
	bicpsw	#^x40
	emodf	d790, #^x0, d791, (r9), 4(r9)
e792:	movpsl	16(r9)
	addl2	#24, r9
	movab	e795, r10
	bispsw	#^x40
	emodf	d793, #^x0, d794, (r9), 4(r9)
e795:	movpsl	16(r9)
	addl2	#24, r9
	movab	e798, r10
	bicpsw	#^x40
	emodf	d796, #^x0, d797, (r9), 4(r9)
e798:	movpsl	16(r9)
	addl2	#24, r9
	movab	e801, r10
	bispsw	#^x40
	emodf	d799, #^x0, d800, (r9), 4(r9)
e801:	movpsl	16(r9)
	addl2	#24, r9
	movab	e804, r10
	bicpsw	#^x40
	emodf	d802, #^x0, d803, (r9), 4(r9)
e804:	movpsl	16(r9)
	addl2	#24, r9
	movab	e807, r10
	bispsw	#^x40
	emodf	d805, #^x0, d806, (r9), 4(r9)
e807:	movpsl	16(r9)
	addl2	#24, r9
	movab	e810, r10
	bicpsw	#^x40
	emodf	d808, #^x0, d809, (r9), 4(r9)
e810:	movpsl	16(r9)
	addl2	#24, r9
	movab	e813, r10
	bispsw	#^x40
	emodf	d811, #^x0, d812, (r9), 4(r9)
e813:	movpsl	16(r9)
	addl2	#24, r9
	movab	e816, r10
	bicpsw	#^x40
	emodf	d814, #^x0, d815, (r9), 4(r9)
e816:	movpsl	16(r9)
	addl2	#24, r9
	movab	e819, r10
	bispsw	#^x40
	emodf	d817, #^x0, d818, (r9), 4(r9)
e819:	movpsl	16(r9)
	addl2	#24, r9
	movab	e822, r10
	bicpsw	#^x40
	emodf	d820, #^x0, d821, (r9), 4(r9)
e822:	movpsl	16(r9)
	addl2	#24, r9
	movab	e825, r10
	bispsw	#^x40
	emodf	d823, #^x0, d824, (r9), 4(r9)
e825:	movpsl	16(r9)
	addl2	#24, r9
	movab	e828, r10
	bicpsw	#^x40
	emodf	d826, #^x0, d827, (r9), 4(r9)
e828:	movpsl	16(r9)
	addl2	#24, r9
	movab	e831, r10
	bispsw	#^x40
	emodf	d829, #^x0, d830, (r9), 4(r9)
e831:	movpsl	16(r9)
	addl2	#24, r9
	movab	e834, r10
	bicpsw	#^x40
	emodf	d832, #^x0, d833, (r9), 4(r9)
e834:	movpsl	16(r9)
	addl2	#24, r9
	movab	e837, r10
	bispsw	#^x40
	emodf	d835, #^x0, d836, (r9), 4(r9)
e837:	movpsl	16(r9)
	addl2	#24, r9
	movab	e840, r10
	bicpsw	#^x40
	emodf	d838, #^x0, d839, (r9), 4(r9)
e840:	movpsl	16(r9)
	addl2	#24, r9
	movab	e843, r10
	bispsw	#^x40
	emodf	d841, #^x0, d842, (r9), 4(r9)
e843:	movpsl	16(r9)
	addl2	#24, r9
	movab	e846, r10
	bicpsw	#^x40
	emodf	d844, #^x0, d845, (r9), 4(r9)
e846:	movpsl	16(r9)
	addl2	#24, r9
	movab	e849, r10
	bispsw	#^x40
	emodf	d847, #^x0, d848, (r9), 4(r9)
e849:	movpsl	16(r9)
	addl2	#24, r9
	movab	e851, r10
	bicpsw	#^x40
	polyf	d852, #2, d850
	movq	r0, (r9)
	movl	r3, 8(r9)
e851:	movpsl	16(r9)
	addl2	#24, r9
	movab	e854, r10
	bicpsw	#^x40
	polyf	d855, #2, d853
	movq	r0, (r9)
	movl	r3, 8(r9)
e854:	movpsl	16(r9)
	addl2	#24, r9
	movab	e857, r10
	bicpsw	#^x40
	polyf	d858, #3, d856
	movq	r0, (r9)
	movl	r3, 8(r9)
e857:	movpsl	16(r9)
	addl2	#24, r9
	movab	e860, r10
	bicpsw	#^x40
	polyf	d861, #2, d859
	movq	r0, (r9)
	movl	r3, 8(r9)
e860:	movpsl	16(r9)
	addl2	#24, r9
	movab	e863, r10
	bicpsw	#^x40
	polyf	d864, #1, d862
	movq	r0, (r9)
	movl	r3, 8(r9)
e863:	movpsl	16(r9)
	addl2	#24, r9
	movab	e865, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d867, d868, d866, t868
	brb	u868
t868:	incl	12(r9)
u868:	movq	d866, (r9)
e865:	movpsl	16(r9)
	addl2	#24, r9
	movab	e869, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d871, d872, d870, t872
	brb	u872
t872:	incl	12(r9)
u872:	movq	d870, (r9)
e869:	movpsl	16(r9)
	addl2	#24, r9
	movab	e873, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d875, d876, d874, t876
	brb	u876
t876:	incl	12(r9)
u876:	movq	d874, (r9)
e873:	movpsl	16(r9)
	addl2	#24, r9
	movab	e877, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d879, d880, d878, t880
	brb	u880
t880:	incl	12(r9)
u880:	movq	d878, (r9)
e877:	movpsl	16(r9)
	addl2	#24, r9
	movab	e881, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d883, d884, d882, t884
	brb	u884
t884:	incl	12(r9)
u884:	movq	d882, (r9)
e881:	movpsl	16(r9)
	addl2	#24, r9
	movab	e885, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d887, d888, d886, t888
	brb	u888
t888:	incl	12(r9)
u888:	movq	d886, (r9)
e885:	movpsl	16(r9)
	addl2	#24, r9
	movab	e889, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbf	d891, d892, d890, t892
	brb	u892
t892:	incl	12(r9)
u892:	movq	d890, (r9)
e889:	movpsl	16(r9)
	addl2	#24, r9
	movab	e895, r10
	bicpsw	#^x40
	addd3	d893, d894, (r9)
e895:	movpsl	16(r9)
	addl2	#24, r9
	movab	e898, r10
	bispsw	#^x40
	addd3	d896, d897, (r9)
e898:	movpsl	16(r9)
	addl2	#24, r9
	movab	e901, r10
	bicpsw	#^x40
	subd3	d899, d900, (r9)
e901:	movpsl	16(r9)
	addl2	#24, r9
	movab	e904, r10
	bicpsw	#^x40
	addd3	d902, d903, (r9)
e904:	movpsl	16(r9)
	addl2	#24, r9
	movab	e907, r10
	bispsw	#^x40
	addd3	d905, d906, (r9)
e907:	movpsl	16(r9)
	addl2	#24, r9
	movab	e910, r10
	bicpsw	#^x40
	subd3	d908, d909, (r9)
e910:	movpsl	16(r9)
	addl2	#24, r9
	movab	e913, r10
	bicpsw	#^x40
	addd3	d911, d912, (r9)
e913:	movpsl	16(r9)
	addl2	#24, r9
	movab	e916, r10
	bispsw	#^x40
	addd3	d914, d915, (r9)
e916:	movpsl	16(r9)
	addl2	#24, r9
	movab	e919, r10
	bicpsw	#^x40
	subd3	d917, d918, (r9)
e919:	movpsl	16(r9)
	addl2	#24, r9
	movab	e922, r10
	bicpsw	#^x40
	addd3	d920, d921, (r9)
e922:	movpsl	16(r9)
	addl2	#24, r9
	movab	e925, r10
	bispsw	#^x40
	addd3	d923, d924, (r9)
e925:	movpsl	16(r9)
	addl2	#24, r9
	movab	e928, r10
	bicpsw	#^x40
	subd3	d926, d927, (r9)
e928:	movpsl	16(r9)
	addl2	#24, r9
	movab	e931, r10
	bicpsw	#^x40
	addd3	d929, d930, (r9)
e931:	movpsl	16(r9)
	addl2	#24, r9
	movab	e934, r10
	bispsw	#^x40
	addd3	d932, d933, (r9)
e934:	movpsl	16(r9)
	addl2	#24, r9
	movab	e937, r10
	bicpsw	#^x40
	subd3	d935, d936, (r9)
e937:	movpsl	16(r9)
	addl2	#24, r9
	movab	e940, r10
	bicpsw	#^x40
	addd3	d938, d939, (r9)
e940:	movpsl	16(r9)
	addl2	#24, r9
	movab	e943, r10
	bispsw	#^x40
	addd3	d941, d942, (r9)
e943:	movpsl	16(r9)
	addl2	#24, r9
	movab	e946, r10
	bicpsw	#^x40
	subd3	d944, d945, (r9)
e946:	movpsl	16(r9)
	addl2	#24, r9
	movab	e949, r10
	bicpsw	#^x40
	addd3	d947, d948, (r9)
e949:	movpsl	16(r9)
	addl2	#24, r9
	movab	e952, r10
	bispsw	#^x40
	addd3	d950, d951, (r9)
e952:	movpsl	16(r9)
	addl2	#24, r9
	movab	e955, r10
	bicpsw	#^x40
	subd3	d953, d954, (r9)
e955:	movpsl	16(r9)
	addl2	#24, r9
	movab	e958, r10
	bicpsw	#^x40
	addd3	d956, d957, (r9)
e958:	movpsl	16(r9)
	addl2	#24, r9
	movab	e961, r10
	bispsw	#^x40
	addd3	d959, d960, (r9)
e961:	movpsl	16(r9)
	addl2	#24, r9
	movab	e964, r10
	bicpsw	#^x40
	subd3	d962, d963, (r9)
e964:	movpsl	16(r9)
	addl2	#24, r9
	movab	e967, r10
	bicpsw	#^x40
	addd3	d965, d966, (r9)
e967:	movpsl	16(r9)
	addl2	#24, r9
	movab	e970, r10
	bispsw	#^x40
	addd3	d968, d969, (r9)
e970:	movpsl	16(r9)
	addl2	#24, r9
	movab	e973, r10
	bicpsw	#^x40
	subd3	d971, d972, (r9)
e973:	movpsl	16(r9)
	addl2	#24, r9
	movab	e976, r10
	bicpsw	#^x40
	addd3	d974, d975, (r9)
e976:	movpsl	16(r9)
	addl2	#24, r9
	movab	e979, r10
	bispsw	#^x40
	addd3	d977, d978, (r9)
e979:	movpsl	16(r9)
	addl2	#24, r9
	movab	e982, r10
	bicpsw	#^x40
	subd3	d980, d981, (r9)
e982:	movpsl	16(r9)
	addl2	#24, r9
	movab	e985, r10
	bicpsw	#^x40
	addd3	d983, d984, (r9)
e985:	movpsl	16(r9)
	addl2	#24, r9
	movab	e988, r10
	bispsw	#^x40
	addd3	d986, d987, (r9)
e988:	movpsl	16(r9)
	addl2	#24, r9
	movab	e991, r10
	bicpsw	#^x40
	subd3	d989, d990, (r9)
e991:	movpsl	16(r9)
	addl2	#24, r9
	movab	e994, r10
	bicpsw	#^x40
	addd3	d992, d993, (r9)
e994:	movpsl	16(r9)
	addl2	#24, r9
	movab	e997, r10
	bispsw	#^x40
	addd3	d995, d996, (r9)
e997:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1000, r10
	bicpsw	#^x40
	subd3	d998, d999, (r9)
e1000:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1003, r10
	bicpsw	#^x40
	addd3	d1001, d1002, (r9)
e1003:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1006, r10
	bispsw	#^x40
	addd3	d1004, d1005, (r9)
e1006:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1009, r10
	bicpsw	#^x40
	subd3	d1007, d1008, (r9)
e1009:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1012, r10
	bicpsw	#^x40
	addd3	d1010, d1011, (r9)
e1012:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1015, r10
	bispsw	#^x40
	addd3	d1013, d1014, (r9)
e1015:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1018, r10
	bicpsw	#^x40
	subd3	d1016, d1017, (r9)
e1018:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1021, r10
	bicpsw	#^x40
	addd3	d1019, d1020, (r9)
e1021:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1024, r10
	bispsw	#^x40
	addd3	d1022, d1023, (r9)
e1024:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1027, r10
	bicpsw	#^x40
	subd3	d1025, d1026, (r9)
e1027:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1030, r10
	bicpsw	#^x40
	addd3	d1028, d1029, (r9)
e1030:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1033, r10
	bispsw	#^x40
	addd3	d1031, d1032, (r9)
e1033:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1036, r10
	bicpsw	#^x40
	subd3	d1034, d1035, (r9)
e1036:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1039, r10
	bicpsw	#^x40
	addd3	d1037, d1038, (r9)
e1039:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1042, r10
	bispsw	#^x40
	addd3	d1040, d1041, (r9)
e1042:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1045, r10
	bicpsw	#^x40
	subd3	d1043, d1044, (r9)
e1045:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1048, r10
	bicpsw	#^x40
	addd3	d1046, d1047, (r9)
e1048:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1051, r10
	bispsw	#^x40
	addd3	d1049, d1050, (r9)
e1051:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1054, r10
	bicpsw	#^x40
	subd3	d1052, d1053, (r9)
e1054:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1057, r10
	bicpsw	#^x40
	addd3	d1055, d1056, (r9)
e1057:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1060, r10
	bispsw	#^x40
	addd3	d1058, d1059, (r9)
e1060:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1063, r10
	bicpsw	#^x40
	subd3	d1061, d1062, (r9)
e1063:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1066, r10
	bicpsw	#^x40
	addd3	d1064, d1065, (r9)
e1066:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1069, r10
	bispsw	#^x40
	addd3	d1067, d1068, (r9)
e1069:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1072, r10
	bicpsw	#^x40
	subd3	d1070, d1071, (r9)
e1072:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1075, r10
	bicpsw	#^x40
	addd3	d1073, d1074, (r9)
e1075:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1078, r10
	bispsw	#^x40
	addd3	d1076, d1077, (r9)
e1078:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1081, r10
	bicpsw	#^x40
	subd3	d1079, d1080, (r9)
e1081:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1084, r10
	bicpsw	#^x40
	addd3	d1082, d1083, (r9)
e1084:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1087, r10
	bispsw	#^x40
	addd3	d1085, d1086, (r9)
e1087:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1090, r10
	bicpsw	#^x40
	subd3	d1088, d1089, (r9)
e1090:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1093, r10
	bicpsw	#^x40
	addd3	d1091, d1092, (r9)
e1093:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1096, r10
	bispsw	#^x40
	addd3	d1094, d1095, (r9)
e1096:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1099, r10
	bicpsw	#^x40
	subd3	d1097, d1098, (r9)
e1099:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1102, r10
	bicpsw	#^x40
	addd3	d1100, d1101, (r9)
e1102:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1105, r10
	bispsw	#^x40
	addd3	d1103, d1104, (r9)
e1105:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1108, r10
	bicpsw	#^x40
	subd3	d1106, d1107, (r9)
e1108:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1111, r10
	bicpsw	#^x40
	muld3	d1109, d1110, (r9)
e1111:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1114, r10
	bicpsw	#^x40
	divd3	d1112, d1113, (r9)
e1114:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1117, r10
	bicpsw	#^x40
	divd3	d1115, d1116, (r9)
e1117:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1120, r10
	bispsw	#^x40
	muld3	d1118, d1119, (r9)
e1120:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1123, r10
	bispsw	#^x40
	divd3	d1121, d1122, (r9)
e1123:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1126, r10
	bispsw	#^x40
	divd3	d1124, d1125, (r9)
e1126:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1129, r10
	bicpsw	#^x40
	muld3	d1127, d1128, (r9)
e1129:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1132, r10
	bicpsw	#^x40
	divd3	d1130, d1131, (r9)
e1132:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1135, r10
	bicpsw	#^x40
	divd3	d1133, d1134, (r9)
e1135:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1138, r10
	bispsw	#^x40
	muld3	d1136, d1137, (r9)
e1138:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1141, r10
	bispsw	#^x40
	divd3	d1139, d1140, (r9)
e1141:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1144, r10
	bispsw	#^x40
	divd3	d1142, d1143, (r9)
e1144:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1147, r10
	bicpsw	#^x40
	muld3	d1145, d1146, (r9)
e1147:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1150, r10
	bicpsw	#^x40
	divd3	d1148, d1149, (r9)
e1150:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1153, r10
	bicpsw	#^x40
	divd3	d1151, d1152, (r9)
e1153:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1156, r10
	bispsw	#^x40
	muld3	d1154, d1155, (r9)
e1156:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1159, r10
	bispsw	#^x40
	divd3	d1157, d1158, (r9)
e1159:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1162, r10
	bispsw	#^x40
	divd3	d1160, d1161, (r9)
e1162:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1165, r10
	bicpsw	#^x40
	muld3	d1163, d1164, (r9)
e1165:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1168, r10
	bicpsw	#^x40
	divd3	d1166, d1167, (r9)
e1168:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1171, r10
	bicpsw	#^x40
	divd3	d1169, d1170, (r9)
e1171:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1174, r10
	bispsw	#^x40
	muld3	d1172, d1173, (r9)
e1174:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1177, r10
	bispsw	#^x40
	divd3	d1175, d1176, (r9)
e1177:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1180, r10
	bispsw	#^x40
	divd3	d1178, d1179, (r9)
e1180:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1183, r10
	bicpsw	#^x40
	muld3	d1181, d1182, (r9)
e1183:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1186, r10
	bicpsw	#^x40
	divd3	d1184, d1185, (r9)
e1186:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1189, r10
	bicpsw	#^x40
	divd3	d1187, d1188, (r9)
e1189:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1192, r10
	bispsw	#^x40
	muld3	d1190, d1191, (r9)
e1192:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1195, r10
	bispsw	#^x40
	divd3	d1193, d1194, (r9)
e1195:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1198, r10
	bispsw	#^x40
	divd3	d1196, d1197, (r9)
e1198:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1201, r10
	bicpsw	#^x40
	muld3	d1199, d1200, (r9)
e1201:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1204, r10
	bicpsw	#^x40
	divd3	d1202, d1203, (r9)
e1204:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1207, r10
	bicpsw	#^x40
	divd3	d1205, d1206, (r9)
e1207:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1210, r10
	bispsw	#^x40
	muld3	d1208, d1209, (r9)
e1210:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1213, r10
	bispsw	#^x40
	divd3	d1211, d1212, (r9)
e1213:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1216, r10
	bispsw	#^x40
	divd3	d1214, d1215, (r9)
e1216:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1219, r10
	bicpsw	#^x40
	muld3	d1217, d1218, (r9)
e1219:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1222, r10
	bicpsw	#^x40
	divd3	d1220, d1221, (r9)
e1222:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1225, r10
	bicpsw	#^x40
	divd3	d1223, d1224, (r9)
e1225:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1228, r10
	bispsw	#^x40
	muld3	d1226, d1227, (r9)
e1228:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1231, r10
	bispsw	#^x40
	divd3	d1229, d1230, (r9)
e1231:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1234, r10
	bispsw	#^x40
	divd3	d1232, d1233, (r9)
e1234:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1237, r10
	bicpsw	#^x40
	muld3	d1235, d1236, (r9)
e1237:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1240, r10
	bicpsw	#^x40
	divd3	d1238, d1239, (r9)
e1240:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1243, r10
	bicpsw	#^x40
	divd3	d1241, d1242, (r9)
e1243:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1246, r10
	bispsw	#^x40
	muld3	d1244, d1245, (r9)
e1246:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1249, r10
	bispsw	#^x40
	divd3	d1247, d1248, (r9)
e1249:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1252, r10
	bispsw	#^x40
	divd3	d1250, d1251, (r9)
e1252:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1255, r10
	bicpsw	#^x40
	muld3	d1253, d1254, (r9)
e1255:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1258, r10
	bicpsw	#^x40
	divd3	d1256, d1257, (r9)
e1258:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1261, r10
	bicpsw	#^x40
	divd3	d1259, d1260, (r9)
e1261:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1264, r10
	bispsw	#^x40
	muld3	d1262, d1263, (r9)
e1264:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1267, r10
	bispsw	#^x40
	divd3	d1265, d1266, (r9)
e1267:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1270, r10
	bispsw	#^x40
	divd3	d1268, d1269, (r9)
e1270:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1273, r10
	bicpsw	#^x40
	muld3	d1271, d1272, (r9)
e1273:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1276, r10
	bicpsw	#^x40
	divd3	d1274, d1275, (r9)
e1276:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1279, r10
	bicpsw	#^x40
	divd3	d1277, d1278, (r9)
e1279:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1282, r10
	bispsw	#^x40
	muld3	d1280, d1281, (r9)
e1282:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1285, r10
	bispsw	#^x40
	divd3	d1283, d1284, (r9)
e1285:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1288, r10
	bispsw	#^x40
	divd3	d1286, d1287, (r9)
e1288:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1291, r10
	bicpsw	#^x40
	muld3	d1289, d1290, (r9)
e1291:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1294, r10
	bicpsw	#^x40
	divd3	d1292, d1293, (r9)
e1294:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1297, r10
	bicpsw	#^x40
	divd3	d1295, d1296, (r9)
e1297:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1300, r10
	bispsw	#^x40
	muld3	d1298, d1299, (r9)
e1300:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1303, r10
	bispsw	#^x40
	divd3	d1301, d1302, (r9)
e1303:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1306, r10
	bispsw	#^x40
	divd3	d1304, d1305, (r9)
e1306:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1309, r10
	bicpsw	#^x40
	muld3	d1307, d1308, (r9)
e1309:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1312, r10
	bicpsw	#^x40
	divd3	d1310, d1311, (r9)
e1312:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1315, r10
	bicpsw	#^x40
	divd3	d1313, d1314, (r9)
e1315:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1318, r10
	bispsw	#^x40
	muld3	d1316, d1317, (r9)
e1318:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1321, r10
	bispsw	#^x40
	divd3	d1319, d1320, (r9)
e1321:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1324, r10
	bispsw	#^x40
	divd3	d1322, d1323, (r9)
e1324:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1327, r10
	bicpsw	#^x40
	muld3	d1325, d1326, (r9)
e1327:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1330, r10
	bicpsw	#^x40
	divd3	d1328, d1329, (r9)
e1330:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1333, r10
	bicpsw	#^x40
	divd3	d1331, d1332, (r9)
e1333:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1336, r10
	bispsw	#^x40
	muld3	d1334, d1335, (r9)
e1336:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1339, r10
	bispsw	#^x40
	divd3	d1337, d1338, (r9)
e1339:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1342, r10
	bispsw	#^x40
	divd3	d1340, d1341, (r9)
e1342:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1345, r10
	bicpsw	#^x40
	muld3	d1343, d1344, (r9)
e1345:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1348, r10
	bicpsw	#^x40
	divd3	d1346, d1347, (r9)
e1348:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1351, r10
	bicpsw	#^x40
	divd3	d1349, d1350, (r9)
e1351:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1354, r10
	bispsw	#^x40
	muld3	d1352, d1353, (r9)
e1354:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1357, r10
	bispsw	#^x40
	divd3	d1355, d1356, (r9)
e1357:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1360, r10
	bispsw	#^x40
	divd3	d1358, d1359, (r9)
e1360:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1363, r10
	bicpsw	#^x40
	muld3	d1361, d1362, (r9)
e1363:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1366, r10
	bicpsw	#^x40
	divd3	d1364, d1365, (r9)
e1366:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1369, r10
	bicpsw	#^x40
	divd3	d1367, d1368, (r9)
e1369:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1372, r10
	bispsw	#^x40
	muld3	d1370, d1371, (r9)
e1372:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1375, r10
	bispsw	#^x40
	divd3	d1373, d1374, (r9)
e1375:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1378, r10
	bispsw	#^x40
	divd3	d1376, d1377, (r9)
e1378:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1381, r10
	bicpsw	#^x40
	muld3	d1379, d1380, (r9)
e1381:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1384, r10
	bicpsw	#^x40
	divd3	d1382, d1383, (r9)
e1384:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1387, r10
	bicpsw	#^x40
	divd3	d1385, d1386, (r9)
e1387:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1390, r10
	bispsw	#^x40
	muld3	d1388, d1389, (r9)
e1390:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1393, r10
	bispsw	#^x40
	divd3	d1391, d1392, (r9)
e1393:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1396, r10
	bispsw	#^x40
	divd3	d1394, d1395, (r9)
e1396:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1399, r10
	bicpsw	#^x40
	divd3	d1397, d1398, (r9)
e1399:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1402, r10
	bicpsw	#^x40
	divd3	d1400, d1401, (r9)
e1402:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1405, r10
	bicpsw	#^x40
	divd3	d1403, d1404, (r9)
e1405:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1408, r10
	bicpsw	#^x40
	divd3	d1406, d1407, (r9)
e1408:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1411, r10
	bicpsw	#^x40
	divd3	d1409, d1410, (r9)
e1411:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1414, r10
	bicpsw	#^x40
	divd3	d1412, d1413, (r9)
e1414:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1417, r10
	bicpsw	#^x40
	divd3	d1415, d1416, (r9)
e1417:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1420, r10
	bicpsw	#^x40
	divd3	d1418, d1419, (r9)
e1420:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1422, r10
	bicpsw	#^x40
	cvtdb	d1421, (r9)
e1422:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1424, r10
	bicpsw	#^x40
	cvtdw	d1423, (r9)
e1424:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1426, r10
	bicpsw	#^x40
	cvtdl	d1425, (r9)
e1426:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1428, r10
	bicpsw	#^x40
	cvtrdl	d1427, (r9)
e1428:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1430, r10
	bicpsw	#^x40
	cvtdb	d1429, (r9)
e1430:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1432, r10
	bicpsw	#^x40
	cvtdw	d1431, (r9)
e1432:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1434, r10
	bicpsw	#^x40
	cvtdl	d1433, (r9)
e1434:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1436, r10
	bicpsw	#^x40
	cvtrdl	d1435, (r9)
e1436:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1438, r10
	bicpsw	#^x40
	cvtdb	d1437, (r9)
e1438:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1440, r10
	bicpsw	#^x40
	cvtdw	d1439, (r9)
e1440:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1442, r10
	bicpsw	#^x40
	cvtdl	d1441, (r9)
e1442:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1444, r10
	bicpsw	#^x40
	cvtrdl	d1443, (r9)
e1444:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1446, r10
	bicpsw	#^x40
	cvtdb	d1445, (r9)
e1446:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1448, r10
	bicpsw	#^x40
	cvtdw	d1447, (r9)
e1448:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1450, r10
	bicpsw	#^x40
	cvtdl	d1449, (r9)
e1450:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1452, r10
	bicpsw	#^x40
	cvtrdl	d1451, (r9)
e1452:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1454, r10
	bicpsw	#^x40
	cvtdb	d1453, (r9)
e1454:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1456, r10
	bicpsw	#^x40
	cvtdw	d1455, (r9)
e1456:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1458, r10
	bicpsw	#^x40
	cvtdl	d1457, (r9)
e1458:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1460, r10
	bicpsw	#^x40
	cvtrdl	d1459, (r9)
e1460:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1462, r10
	bicpsw	#^x40
	cvtdb	d1461, (r9)
e1462:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1464, r10
	bicpsw	#^x40
	cvtdw	d1463, (r9)
e1464:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1466, r10
	bicpsw	#^x40
	cvtdl	d1465, (r9)
e1466:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1468, r10
	bicpsw	#^x40
	cvtrdl	d1467, (r9)
e1468:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1470, r10
	bicpsw	#^x40
	cvtdb	d1469, (r9)
e1470:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1472, r10
	bicpsw	#^x40
	cvtdw	d1471, (r9)
e1472:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1474, r10
	bicpsw	#^x40
	cvtdl	d1473, (r9)
e1474:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1476, r10
	bicpsw	#^x40
	cvtrdl	d1475, (r9)
e1476:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1478, r10
	bicpsw	#^x40
	cvtdb	d1477, (r9)
e1478:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1480, r10
	bicpsw	#^x40
	cvtdw	d1479, (r9)
e1480:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1482, r10
	bicpsw	#^x40
	cvtdl	d1481, (r9)
e1482:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1484, r10
	bicpsw	#^x40
	cvtrdl	d1483, (r9)
e1484:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1486, r10
	bicpsw	#^x40
	cvtdb	d1485, (r9)
e1486:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1488, r10
	bicpsw	#^x40
	cvtdw	d1487, (r9)
e1488:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1490, r10
	bicpsw	#^x40
	cvtdl	d1489, (r9)
e1490:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1492, r10
	bicpsw	#^x40
	cvtrdl	d1491, (r9)
e1492:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1494, r10
	bicpsw	#^x40
	cvtdb	d1493, (r9)
e1494:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1496, r10
	bicpsw	#^x40
	cvtdw	d1495, (r9)
e1496:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1498, r10
	bicpsw	#^x40
	cvtdl	d1497, (r9)
e1498:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1500, r10
	bicpsw	#^x40
	cvtrdl	d1499, (r9)
e1500:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1502, r10
	bicpsw	#^x40
	cvtdb	d1501, (r9)
e1502:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1504, r10
	bicpsw	#^x40
	cvtdw	d1503, (r9)
e1504:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1506, r10
	bicpsw	#^x40
	cvtdl	d1505, (r9)
e1506:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1508, r10
	bicpsw	#^x40
	cvtrdl	d1507, (r9)
e1508:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1510, r10
	bicpsw	#^x40
	cvtdb	d1509, (r9)
e1510:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1512, r10
	bicpsw	#^x40
	cvtdw	d1511, (r9)
e1512:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1514, r10
	bicpsw	#^x40
	cvtdl	d1513, (r9)
e1514:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1516, r10
	bicpsw	#^x40
	cvtrdl	d1515, (r9)
e1516:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1518, r10
	bicpsw	#^x40
	cvtdb	d1517, (r9)
e1518:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1520, r10
	bicpsw	#^x40
	cvtdw	d1519, (r9)
e1520:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1522, r10
	bicpsw	#^x40
	cvtdl	d1521, (r9)
e1522:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1524, r10
	bicpsw	#^x40
	cvtrdl	d1523, (r9)
e1524:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1526, r10
	bicpsw	#^x40
	cvtdb	d1525, (r9)
e1526:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1528, r10
	bicpsw	#^x40
	cvtdw	d1527, (r9)
e1528:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1530, r10
	bicpsw	#^x40
	cvtdl	d1529, (r9)
e1530:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1532, r10
	bicpsw	#^x40
	cvtrdl	d1531, (r9)
e1532:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1534, r10
	bicpsw	#^x40
	cvtdb	d1533, (r9)
e1534:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1536, r10
	bicpsw	#^x40
	cvtdw	d1535, (r9)
e1536:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1538, r10
	bicpsw	#^x40
	cvtdl	d1537, (r9)
e1538:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1540, r10
	bicpsw	#^x40
	cvtrdl	d1539, (r9)
e1540:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1542, r10
	bicpsw	#^x40
	cvtdb	d1541, (r9)
e1542:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1544, r10
	bicpsw	#^x40
	cvtdw	d1543, (r9)
e1544:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1546, r10
	bicpsw	#^x40
	cvtdl	d1545, (r9)
e1546:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1548, r10
	bicpsw	#^x40
	cvtrdl	d1547, (r9)
e1548:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1550, r10
	bicpsw	#^x40
	cvtdb	d1549, (r9)
e1550:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1552, r10
	bicpsw	#^x40
	cvtdw	d1551, (r9)
e1552:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1554, r10
	bicpsw	#^x40
	cvtdl	d1553, (r9)
e1554:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1556, r10
	bicpsw	#^x40
	cvtrdl	d1555, (r9)
e1556:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1558, r10
	bicpsw	#^x40
	cvtdb	d1557, (r9)
e1558:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1560, r10
	bicpsw	#^x40
	cvtdw	d1559, (r9)
e1560:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1562, r10
	bicpsw	#^x40
	cvtdl	d1561, (r9)
e1562:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1564, r10
	bicpsw	#^x40
	cvtrdl	d1563, (r9)
e1564:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1566, r10
	bicpsw	#^x40
	cvtdb	d1565, (r9)
e1566:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1568, r10
	bicpsw	#^x40
	cvtdw	d1567, (r9)
e1568:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1570, r10
	bicpsw	#^x40
	cvtdl	d1569, (r9)
e1570:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1572, r10
	bicpsw	#^x40
	cvtrdl	d1571, (r9)
e1572:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1574, r10
	bicpsw	#^x40
	cvtdb	d1573, (r9)
e1574:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1576, r10
	bicpsw	#^x40
	cvtdw	d1575, (r9)
e1576:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1578, r10
	bicpsw	#^x40
	cvtdl	d1577, (r9)
e1578:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1580, r10
	bicpsw	#^x40
	cvtrdl	d1579, (r9)
e1580:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1582, r10
	bicpsw	#^x40
	cvtdb	d1581, (r9)
e1582:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1584, r10
	bicpsw	#^x40
	cvtdw	d1583, (r9)
e1584:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1586, r10
	bicpsw	#^x40
	cvtdl	d1585, (r9)
e1586:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1588, r10
	bicpsw	#^x40
	cvtrdl	d1587, (r9)
e1588:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1590, r10
	bicpsw	#^x40
	cvtdb	d1589, (r9)
e1590:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1592, r10
	bicpsw	#^x40
	cvtdw	d1591, (r9)
e1592:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1594, r10
	bicpsw	#^x40
	cvtdl	d1593, (r9)
e1594:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1596, r10
	bicpsw	#^x40
	cvtrdl	d1595, (r9)
e1596:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1598, r10
	bicpsw	#^x40
	cvtdb	d1597, (r9)
e1598:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1600, r10
	bicpsw	#^x40
	cvtdw	d1599, (r9)
e1600:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1602, r10
	bicpsw	#^x40
	cvtdl	d1601, (r9)
e1602:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1604, r10
	bicpsw	#^x40
	cvtrdl	d1603, (r9)
e1604:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1606, r10
	bicpsw	#^x40
	cvtdb	d1605, (r9)
e1606:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1608, r10
	bicpsw	#^x40
	cvtdw	d1607, (r9)
e1608:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1610, r10
	bicpsw	#^x40
	cvtdl	d1609, (r9)
e1610:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1612, r10
	bicpsw	#^x40
	cvtrdl	d1611, (r9)
e1612:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1614, r10
	bicpsw	#^x40
	cvtdb	d1613, (r9)
e1614:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1616, r10
	bicpsw	#^x40
	cvtdw	d1615, (r9)
e1616:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1618, r10
	bicpsw	#^x40
	cvtdl	d1617, (r9)
e1618:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1620, r10
	bicpsw	#^x40
	cvtrdl	d1619, (r9)
e1620:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1622, r10
	bicpsw	#^x40
	cvtdb	d1621, (r9)
e1622:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1624, r10
	bicpsw	#^x40
	cvtdw	d1623, (r9)
e1624:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1626, r10
	bicpsw	#^x40
	cvtdl	d1625, (r9)
e1626:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1628, r10
	bicpsw	#^x40
	cvtrdl	d1627, (r9)
e1628:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1630, r10
	bicpsw	#^x40
	cvtdb	d1629, (r9)
e1630:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1632, r10
	bicpsw	#^x40
	cvtdw	d1631, (r9)
e1632:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1634, r10
	bicpsw	#^x40
	cvtdl	d1633, (r9)
e1634:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1636, r10
	bicpsw	#^x40
	cvtrdl	d1635, (r9)
e1636:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1638, r10
	bicpsw	#^x40
	cvtdb	d1637, (r9)
e1638:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1640, r10
	bicpsw	#^x40
	cvtdw	d1639, (r9)
e1640:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1642, r10
	bicpsw	#^x40
	cvtdl	d1641, (r9)
e1642:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1644, r10
	bicpsw	#^x40
	cvtrdl	d1643, (r9)
e1644:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1645, r10
	bicpsw	#^x40
	cvtld	#^x0, (r9)
e1645:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1646, r10
	bicpsw	#^x40
	cvtld	#^x1, (r9)
e1646:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1647, r10
	bicpsw	#^x40
	cvtld	#^xFFFFFFFF, (r9)
e1647:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1648, r10
	bicpsw	#^x40
	cvtld	#^x7FFFFFFF, (r9)
e1648:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1649, r10
	bicpsw	#^x40
	cvtld	#^x80000000, (r9)
e1649:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1650, r10
	bicpsw	#^x40
	cvtld	#^x1000001, (r9)
e1650:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1651, r10
	bicpsw	#^x40
	cvtld	#^xFFFFFF, (r9)
e1651:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1652, r10
	bicpsw	#^x40
	cvtld	#^x1FFFFFF, (r9)
e1652:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1653, r10
	bicpsw	#^x40
	cvtld	#^xFEFFFFFF, (r9)
e1653:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1654, r10
	bicpsw	#^x40
	cvtld	#^x7FFFFF80, (r9)
e1654:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1655, r10
	bicpsw	#^x40
	cvtld	#^x7FFFFFC0, (r9)
e1655:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1656, r10
	bicpsw	#^x40
	cvtld	#^x7FFFFF7F, (r9)
e1656:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1657, r10
	bicpsw	#^x40
	cvtld	#^x55555555, (r9)
e1657:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1660, r10
	bicpsw	#^x40
	emodd	d1658, #^x0, d1659, (r9), 4(r9)
e1660:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1663, r10
	bispsw	#^x40
	emodd	d1661, #^x0, d1662, (r9), 4(r9)
e1663:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1666, r10
	bicpsw	#^x40
	emodd	d1664, #^x0, d1665, (r9), 4(r9)
e1666:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1669, r10
	bispsw	#^x40
	emodd	d1667, #^x0, d1668, (r9), 4(r9)
e1669:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1672, r10
	bicpsw	#^x40
	emodd	d1670, #^xFF, d1671, (r9), 4(r9)
e1672:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1675, r10
	bispsw	#^x40
	emodd	d1673, #^xFF, d1674, (r9), 4(r9)
e1675:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1678, r10
	bicpsw	#^x40
	emodd	d1676, #^x80, d1677, (r9), 4(r9)
e1678:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1681, r10
	bispsw	#^x40
	emodd	d1679, #^x80, d1680, (r9), 4(r9)
e1681:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1684, r10
	bicpsw	#^x40
	emodd	d1682, #^x0, d1683, (r9), 4(r9)
e1684:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1687, r10
	bispsw	#^x40
	emodd	d1685, #^x0, d1686, (r9), 4(r9)
e1687:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1690, r10
	bicpsw	#^x40
	emodd	d1688, #^x0, d1689, (r9), 4(r9)
e1690:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1693, r10
	bispsw	#^x40
	emodd	d1691, #^x0, d1692, (r9), 4(r9)
e1693:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1696, r10
	bicpsw	#^x40
	emodd	d1694, #^x0, d1695, (r9), 4(r9)
e1696:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1699, r10
	bispsw	#^x40
	emodd	d1697, #^x0, d1698, (r9), 4(r9)
e1699:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1702, r10
	bicpsw	#^x40
	emodd	d1700, #^x0, d1701, (r9), 4(r9)
e1702:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1705, r10
	bispsw	#^x40
	emodd	d1703, #^x0, d1704, (r9), 4(r9)
e1705:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1708, r10
	bicpsw	#^x40
	emodd	d1706, #^x0, d1707, (r9), 4(r9)
e1708:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1711, r10
	bispsw	#^x40
	emodd	d1709, #^x0, d1710, (r9), 4(r9)
e1711:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1714, r10
	bicpsw	#^x40
	emodd	d1712, #^x0, d1713, (r9), 4(r9)
e1714:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1717, r10
	bispsw	#^x40
	emodd	d1715, #^x0, d1716, (r9), 4(r9)
e1717:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1720, r10
	bicpsw	#^x40
	emodd	d1718, #^x0, d1719, (r9), 4(r9)
e1720:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1723, r10
	bispsw	#^x40
	emodd	d1721, #^x0, d1722, (r9), 4(r9)
e1723:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1726, r10
	bicpsw	#^x40
	emodd	d1724, #^x0, d1725, (r9), 4(r9)
e1726:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1729, r10
	bispsw	#^x40
	emodd	d1727, #^x0, d1728, (r9), 4(r9)
e1729:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1732, r10
	bicpsw	#^x40
	emodd	d1730, #^x0, d1731, (r9), 4(r9)
e1732:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1735, r10
	bispsw	#^x40
	emodd	d1733, #^x0, d1734, (r9), 4(r9)
e1735:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1738, r10
	bicpsw	#^x40
	emodd	d1736, #^x0, d1737, (r9), 4(r9)
e1738:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1741, r10
	bispsw	#^x40
	emodd	d1739, #^x0, d1740, (r9), 4(r9)
e1741:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1743, r10
	bicpsw	#^x40
	polyd	d1744, #2, d1742
	movq	r0, (r9)
	movl	r3, 8(r9)
e1743:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1746, r10
	bicpsw	#^x40
	polyd	d1747, #2, d1745
	movq	r0, (r9)
	movl	r3, 8(r9)
e1746:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1749, r10
	bicpsw	#^x40
	polyd	d1750, #3, d1748
	movq	r0, (r9)
	movl	r3, 8(r9)
e1749:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1752, r10
	bicpsw	#^x40
	polyd	d1753, #2, d1751
	movq	r0, (r9)
	movl	r3, 8(r9)
e1752:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1755, r10
	bicpsw	#^x40
	polyd	d1756, #1, d1754
	movq	r0, (r9)
	movl	r3, 8(r9)
e1755:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1757, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1759, d1760, d1758, t1760
	brb	u1760
t1760:	incl	12(r9)
u1760:	movq	d1758, (r9)
e1757:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1761, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1763, d1764, d1762, t1764
	brb	u1764
t1764:	incl	12(r9)
u1764:	movq	d1762, (r9)
e1761:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1765, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1767, d1768, d1766, t1768
	brb	u1768
t1768:	incl	12(r9)
u1768:	movq	d1766, (r9)
e1765:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1769, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1771, d1772, d1770, t1772
	brb	u1772
t1772:	incl	12(r9)
u1772:	movq	d1770, (r9)
e1769:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1773, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1775, d1776, d1774, t1776
	brb	u1776
t1776:	incl	12(r9)
u1776:	movq	d1774, (r9)
e1773:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1777, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1779, d1780, d1778, t1780
	brb	u1780
t1780:	incl	12(r9)
u1780:	movq	d1778, (r9)
e1777:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1781, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbd	d1783, d1784, d1782, t1784
	brb	u1784
t1784:	incl	12(r9)
u1784:	movq	d1782, (r9)
e1781:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1787, r10
	bicpsw	#^x40
	addg3	d1785, d1786, (r9)
e1787:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1790, r10
	bispsw	#^x40
	addg3	d1788, d1789, (r9)
e1790:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1793, r10
	bicpsw	#^x40
	subg3	d1791, d1792, (r9)
e1793:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1796, r10
	bicpsw	#^x40
	addg3	d1794, d1795, (r9)
e1796:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1799, r10
	bispsw	#^x40
	addg3	d1797, d1798, (r9)
e1799:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1802, r10
	bicpsw	#^x40
	subg3	d1800, d1801, (r9)
e1802:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1805, r10
	bicpsw	#^x40
	addg3	d1803, d1804, (r9)
e1805:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1808, r10
	bispsw	#^x40
	addg3	d1806, d1807, (r9)
e1808:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1811, r10
	bicpsw	#^x40
	subg3	d1809, d1810, (r9)
e1811:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1814, r10
	bicpsw	#^x40
	addg3	d1812, d1813, (r9)
e1814:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1817, r10
	bispsw	#^x40
	addg3	d1815, d1816, (r9)
e1817:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1820, r10
	bicpsw	#^x40
	subg3	d1818, d1819, (r9)
e1820:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1823, r10
	bicpsw	#^x40
	addg3	d1821, d1822, (r9)
e1823:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1826, r10
	bispsw	#^x40
	addg3	d1824, d1825, (r9)
e1826:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1829, r10
	bicpsw	#^x40
	subg3	d1827, d1828, (r9)
e1829:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1832, r10
	bicpsw	#^x40
	addg3	d1830, d1831, (r9)
e1832:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1835, r10
	bispsw	#^x40
	addg3	d1833, d1834, (r9)
e1835:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1838, r10
	bicpsw	#^x40
	subg3	d1836, d1837, (r9)
e1838:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1841, r10
	bicpsw	#^x40
	addg3	d1839, d1840, (r9)
e1841:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1844, r10
	bispsw	#^x40
	addg3	d1842, d1843, (r9)
e1844:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1847, r10
	bicpsw	#^x40
	subg3	d1845, d1846, (r9)
e1847:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1850, r10
	bicpsw	#^x40
	addg3	d1848, d1849, (r9)
e1850:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1853, r10
	bispsw	#^x40
	addg3	d1851, d1852, (r9)
e1853:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1856, r10
	bicpsw	#^x40
	subg3	d1854, d1855, (r9)
e1856:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1859, r10
	bicpsw	#^x40
	addg3	d1857, d1858, (r9)
e1859:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1862, r10
	bispsw	#^x40
	addg3	d1860, d1861, (r9)
e1862:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1865, r10
	bicpsw	#^x40
	subg3	d1863, d1864, (r9)
e1865:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1868, r10
	bicpsw	#^x40
	addg3	d1866, d1867, (r9)
e1868:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1871, r10
	bispsw	#^x40
	addg3	d1869, d1870, (r9)
e1871:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1874, r10
	bicpsw	#^x40
	subg3	d1872, d1873, (r9)
e1874:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1877, r10
	bicpsw	#^x40
	addg3	d1875, d1876, (r9)
e1877:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1880, r10
	bispsw	#^x40
	addg3	d1878, d1879, (r9)
e1880:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1883, r10
	bicpsw	#^x40
	subg3	d1881, d1882, (r9)
e1883:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1886, r10
	bicpsw	#^x40
	addg3	d1884, d1885, (r9)
e1886:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1889, r10
	bispsw	#^x40
	addg3	d1887, d1888, (r9)
e1889:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1892, r10
	bicpsw	#^x40
	subg3	d1890, d1891, (r9)
e1892:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1895, r10
	bicpsw	#^x40
	addg3	d1893, d1894, (r9)
e1895:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1898, r10
	bispsw	#^x40
	addg3	d1896, d1897, (r9)
e1898:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1901, r10
	bicpsw	#^x40
	subg3	d1899, d1900, (r9)
e1901:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1904, r10
	bicpsw	#^x40
	addg3	d1902, d1903, (r9)
e1904:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1907, r10
	bispsw	#^x40
	addg3	d1905, d1906, (r9)
e1907:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1910, r10
	bicpsw	#^x40
	subg3	d1908, d1909, (r9)
e1910:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1913, r10
	bicpsw	#^x40
	addg3	d1911, d1912, (r9)
e1913:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1916, r10
	bispsw	#^x40
	addg3	d1914, d1915, (r9)
e1916:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1919, r10
	bicpsw	#^x40
	subg3	d1917, d1918, (r9)
e1919:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1922, r10
	bicpsw	#^x40
	addg3	d1920, d1921, (r9)
e1922:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1925, r10
	bispsw	#^x40
	addg3	d1923, d1924, (r9)
e1925:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1928, r10
	bicpsw	#^x40
	subg3	d1926, d1927, (r9)
e1928:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1931, r10
	bicpsw	#^x40
	addg3	d1929, d1930, (r9)
e1931:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1934, r10
	bispsw	#^x40
	addg3	d1932, d1933, (r9)
e1934:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1937, r10
	bicpsw	#^x40
	subg3	d1935, d1936, (r9)
e1937:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1940, r10
	bicpsw	#^x40
	addg3	d1938, d1939, (r9)
e1940:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1943, r10
	bispsw	#^x40
	addg3	d1941, d1942, (r9)
e1943:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1946, r10
	bicpsw	#^x40
	subg3	d1944, d1945, (r9)
e1946:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1949, r10
	bicpsw	#^x40
	addg3	d1947, d1948, (r9)
e1949:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1952, r10
	bispsw	#^x40
	addg3	d1950, d1951, (r9)
e1952:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1955, r10
	bicpsw	#^x40
	subg3	d1953, d1954, (r9)
e1955:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1958, r10
	bicpsw	#^x40
	addg3	d1956, d1957, (r9)
e1958:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1961, r10
	bispsw	#^x40
	addg3	d1959, d1960, (r9)
e1961:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1964, r10
	bicpsw	#^x40
	subg3	d1962, d1963, (r9)
e1964:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1967, r10
	bicpsw	#^x40
	addg3	d1965, d1966, (r9)
e1967:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1970, r10
	bispsw	#^x40
	addg3	d1968, d1969, (r9)
e1970:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1973, r10
	bicpsw	#^x40
	subg3	d1971, d1972, (r9)
e1973:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1976, r10
	bicpsw	#^x40
	addg3	d1974, d1975, (r9)
e1976:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1979, r10
	bispsw	#^x40
	addg3	d1977, d1978, (r9)
e1979:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1982, r10
	bicpsw	#^x40
	subg3	d1980, d1981, (r9)
e1982:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1985, r10
	bicpsw	#^x40
	addg3	d1983, d1984, (r9)
e1985:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1988, r10
	bispsw	#^x40
	addg3	d1986, d1987, (r9)
e1988:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1991, r10
	bicpsw	#^x40
	subg3	d1989, d1990, (r9)
e1991:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1994, r10
	bicpsw	#^x40
	addg3	d1992, d1993, (r9)
e1994:	movpsl	16(r9)
	addl2	#24, r9
	movab	e1997, r10
	bispsw	#^x40
	addg3	d1995, d1996, (r9)
e1997:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2000, r10
	bicpsw	#^x40
	subg3	d1998, d1999, (r9)
e2000:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2003, r10
	bicpsw	#^x40
	mulg3	d2001, d2002, (r9)
e2003:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2006, r10
	bicpsw	#^x40
	divg3	d2004, d2005, (r9)
e2006:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2009, r10
	bicpsw	#^x40
	divg3	d2007, d2008, (r9)
e2009:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2012, r10
	bispsw	#^x40
	mulg3	d2010, d2011, (r9)
e2012:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2015, r10
	bispsw	#^x40
	divg3	d2013, d2014, (r9)
e2015:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2018, r10
	bispsw	#^x40
	divg3	d2016, d2017, (r9)
e2018:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2021, r10
	bicpsw	#^x40
	mulg3	d2019, d2020, (r9)
e2021:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2024, r10
	bicpsw	#^x40
	divg3	d2022, d2023, (r9)
e2024:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2027, r10
	bicpsw	#^x40
	divg3	d2025, d2026, (r9)
e2027:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2030, r10
	bispsw	#^x40
	mulg3	d2028, d2029, (r9)
e2030:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2033, r10
	bispsw	#^x40
	divg3	d2031, d2032, (r9)
e2033:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2036, r10
	bispsw	#^x40
	divg3	d2034, d2035, (r9)
e2036:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2039, r10
	bicpsw	#^x40
	mulg3	d2037, d2038, (r9)
e2039:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2042, r10
	bicpsw	#^x40
	divg3	d2040, d2041, (r9)
e2042:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2045, r10
	bicpsw	#^x40
	divg3	d2043, d2044, (r9)
e2045:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2048, r10
	bispsw	#^x40
	mulg3	d2046, d2047, (r9)
e2048:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2051, r10
	bispsw	#^x40
	divg3	d2049, d2050, (r9)
e2051:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2054, r10
	bispsw	#^x40
	divg3	d2052, d2053, (r9)
e2054:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2057, r10
	bicpsw	#^x40
	mulg3	d2055, d2056, (r9)
e2057:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2060, r10
	bicpsw	#^x40
	divg3	d2058, d2059, (r9)
e2060:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2063, r10
	bicpsw	#^x40
	divg3	d2061, d2062, (r9)
e2063:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2066, r10
	bispsw	#^x40
	mulg3	d2064, d2065, (r9)
e2066:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2069, r10
	bispsw	#^x40
	divg3	d2067, d2068, (r9)
e2069:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2072, r10
	bispsw	#^x40
	divg3	d2070, d2071, (r9)
e2072:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2075, r10
	bicpsw	#^x40
	mulg3	d2073, d2074, (r9)
e2075:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2078, r10
	bicpsw	#^x40
	divg3	d2076, d2077, (r9)
e2078:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2081, r10
	bicpsw	#^x40
	divg3	d2079, d2080, (r9)
e2081:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2084, r10
	bispsw	#^x40
	mulg3	d2082, d2083, (r9)
e2084:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2087, r10
	bispsw	#^x40
	divg3	d2085, d2086, (r9)
e2087:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2090, r10
	bispsw	#^x40
	divg3	d2088, d2089, (r9)
e2090:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2093, r10
	bicpsw	#^x40
	mulg3	d2091, d2092, (r9)
e2093:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2096, r10
	bicpsw	#^x40
	divg3	d2094, d2095, (r9)
e2096:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2099, r10
	bicpsw	#^x40
	divg3	d2097, d2098, (r9)
e2099:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2102, r10
	bispsw	#^x40
	mulg3	d2100, d2101, (r9)
e2102:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2105, r10
	bispsw	#^x40
	divg3	d2103, d2104, (r9)
e2105:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2108, r10
	bispsw	#^x40
	divg3	d2106, d2107, (r9)
e2108:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2111, r10
	bicpsw	#^x40
	mulg3	d2109, d2110, (r9)
e2111:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2114, r10
	bicpsw	#^x40
	divg3	d2112, d2113, (r9)
e2114:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2117, r10
	bicpsw	#^x40
	divg3	d2115, d2116, (r9)
e2117:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2120, r10
	bispsw	#^x40
	mulg3	d2118, d2119, (r9)
e2120:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2123, r10
	bispsw	#^x40
	divg3	d2121, d2122, (r9)
e2123:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2126, r10
	bispsw	#^x40
	divg3	d2124, d2125, (r9)
e2126:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2129, r10
	bicpsw	#^x40
	mulg3	d2127, d2128, (r9)
e2129:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2132, r10
	bicpsw	#^x40
	divg3	d2130, d2131, (r9)
e2132:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2135, r10
	bicpsw	#^x40
	divg3	d2133, d2134, (r9)
e2135:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2138, r10
	bispsw	#^x40
	mulg3	d2136, d2137, (r9)
e2138:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2141, r10
	bispsw	#^x40
	divg3	d2139, d2140, (r9)
e2141:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2144, r10
	bispsw	#^x40
	divg3	d2142, d2143, (r9)
e2144:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2147, r10
	bicpsw	#^x40
	mulg3	d2145, d2146, (r9)
e2147:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2150, r10
	bicpsw	#^x40
	divg3	d2148, d2149, (r9)
e2150:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2153, r10
	bicpsw	#^x40
	divg3	d2151, d2152, (r9)
e2153:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2156, r10
	bispsw	#^x40
	mulg3	d2154, d2155, (r9)
e2156:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2159, r10
	bispsw	#^x40
	divg3	d2157, d2158, (r9)
e2159:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2162, r10
	bispsw	#^x40
	divg3	d2160, d2161, (r9)
e2162:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2165, r10
	bicpsw	#^x40
	mulg3	d2163, d2164, (r9)
e2165:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2168, r10
	bicpsw	#^x40
	divg3	d2166, d2167, (r9)
e2168:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2171, r10
	bicpsw	#^x40
	divg3	d2169, d2170, (r9)
e2171:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2174, r10
	bispsw	#^x40
	mulg3	d2172, d2173, (r9)
e2174:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2177, r10
	bispsw	#^x40
	divg3	d2175, d2176, (r9)
e2177:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2180, r10
	bispsw	#^x40
	divg3	d2178, d2179, (r9)
e2180:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2183, r10
	bicpsw	#^x40
	mulg3	d2181, d2182, (r9)
e2183:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2186, r10
	bicpsw	#^x40
	divg3	d2184, d2185, (r9)
e2186:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2189, r10
	bicpsw	#^x40
	divg3	d2187, d2188, (r9)
e2189:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2192, r10
	bispsw	#^x40
	mulg3	d2190, d2191, (r9)
e2192:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2195, r10
	bispsw	#^x40
	divg3	d2193, d2194, (r9)
e2195:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2198, r10
	bispsw	#^x40
	divg3	d2196, d2197, (r9)
e2198:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2201, r10
	bicpsw	#^x40
	mulg3	d2199, d2200, (r9)
e2201:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2204, r10
	bicpsw	#^x40
	divg3	d2202, d2203, (r9)
e2204:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2207, r10
	bicpsw	#^x40
	divg3	d2205, d2206, (r9)
e2207:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2210, r10
	bispsw	#^x40
	mulg3	d2208, d2209, (r9)
e2210:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2213, r10
	bispsw	#^x40
	divg3	d2211, d2212, (r9)
e2213:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2216, r10
	bispsw	#^x40
	divg3	d2214, d2215, (r9)
e2216:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2219, r10
	bicpsw	#^x40
	mulg3	d2217, d2218, (r9)
e2219:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2222, r10
	bicpsw	#^x40
	divg3	d2220, d2221, (r9)
e2222:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2225, r10
	bicpsw	#^x40
	divg3	d2223, d2224, (r9)
e2225:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2228, r10
	bispsw	#^x40
	mulg3	d2226, d2227, (r9)
e2228:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2231, r10
	bispsw	#^x40
	divg3	d2229, d2230, (r9)
e2231:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2234, r10
	bispsw	#^x40
	divg3	d2232, d2233, (r9)
e2234:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2237, r10
	bicpsw	#^x40
	mulg3	d2235, d2236, (r9)
e2237:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2240, r10
	bicpsw	#^x40
	divg3	d2238, d2239, (r9)
e2240:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2243, r10
	bicpsw	#^x40
	divg3	d2241, d2242, (r9)
e2243:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2246, r10
	bispsw	#^x40
	mulg3	d2244, d2245, (r9)
e2246:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2249, r10
	bispsw	#^x40
	divg3	d2247, d2248, (r9)
e2249:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2252, r10
	bispsw	#^x40
	divg3	d2250, d2251, (r9)
e2252:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2255, r10
	bicpsw	#^x40
	mulg3	d2253, d2254, (r9)
e2255:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2258, r10
	bicpsw	#^x40
	divg3	d2256, d2257, (r9)
e2258:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2261, r10
	bicpsw	#^x40
	divg3	d2259, d2260, (r9)
e2261:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2264, r10
	bispsw	#^x40
	mulg3	d2262, d2263, (r9)
e2264:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2267, r10
	bispsw	#^x40
	divg3	d2265, d2266, (r9)
e2267:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2270, r10
	bispsw	#^x40
	divg3	d2268, d2269, (r9)
e2270:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2273, r10
	bicpsw	#^x40
	mulg3	d2271, d2272, (r9)
e2273:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2276, r10
	bicpsw	#^x40
	divg3	d2274, d2275, (r9)
e2276:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2279, r10
	bicpsw	#^x40
	divg3	d2277, d2278, (r9)
e2279:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2282, r10
	bispsw	#^x40
	mulg3	d2280, d2281, (r9)
e2282:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2285, r10
	bispsw	#^x40
	divg3	d2283, d2284, (r9)
e2285:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2288, r10
	bispsw	#^x40
	divg3	d2286, d2287, (r9)
e2288:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2291, r10
	bicpsw	#^x40
	divg3	d2289, d2290, (r9)
e2291:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2294, r10
	bicpsw	#^x40
	divg3	d2292, d2293, (r9)
e2294:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2297, r10
	bicpsw	#^x40
	divg3	d2295, d2296, (r9)
e2297:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2300, r10
	bicpsw	#^x40
	divg3	d2298, d2299, (r9)
e2300:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2303, r10
	bicpsw	#^x40
	divg3	d2301, d2302, (r9)
e2303:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2306, r10
	bicpsw	#^x40
	divg3	d2304, d2305, (r9)
e2306:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2309, r10
	bicpsw	#^x40
	divg3	d2307, d2308, (r9)
e2309:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2312, r10
	bicpsw	#^x40
	divg3	d2310, d2311, (r9)
e2312:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2314, r10
	bicpsw	#^x40
	cvtgb	d2313, (r9)
e2314:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2316, r10
	bicpsw	#^x40
	cvtgw	d2315, (r9)
e2316:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2318, r10
	bicpsw	#^x40
	cvtgl	d2317, (r9)
e2318:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2320, r10
	bicpsw	#^x40
	cvtrgl	d2319, (r9)
e2320:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2322, r10
	bicpsw	#^x40
	cvtgb	d2321, (r9)
e2322:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2324, r10
	bicpsw	#^x40
	cvtgw	d2323, (r9)
e2324:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2326, r10
	bicpsw	#^x40
	cvtgl	d2325, (r9)
e2326:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2328, r10
	bicpsw	#^x40
	cvtrgl	d2327, (r9)
e2328:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2330, r10
	bicpsw	#^x40
	cvtgb	d2329, (r9)
e2330:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2332, r10
	bicpsw	#^x40
	cvtgw	d2331, (r9)
e2332:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2334, r10
	bicpsw	#^x40
	cvtgl	d2333, (r9)
e2334:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2336, r10
	bicpsw	#^x40
	cvtrgl	d2335, (r9)
e2336:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2338, r10
	bicpsw	#^x40
	cvtgb	d2337, (r9)
e2338:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2340, r10
	bicpsw	#^x40
	cvtgw	d2339, (r9)
e2340:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2342, r10
	bicpsw	#^x40
	cvtgl	d2341, (r9)
e2342:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2344, r10
	bicpsw	#^x40
	cvtrgl	d2343, (r9)
e2344:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2346, r10
	bicpsw	#^x40
	cvtgb	d2345, (r9)
e2346:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2348, r10
	bicpsw	#^x40
	cvtgw	d2347, (r9)
e2348:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2350, r10
	bicpsw	#^x40
	cvtgl	d2349, (r9)
e2350:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2352, r10
	bicpsw	#^x40
	cvtrgl	d2351, (r9)
e2352:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2354, r10
	bicpsw	#^x40
	cvtgb	d2353, (r9)
e2354:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2356, r10
	bicpsw	#^x40
	cvtgw	d2355, (r9)
e2356:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2358, r10
	bicpsw	#^x40
	cvtgl	d2357, (r9)
e2358:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2360, r10
	bicpsw	#^x40
	cvtrgl	d2359, (r9)
e2360:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2362, r10
	bicpsw	#^x40
	cvtgb	d2361, (r9)
e2362:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2364, r10
	bicpsw	#^x40
	cvtgw	d2363, (r9)
e2364:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2366, r10
	bicpsw	#^x40
	cvtgl	d2365, (r9)
e2366:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2368, r10
	bicpsw	#^x40
	cvtrgl	d2367, (r9)
e2368:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2370, r10
	bicpsw	#^x40
	cvtgb	d2369, (r9)
e2370:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2372, r10
	bicpsw	#^x40
	cvtgw	d2371, (r9)
e2372:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2374, r10
	bicpsw	#^x40
	cvtgl	d2373, (r9)
e2374:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2376, r10
	bicpsw	#^x40
	cvtrgl	d2375, (r9)
e2376:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2378, r10
	bicpsw	#^x40
	cvtgb	d2377, (r9)
e2378:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2380, r10
	bicpsw	#^x40
	cvtgw	d2379, (r9)
e2380:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2382, r10
	bicpsw	#^x40
	cvtgl	d2381, (r9)
e2382:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2384, r10
	bicpsw	#^x40
	cvtrgl	d2383, (r9)
e2384:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2386, r10
	bicpsw	#^x40
	cvtgb	d2385, (r9)
e2386:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2388, r10
	bicpsw	#^x40
	cvtgw	d2387, (r9)
e2388:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2390, r10
	bicpsw	#^x40
	cvtgl	d2389, (r9)
e2390:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2392, r10
	bicpsw	#^x40
	cvtrgl	d2391, (r9)
e2392:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2394, r10
	bicpsw	#^x40
	cvtgb	d2393, (r9)
e2394:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2396, r10
	bicpsw	#^x40
	cvtgw	d2395, (r9)
e2396:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2398, r10
	bicpsw	#^x40
	cvtgl	d2397, (r9)
e2398:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2400, r10
	bicpsw	#^x40
	cvtrgl	d2399, (r9)
e2400:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2402, r10
	bicpsw	#^x40
	cvtgb	d2401, (r9)
e2402:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2404, r10
	bicpsw	#^x40
	cvtgw	d2403, (r9)
e2404:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2406, r10
	bicpsw	#^x40
	cvtgl	d2405, (r9)
e2406:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2408, r10
	bicpsw	#^x40
	cvtrgl	d2407, (r9)
e2408:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2410, r10
	bicpsw	#^x40
	cvtgb	d2409, (r9)
e2410:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2412, r10
	bicpsw	#^x40
	cvtgw	d2411, (r9)
e2412:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2414, r10
	bicpsw	#^x40
	cvtgl	d2413, (r9)
e2414:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2416, r10
	bicpsw	#^x40
	cvtrgl	d2415, (r9)
e2416:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2418, r10
	bicpsw	#^x40
	cvtgb	d2417, (r9)
e2418:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2420, r10
	bicpsw	#^x40
	cvtgw	d2419, (r9)
e2420:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2422, r10
	bicpsw	#^x40
	cvtgl	d2421, (r9)
e2422:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2424, r10
	bicpsw	#^x40
	cvtrgl	d2423, (r9)
e2424:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2426, r10
	bicpsw	#^x40
	cvtgb	d2425, (r9)
e2426:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2428, r10
	bicpsw	#^x40
	cvtgw	d2427, (r9)
e2428:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2430, r10
	bicpsw	#^x40
	cvtgl	d2429, (r9)
e2430:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2432, r10
	bicpsw	#^x40
	cvtrgl	d2431, (r9)
e2432:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2434, r10
	bicpsw	#^x40
	cvtgb	d2433, (r9)
e2434:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2436, r10
	bicpsw	#^x40
	cvtgw	d2435, (r9)
e2436:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2438, r10
	bicpsw	#^x40
	cvtgl	d2437, (r9)
e2438:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2440, r10
	bicpsw	#^x40
	cvtrgl	d2439, (r9)
e2440:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2442, r10
	bicpsw	#^x40
	cvtgb	d2441, (r9)
e2442:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2444, r10
	bicpsw	#^x40
	cvtgw	d2443, (r9)
e2444:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2446, r10
	bicpsw	#^x40
	cvtgl	d2445, (r9)
e2446:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2448, r10
	bicpsw	#^x40
	cvtrgl	d2447, (r9)
e2448:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2450, r10
	bicpsw	#^x40
	cvtgb	d2449, (r9)
e2450:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2452, r10
	bicpsw	#^x40
	cvtgw	d2451, (r9)
e2452:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2454, r10
	bicpsw	#^x40
	cvtgl	d2453, (r9)
e2454:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2456, r10
	bicpsw	#^x40
	cvtrgl	d2455, (r9)
e2456:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2458, r10
	bicpsw	#^x40
	cvtgb	d2457, (r9)
e2458:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2460, r10
	bicpsw	#^x40
	cvtgw	d2459, (r9)
e2460:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2462, r10
	bicpsw	#^x40
	cvtgl	d2461, (r9)
e2462:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2464, r10
	bicpsw	#^x40
	cvtrgl	d2463, (r9)
e2464:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2466, r10
	bicpsw	#^x40
	cvtgb	d2465, (r9)
e2466:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2468, r10
	bicpsw	#^x40
	cvtgw	d2467, (r9)
e2468:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2470, r10
	bicpsw	#^x40
	cvtgl	d2469, (r9)
e2470:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2472, r10
	bicpsw	#^x40
	cvtrgl	d2471, (r9)
e2472:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2474, r10
	bicpsw	#^x40
	cvtgb	d2473, (r9)
e2474:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2476, r10
	bicpsw	#^x40
	cvtgw	d2475, (r9)
e2476:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2478, r10
	bicpsw	#^x40
	cvtgl	d2477, (r9)
e2478:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2480, r10
	bicpsw	#^x40
	cvtrgl	d2479, (r9)
e2480:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2482, r10
	bicpsw	#^x40
	cvtgb	d2481, (r9)
e2482:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2484, r10
	bicpsw	#^x40
	cvtgw	d2483, (r9)
e2484:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2486, r10
	bicpsw	#^x40
	cvtgl	d2485, (r9)
e2486:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2488, r10
	bicpsw	#^x40
	cvtrgl	d2487, (r9)
e2488:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2490, r10
	bicpsw	#^x40
	cvtgb	d2489, (r9)
e2490:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2492, r10
	bicpsw	#^x40
	cvtgw	d2491, (r9)
e2492:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2494, r10
	bicpsw	#^x40
	cvtgl	d2493, (r9)
e2494:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2496, r10
	bicpsw	#^x40
	cvtrgl	d2495, (r9)
e2496:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2498, r10
	bicpsw	#^x40
	cvtgb	d2497, (r9)
e2498:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2500, r10
	bicpsw	#^x40
	cvtgw	d2499, (r9)
e2500:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2502, r10
	bicpsw	#^x40
	cvtgl	d2501, (r9)
e2502:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2504, r10
	bicpsw	#^x40
	cvtrgl	d2503, (r9)
e2504:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2506, r10
	bicpsw	#^x40
	cvtgb	d2505, (r9)
e2506:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2508, r10
	bicpsw	#^x40
	cvtgw	d2507, (r9)
e2508:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2510, r10
	bicpsw	#^x40
	cvtgl	d2509, (r9)
e2510:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2512, r10
	bicpsw	#^x40
	cvtrgl	d2511, (r9)
e2512:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2514, r10
	bicpsw	#^x40
	cvtgb	d2513, (r9)
e2514:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2516, r10
	bicpsw	#^x40
	cvtgw	d2515, (r9)
e2516:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2518, r10
	bicpsw	#^x40
	cvtgl	d2517, (r9)
e2518:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2520, r10
	bicpsw	#^x40
	cvtrgl	d2519, (r9)
e2520:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2522, r10
	bicpsw	#^x40
	cvtgb	d2521, (r9)
e2522:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2524, r10
	bicpsw	#^x40
	cvtgw	d2523, (r9)
e2524:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2526, r10
	bicpsw	#^x40
	cvtgl	d2525, (r9)
e2526:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2528, r10
	bicpsw	#^x40
	cvtrgl	d2527, (r9)
e2528:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2530, r10
	bicpsw	#^x40
	cvtgb	d2529, (r9)
e2530:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2532, r10
	bicpsw	#^x40
	cvtgw	d2531, (r9)
e2532:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2534, r10
	bicpsw	#^x40
	cvtgl	d2533, (r9)
e2534:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2536, r10
	bicpsw	#^x40
	cvtrgl	d2535, (r9)
e2536:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2537, r10
	bicpsw	#^x40
	cvtlg	#^x0, (r9)
e2537:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2538, r10
	bicpsw	#^x40
	cvtlg	#^x1, (r9)
e2538:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2539, r10
	bicpsw	#^x40
	cvtlg	#^xFFFFFFFF, (r9)
e2539:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2540, r10
	bicpsw	#^x40
	cvtlg	#^x7FFFFFFF, (r9)
e2540:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2541, r10
	bicpsw	#^x40
	cvtlg	#^x80000000, (r9)
e2541:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2542, r10
	bicpsw	#^x40
	cvtlg	#^x1000001, (r9)
e2542:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2543, r10
	bicpsw	#^x40
	cvtlg	#^xFFFFFF, (r9)
e2543:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2544, r10
	bicpsw	#^x40
	cvtlg	#^x1FFFFFF, (r9)
e2544:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2545, r10
	bicpsw	#^x40
	cvtlg	#^xFEFFFFFF, (r9)
e2545:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2546, r10
	bicpsw	#^x40
	cvtlg	#^x7FFFFF80, (r9)
e2546:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2547, r10
	bicpsw	#^x40
	cvtlg	#^x7FFFFFC0, (r9)
e2547:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2548, r10
	bicpsw	#^x40
	cvtlg	#^x7FFFFF7F, (r9)
e2548:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2549, r10
	bicpsw	#^x40
	cvtlg	#^x55555555, (r9)
e2549:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2552, r10
	bicpsw	#^x40
	emodg	d2550, #^x0, d2551, (r9), 4(r9)
e2552:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2555, r10
	bispsw	#^x40
	emodg	d2553, #^x0, d2554, (r9), 4(r9)
e2555:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2558, r10
	bicpsw	#^x40
	emodg	d2556, #^x0, d2557, (r9), 4(r9)
e2558:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2561, r10
	bispsw	#^x40
	emodg	d2559, #^x0, d2560, (r9), 4(r9)
e2561:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2564, r10
	bicpsw	#^x40
	emodg	d2562, #^xFFE0, d2563, (r9), 4(r9)
e2564:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2567, r10
	bispsw	#^x40
	emodg	d2565, #^xFFE0, d2566, (r9), 4(r9)
e2567:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2570, r10
	bicpsw	#^x40
	emodg	d2568, #^x8000, d2569, (r9), 4(r9)
e2570:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2573, r10
	bispsw	#^x40
	emodg	d2571, #^x8000, d2572, (r9), 4(r9)
e2573:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2576, r10
	bicpsw	#^x40
	emodg	d2574, #^x0, d2575, (r9), 4(r9)
e2576:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2579, r10
	bispsw	#^x40
	emodg	d2577, #^x0, d2578, (r9), 4(r9)
e2579:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2582, r10
	bicpsw	#^x40
	emodg	d2580, #^x0, d2581, (r9), 4(r9)
e2582:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2585, r10
	bispsw	#^x40
	emodg	d2583, #^x0, d2584, (r9), 4(r9)
e2585:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2588, r10
	bicpsw	#^x40
	emodg	d2586, #^x0, d2587, (r9), 4(r9)
e2588:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2591, r10
	bispsw	#^x40
	emodg	d2589, #^x0, d2590, (r9), 4(r9)
e2591:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2594, r10
	bicpsw	#^x40
	emodg	d2592, #^x0, d2593, (r9), 4(r9)
e2594:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2597, r10
	bispsw	#^x40
	emodg	d2595, #^x0, d2596, (r9), 4(r9)
e2597:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2600, r10
	bicpsw	#^x40
	emodg	d2598, #^x0, d2599, (r9), 4(r9)
e2600:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2603, r10
	bispsw	#^x40
	emodg	d2601, #^x0, d2602, (r9), 4(r9)
e2603:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2606, r10
	bicpsw	#^x40
	emodg	d2604, #^x0, d2605, (r9), 4(r9)
e2606:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2609, r10
	bispsw	#^x40
	emodg	d2607, #^x0, d2608, (r9), 4(r9)
e2609:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2612, r10
	bicpsw	#^x40
	emodg	d2610, #^x0, d2611, (r9), 4(r9)
e2612:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2615, r10
	bispsw	#^x40
	emodg	d2613, #^x0, d2614, (r9), 4(r9)
e2615:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2618, r10
	bicpsw	#^x40
	emodg	d2616, #^x0, d2617, (r9), 4(r9)
e2618:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2621, r10
	bispsw	#^x40
	emodg	d2619, #^x0, d2620, (r9), 4(r9)
e2621:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2624, r10
	bicpsw	#^x40
	emodg	d2622, #^x0, d2623, (r9), 4(r9)
e2624:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2627, r10
	bispsw	#^x40
	emodg	d2625, #^x0, d2626, (r9), 4(r9)
e2627:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2630, r10
	bicpsw	#^x40
	emodg	d2628, #^x0, d2629, (r9), 4(r9)
e2630:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2633, r10
	bispsw	#^x40
	emodg	d2631, #^x0, d2632, (r9), 4(r9)
e2633:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2635, r10
	bicpsw	#^x40
	polyg	d2636, #2, d2634
	movq	r0, (r9)
	movl	r3, 8(r9)
e2635:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2638, r10
	bicpsw	#^x40
	polyg	d2639, #2, d2637
	movq	r0, (r9)
	movl	r3, 8(r9)
e2638:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2641, r10
	bicpsw	#^x40
	polyg	d2642, #3, d2640
	movq	r0, (r9)
	movl	r3, 8(r9)
e2641:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2644, r10
	bicpsw	#^x40
	polyg	d2645, #2, d2643
	movq	r0, (r9)
	movl	r3, 8(r9)
e2644:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2647, r10
	bicpsw	#^x40
	polyg	d2648, #1, d2646
	movq	r0, (r9)
	movl	r3, 8(r9)
e2647:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2649, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2651, d2652, d2650, t2652
	brb	u2652
t2652:	incl	12(r9)
u2652:	movq	d2650, (r9)
e2649:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2653, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2655, d2656, d2654, t2656
	brb	u2656
t2656:	incl	12(r9)
u2656:	movq	d2654, (r9)
e2653:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2657, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2659, d2660, d2658, t2660
	brb	u2660
t2660:	incl	12(r9)
u2660:	movq	d2658, (r9)
e2657:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2661, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2663, d2664, d2662, t2664
	brb	u2664
t2664:	incl	12(r9)
u2664:	movq	d2662, (r9)
e2661:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2665, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2667, d2668, d2666, t2668
	brb	u2668
t2668:	incl	12(r9)
u2668:	movq	d2666, (r9)
e2665:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2669, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2671, d2672, d2670, t2672
	brb	u2672
t2672:	incl	12(r9)
u2672:	movq	d2670, (r9)
e2669:	movpsl	16(r9)
	addl2	#24, r9
	movab	e2673, r10
	bicpsw	#^x40
	clrl	12(r9)
	acbg	d2675, d2676, d2674, t2676
	brb	u2676
t2676:	incl	12(r9)
u2676:	movq	d2674, (r9)
e2673:	movpsl	16(r9)
	addl2	#24, r9
	movl	#^x600D, @#^x1FFF8
	movl	r9, @#^x1FFFC
	halt
	.align	4
arith:	movl	(sp)+, 20(r9)
	movl	r10, (sp)
	bicl2	#^xF, 4(sp)
	rei
	.align	4
resop:	pushl	#^x18
	brw	arith
	.align	4
unexp:	movl	(sp), @#^x1FFF0
	movl	r9, @#^x1FFF4
	halt
	.align	4
d1:	.long	^x7380
d2:	.long	^xFFFF7FFF
d4:	.long	^x7380
d5:	.long	^xFFFF7FFF
d7:	.long	^x7380
d8:	.long	^xFFFF7FFF
d10:	.long	^xFFFF737F
d11:	.long	^xFFFF7FFF
d13:	.long	^xFFFF737F
d14:	.long	^xFFFF7FFF
d16:	.long	^xFFFF737F
d17:	.long	^xFFFF7FFF
d19:	.long	^x17380
d20:	.long	^xFFFF7FFF
d22:	.long	^x17380
d23:	.long	^xFFFF7FFF
d25:	.long	^x17380
d26:	.long	^xFFFF7FFF
d28:	.long	^xF380
d29:	.long	^xFFFF7FFF
d31:	.long	^xF380
d32:	.long	^xFFFF7FFF
d34:	.long	^xF380
d35:	.long	^xFFFF7FFF
d37:	.long	^x8080
d38:	.long	^x80
d40:	.long	^x8080
d41:	.long	^x80
d43:	.long	^x8080
d44:	.long	^x80
d46:	.long	^x8080
d47:	.long	^x10080
d49:	.long	^x8080
d50:	.long	^x10080
d52:	.long	^x8080
d53:	.long	^x10080
d55:	.long	^xFFFF80FF
d56:	.long	^x100
d58:	.long	^xFFFF80FF
d59:	.long	^x100
d61:	.long	^xFFFF80FF
d62:	.long	^x100
d64:	.long	^xB480
d65:	.long	^x4080
d67:	.long	^xB480
d68:	.long	^x4080
d70:	.long	^xB480
d71:	.long	^x4080
d73:	.long	^xFFFFB47F
d74:	.long	^x4080
d76:	.long	^xFFFFB47F
d77:	.long	^x4080
d79:	.long	^xFFFFB47F
d80:	.long	^x4080
d82:	.long	^x1B480
d83:	.long	^x4080
d85:	.long	^x1B480
d86:	.long	^x4080
d88:	.long	^x1B480
d89:	.long	^x4080
d91:	.long	^x3480
d92:	.long	^x4080
d94:	.long	^x3480
d95:	.long	^x4080
d97:	.long	^x3480
d98:	.long	^x4080
d100:	.long	^xFFFF347F
d101:	.long	^x4080
d103:	.long	^xFFFF347F
d104:	.long	^x4080
d106:	.long	^xFFFF347F
d107:	.long	^x4080
d109:	.long	^xB400
d110:	.long	^x4080
d112:	.long	^xB400
d113:	.long	^x4080
d115:	.long	^xB400
d116:	.long	^x4080
d118:	.long	^xFFFFA27F
d119:	.long	^x4080
d121:	.long	^xFFFFA27F
d122:	.long	^x4080
d124:	.long	^xFFFFA27F
d125:	.long	^x4080
d127:	.long	^xFFFFA07F
d128:	.long	^x4080
d130:	.long	^xFFFFA07F
d131:	.long	^x4080
d133:	.long	^xFFFFA07F
d134:	.long	^x4080
d136:	.long	^xFFFF9F7F
d137:	.long	^x4080
d139:	.long	^xFFFF9F7F
d140:	.long	^x4080
d142:	.long	^xFFFF9F7F
d143:	.long	^x4080
d145:	.long	^xFFFF847F
d146:	.long	^x4080
d148:	.long	^xFFFF847F
d149:	.long	^x4080
d151:	.long	^xFFFF847F
d152:	.long	^x4080
d154:	.long	^x3480
d155:	.long	^xFFFF40FF
d157:	.long	^x3480
d158:	.long	^xFFFF40FF
d160:	.long	^x3480
d161:	.long	^xFFFF40FF
d163:	.long	^xFFFF347F
d164:	.long	^xFFFF40FF
d166:	.long	^xFFFF347F
d167:	.long	^xFFFF40FF
d169:	.long	^xFFFF347F
d170:	.long	^xFFFF40FF
d172:	.long	^xB480
d173:	.long	^x14080
d175:	.long	^xB480
d176:	.long	^x14080
d178:	.long	^xB480
d179:	.long	^x14080
d181:	.long	^xB500
d182:	.long	^x14080
d184:	.long	^xB500
d185:	.long	^x14080
d187:	.long	^xB500
d188:	.long	^x14080
d190:	.long	^xFFFFB57F
d191:	.long	^x14080
d193:	.long	^xFFFFB57F
d194:	.long	^x14080
d196:	.long	^xFFFFB57F
d197:	.long	^x14080
d199:	.long	^x5554C295
d200:	.long	^x55554295
d202:	.long	^x5554C295
d203:	.long	^x55554295
d205:	.long	^x5554C295
d206:	.long	^x55554295
d208:	.long	^xFFFF41FF
d209:	.long	^xFFFFC1FF
d211:	.long	^xFFFF41FF
d212:	.long	^xFFFFC1FF
d214:	.long	^xFFFF41FF
d215:	.long	^xFFFFC1FF
d217:	.long	^x80
d218:	.long	^x4000
d220:	.long	^x80
d221:	.long	^x4000
d223:	.long	^x4000
d224:	.long	^x80
d226:	.long	^x80
d227:	.long	^x4000
d229:	.long	^x80
d230:	.long	^x4000
d232:	.long	^x4000
d233:	.long	^x80
d235:	.long	^x80
d236:	.long	^x14000
d238:	.long	^x80
d239:	.long	^x14000
d241:	.long	^x14000
d242:	.long	^x80
d244:	.long	^x80
d245:	.long	^x14000
d247:	.long	^x80
d248:	.long	^x14000
d250:	.long	^x14000
d251:	.long	^x80
d253:	.long	^xFFFF00FF
d254:	.long	^x4000
d256:	.long	^xFFFF00FF
d257:	.long	^x4000
d259:	.long	^x4000
d260:	.long	^xFFFF00FF
d262:	.long	^xFFFF00FF
d263:	.long	^x4000
d265:	.long	^xFFFF00FF
d266:	.long	^x4000
d268:	.long	^x4000
d269:	.long	^xFFFF00FF
d271:	.long	^x100
d272:	.long	^x4000
d274:	.long	^x100
d275:	.long	^x4000
d277:	.long	^x4000
d278:	.long	^x100
d280:	.long	^x100
d281:	.long	^x4000
d283:	.long	^x100
d284:	.long	^x4000
d286:	.long	^x4000
d287:	.long	^x100
d289:	.long	^xFFFF7FFF
d290:	.long	^x4100
d292:	.long	^xFFFF7FFF
d293:	.long	^x4100
d295:	.long	^x4100
d296:	.long	^xFFFF7FFF
d298:	.long	^xFFFF7FFF
d299:	.long	^x4100
d301:	.long	^xFFFF7FFF
d302:	.long	^x4100
d304:	.long	^x4100
d305:	.long	^xFFFF7FFF
d307:	.long	^xFFFF7FFF
d308:	.long	^x14080
d310:	.long	^xFFFF7FFF
d311:	.long	^x14080
d313:	.long	^x14080
d314:	.long	^xFFFF7FFF
d316:	.long	^xFFFF7FFF
d317:	.long	^x14080
d319:	.long	^xFFFF7FFF
d320:	.long	^x14080
d322:	.long	^x14080
d323:	.long	^xFFFF7FFF
d325:	.long	^xFFFF7FFF
d326:	.long	^x4080
d328:	.long	^xFFFF7FFF
d329:	.long	^x4080
d331:	.long	^x4080
d332:	.long	^xFFFF7FFF
d334:	.long	^xFFFF7FFF
d335:	.long	^x4080
d337:	.long	^xFFFF7FFF
d338:	.long	^x4080
d340:	.long	^x4080
d341:	.long	^xFFFF7FFF
d343:	.long	^xFFFF40FF
d344:	.long	^xFFFF40FF
d346:	.long	^xFFFF40FF
d347:	.long	^xFFFF40FF
d349:	.long	^xFFFF40FF
d350:	.long	^xFFFF40FF
d352:	.long	^xFFFF40FF
d353:	.long	^xFFFF40FF
d355:	.long	^xFFFF40FF
d356:	.long	^xFFFF40FF
d358:	.long	^xFFFF40FF
d359:	.long	^xFFFF40FF
d361:	.long	^x14080
d362:	.long	^x14080
d364:	.long	^x14080
d365:	.long	^x14080
d367:	.long	^x14080
d368:	.long	^x14080
d370:	.long	^x14080
d371:	.long	^x14080
d373:	.long	^x14080
d374:	.long	^x14080
d376:	.long	^x14080
d377:	.long	^x14080
d379:	.long	^x14080
d380:	.long	^xFFFF40FF
d382:	.long	^x14080
d383:	.long	^xFFFF40FF
d385:	.long	^xFFFF40FF
d386:	.long	^x14080
d388:	.long	^x14080
d389:	.long	^xFFFF40FF
d391:	.long	^x14080
d392:	.long	^xFFFF40FF
d394:	.long	^xFFFF40FF
d395:	.long	^x14080
d397:	.long	^x4140
d398:	.long	^xAAAA3FAA
d400:	.long	^x4140
d401:	.long	^xAAAA3FAA
d403:	.long	^xAAAA3FAA
d404:	.long	^x4140
d406:	.long	^x4140
d407:	.long	^xAAAA3FAA
d409:	.long	^x4140
d410:	.long	^xAAAA3FAA
d412:	.long	^xAAAA3FAA
d413:	.long	^x4140
d415:	.long	^xCDEF40AB
d416:	.long	^x6543C387
d418:	.long	^xCDEF40AB
d419:	.long	^x6543C387
d421:	.long	^x6543C387
d422:	.long	^xCDEF40AB
d424:	.long	^xCDEF40AB
d425:	.long	^x6543C387
d427:	.long	^xCDEF40AB
d428:	.long	^x6543C387
d430:	.long	^x6543C387
d431:	.long	^xCDEF40AB
d433:	.long	^x7F80
d434:	.long	^xFFFF40FF
d436:	.long	^x7F80
d437:	.long	^xFFFF40FF
d439:	.long	^xFFFF40FF
d440:	.long	^x7F80
d442:	.long	^x7F80
d443:	.long	^xFFFF40FF
d445:	.long	^x7F80
d446:	.long	^xFFFF40FF
d448:	.long	^xFFFF40FF
d449:	.long	^x7F80
d451:	.long	^x100
d452:	.long	^x100
d454:	.long	^x100
d455:	.long	^x100
d457:	.long	^x100
d458:	.long	^x100
d460:	.long	^x100
d461:	.long	^x100
d463:	.long	^x100
d464:	.long	^x100
d466:	.long	^x100
d467:	.long	^x100
d469:	.long	^xFFFF00FF
d470:	.long	^x180
d472:	.long	^xFFFF00FF
d473:	.long	^x180
d475:	.long	^x180
d476:	.long	^xFFFF00FF
d478:	.long	^xFFFF00FF
d479:	.long	^x180
d481:	.long	^xFFFF00FF
d482:	.long	^x180
d484:	.long	^x180
d485:	.long	^xFFFF00FF
d487:	.long	^xFFFF7FFF
d488:	.long	^x18000
d490:	.long	^xFFFF7FFF
d491:	.long	^x18000
d493:	.long	^x18000
d494:	.long	^xFFFF7FFF
d496:	.long	^xFFFF7FFF
d497:	.long	^x18000
d499:	.long	^xFFFF7FFF
d500:	.long	^x18000
d502:	.long	^x18000
d503:	.long	^xFFFF7FFF
d505:	.long	^x4140
d506:	.long	^x4080
d508:	.long	^x4140
d509:	.long	^x4100
d511:	.long	^xFFFF40FF
d512:	.long	^x14080
d514:	.long	^x14080
d515:	.long	^xFFFF40FF
d517:	.long	^x4140
d518:	.long	^xC71C4271
d520:	.long	^x80
d521:	.long	^xFFFF7FFF
d523:	.long	^xFFFF7FFF
d524:	.long	^x80
d526:	.long	^x4120
d527:	.long	^x4140
d529:	.long	^x4000
d531:	.long	^x4000
d533:	.long	^x4000
d535:	.long	^x4000
d537:	.long	^x40C0
d539:	.long	^x40C0
d541:	.long	^x40C0
d543:	.long	^x40C0
d545:	.long	^x4120
d547:	.long	^x4120
d549:	.long	^x4120
d551:	.long	^x4120
d553:	.long	^xC000
d555:	.long	^xC000
d557:	.long	^xC000
d559:	.long	^xC000
d561:	.long	^xC0C0
d563:	.long	^xC0C0
d565:	.long	^xC0C0
d567:	.long	^xC0C0
d569:	.long	^x3F80
d571:	.long	^x3F80
d573:	.long	^x3F80
d575:	.long	^x3F80
d577:	.long	^xBF80
d579:	.long	^xBF80
d581:	.long	^xBF80
d583:	.long	^xBF80
d585:	.long	^x43FF
d587:	.long	^x43FF
d589:	.long	^x43FF
d591:	.long	^x43FF
d593:	.long	^x8000C400
d595:	.long	^x8000C400
d597:	.long	^x8000C400
d599:	.long	^x8000C400
d601:	.long	^xC401
d603:	.long	^xC401
d605:	.long	^xC401
d607:	.long	^xC401
d609:	.long	^x4400
d611:	.long	^x4400
d613:	.long	^x4400
d615:	.long	^x4400
d617:	.long	^xFF0047FF
d619:	.long	^xFF0047FF
d621:	.long	^xFF0047FF
d623:	.long	^xFF0047FF
d625:	.long	^x80C800
d627:	.long	^x80C800
d629:	.long	^x80C800
d631:	.long	^x80C800
d633:	.long	^x4800
d635:	.long	^x4800
d637:	.long	^x4800
d639:	.long	^x4800
d641:	.long	^x5000
d643:	.long	^x5000
d645:	.long	^x5000
d647:	.long	^x5000
d649:	.long	^xD000
d651:	.long	^xD000
d653:	.long	^xD000
d655:	.long	^xD000
d657:	.long	^xFFFF4FFF
d659:	.long	^xFFFF4FFF
d661:	.long	^xFFFF4FFF
d663:	.long	^xFFFF4FFF
d665:	.long	^x5080
d667:	.long	^x5080
d669:	.long	^x5080
d671:	.long	^x5080
d673:	.long	^xD080
d675:	.long	^xD080
d677:	.long	^xD080
d679:	.long	^xD080
d681:	.long	^x5480
d683:	.long	^x5480
d685:	.long	^x5480
d687:	.long	^x5480
d689:	.long	^xFFFF4FFF
d691:	.long	^xFFFF4FFF
d693:	.long	^xFFFF4FFF
d695:	.long	^xFFFF4FFF
d697:	.long	^xD000
d699:	.long	^xD000
d701:	.long	^xD000
d703:	.long	^xD000
d705:	.long	^xD000
d707:	.long	^xD000
d709:	.long	^xD000
d711:	.long	^xD000
d713:	.long	^x4C80
d715:	.long	^x4C80
d717:	.long	^x4C80
d719:	.long	^x4C80
d721:	.long	^x4C00
d723:	.long	^x4C00
d725:	.long	^x4C00
d727:	.long	^x4C00
d729:	.long	^xCC00
d731:	.long	^xCC00
d733:	.long	^xCC00
d735:	.long	^xCC00
d737:	.long	^x6380
d739:	.long	^x6380
d741:	.long	^x6380
d743:	.long	^x6380
d745:	.long	^x1D80
d747:	.long	^x1D80
d749:	.long	^x1D80
d751:	.long	^x1D80
d766:	.long	^x4220
d767:	.long	^xDDDD3FDD
d769:	.long	^x4220
d770:	.long	^xDDDD3FDD
d772:	.long	^x4120
d773:	.long	^x4120
d775:	.long	^x4120
d776:	.long	^x4120
d778:	.long	^xFFFF40FF
d779:	.long	^xFFFF40FF
d781:	.long	^xFFFF40FF
d782:	.long	^xFFFF40FF
d784:	.long	^x4140
d785:	.long	^xC160
d787:	.long	^x4140
d788:	.long	^xC160
d790:	.long	^x4A80
d791:	.long	^x44A80
d793:	.long	^x4A80
d794:	.long	^x44A80
d796:	.long	^x4F80
d797:	.long	^xC204
d799:	.long	^x4F80
d800:	.long	^xC204
d802:	.long	^x80
d803:	.long	^x4000
d805:	.long	^x80
d806:	.long	^x4000
d808:	.long	^xFFFF50FF
d809:	.long	^xFFFF40FF
d811:	.long	^xFFFF50FF
d812:	.long	^xFFFF40FF
d814:	.long	^xFFFF4C7F
d815:	.long	^x14080
d817:	.long	^xFFFF4C7F
d818:	.long	^x14080
d820:	.long	^x6000
d821:	.long	^x14080
d823:	.long	^x6000
d824:	.long	^x14080
d826:	.long	^x3F80
d827:	.long	^x4140
d829:	.long	^x3F80
d830:	.long	^x4140
d832:	.long	^xCF80
d833:	.long	^x4100
d835:	.long	^xCF80
d836:	.long	^x4100
d838:	.long	^xD000
d839:	.long	^x4080
d841:	.long	^xD000
d842:	.long	^x4080
d844:	.long	^xFFFF507F
d845:	.long	^x4000
d847:	.long	^xFFFF507F
d848:	.long	^x4000
d850:	.long	^x4080, ^x4100, ^x4140
d852:	.long	^x4000
d853:	.long	^xFFFF40FF, ^xFFFFC0FF, ^x14080
d855:	.long	^xFFFF40FF
d856:	.long	^x3400, ^xC080, ^xFFFF41FF, ^x80
d858:	.long	^x4140
d859:	.long	^xFFFF4A7F, ^x15900, ^xFFFFDE7F
d861:	.long	^x14A00
d862:	.long	^x80, ^x80
d864:	.long	^x80
d866:	.long	^xFFFF40FF
d867:	.long	^x4080
d868:	.long	^x3480
d870:	.long	^x4080
d871:	.long	^x4100
d872:	.long	^x4080
d874:	.long	^x14080
d875:	.long	^x4100
d876:	.long	^x4080
d878:	.long	^x4100
d879:	.long	^x4080
d880:	.long	^xC080
d882:	.long	^x14100
d883:	.long	^x4080
d884:	.long	^xC080
d886:	.long	^xFFFF7FFF
d887:	.long	^xFFFF7FFF
d888:	.long	^xFFFF7FFF
d890:	.long	^x4080
d891:	.long	^x4080
d892:	.long	^x3480
d893:	.long	^x6380, ^x0
d894:	.long	^xFFFF7FFF, ^xFFFFFFFF
d896:	.long	^x6380, ^x0
d897:	.long	^xFFFF7FFF, ^xFFFFFFFF
d899:	.long	^x6380, ^x0
d900:	.long	^xFFFF7FFF, ^xFFFFFFFF
d902:	.long	^xFFFF637F, ^xFFFFFFFF
d903:	.long	^xFFFF7FFF, ^xFFFFFFFF
d905:	.long	^xFFFF637F, ^xFFFFFFFF
d906:	.long	^xFFFF7FFF, ^xFFFFFFFF
d908:	.long	^xFFFF637F, ^xFFFFFFFF
d909:	.long	^xFFFF7FFF, ^xFFFFFFFF
d911:	.long	^x6380, ^x10000
d912:	.long	^xFFFF7FFF, ^xFFFFFFFF
d914:	.long	^x6380, ^x10000
d915:	.long	^xFFFF7FFF, ^xFFFFFFFF
d917:	.long	^x6380, ^x10000
d918:	.long	^xFFFF7FFF, ^xFFFFFFFF
d920:	.long	^xE380, ^x0
d921:	.long	^xFFFF7FFF, ^xFFFFFFFF
d923:	.long	^xE380, ^x0
d924:	.long	^xFFFF7FFF, ^xFFFFFFFF
d926:	.long	^xE380, ^x0
d927:	.long	^xFFFF7FFF, ^xFFFFFFFF
d929:	.long	^x8080, ^x0
d930:	.long	^x80, ^x0
d932:	.long	^x8080, ^x0
d933:	.long	^x80, ^x0
d935:	.long	^x8080, ^x0
d936:	.long	^x80, ^x0
d938:	.long	^x8080, ^x0
d939:	.long	^x80, ^x10000
d941:	.long	^x8080, ^x0
d942:	.long	^x80, ^x10000
d944:	.long	^x8080, ^x0
d945:	.long	^x80, ^x10000
d947:	.long	^xFFFF80FF, ^xFFFFFFFF
d948:	.long	^x100, ^x0
d950:	.long	^xFFFF80FF, ^xFFFFFFFF
d951:	.long	^x100, ^x0
d953:	.long	^xFFFF80FF, ^xFFFFFFFF
d954:	.long	^x100, ^x0
d956:	.long	^xA480, ^x0
d957:	.long	^x4080, ^x0
d959:	.long	^xA480, ^x0
d960:	.long	^x4080, ^x0
d962:	.long	^xA480, ^x0
d963:	.long	^x4080, ^x0
d965:	.long	^xFFFFA47F, ^xFFFFFFFF
d966:	.long	^x4080, ^x0
d968:	.long	^xFFFFA47F, ^xFFFFFFFF
d969:	.long	^x4080, ^x0
d971:	.long	^xFFFFA47F, ^xFFFFFFFF
d972:	.long	^x4080, ^x0
d974:	.long	^xA480, ^x10000
d975:	.long	^x4080, ^x0
d977:	.long	^xA480, ^x10000
d978:	.long	^x4080, ^x0
d980:	.long	^xA480, ^x10000
d981:	.long	^x4080, ^x0
d983:	.long	^x2480, ^x0
d984:	.long	^x4080, ^x0
d986:	.long	^x2480, ^x0
d987:	.long	^x4080, ^x0
d989:	.long	^x2480, ^x0
d990:	.long	^x4080, ^x0
d992:	.long	^xFFFF247F, ^xFFFFFFFF
d993:	.long	^x4080, ^x0
d995:	.long	^xFFFF247F, ^xFFFFFFFF
d996:	.long	^x4080, ^x0
d998:	.long	^xFFFF247F, ^xFFFFFFFF
d999:	.long	^x4080, ^x0
d1001:	.long	^xA400, ^x0
d1002:	.long	^x4080, ^x0
d1004:	.long	^xA400, ^x0
d1005:	.long	^x4080, ^x0
d1007:	.long	^xA400, ^x0
d1008:	.long	^x4080, ^x0
d1010:	.long	^xFFFFA27F, ^xFFFFFFFF
d1011:	.long	^x4080, ^x0
d1013:	.long	^xFFFFA27F, ^xFFFFFFFF
d1014:	.long	^x4080, ^x0
d1016:	.long	^xFFFFA27F, ^xFFFFFFFF
d1017:	.long	^x4080, ^x0
d1019:	.long	^xFFFFA07F, ^xFFFFFFFF
d1020:	.long	^x4080, ^x0
d1022:	.long	^xFFFFA07F, ^xFFFFFFFF
d1023:	.long	^x4080, ^x0
d1025:	.long	^xFFFFA07F, ^xFFFFFFFF
d1026:	.long	^x4080, ^x0
d1028:	.long	^xFFFF9F7F, ^xFFFFFFFF
d1029:	.long	^x4080, ^x0
d1031:	.long	^xFFFF9F7F, ^xFFFFFFFF
d1032:	.long	^x4080, ^x0
d1034:	.long	^xFFFF9F7F, ^xFFFFFFFF
d1035:	.long	^x4080, ^x0
d1037:	.long	^xFFFF847F, ^xFFFFFFFF
d1038:	.long	^x4080, ^x0
d1040:	.long	^xFFFF847F, ^xFFFFFFFF
d1041:	.long	^x4080, ^x0
d1043:	.long	^xFFFF847F, ^xFFFFFFFF
d1044:	.long	^x4080, ^x0
d1046:	.long	^x2480, ^x0
d1047:	.long	^xFFFF40FF, ^xFFFFFFFF
d1049:	.long	^x2480, ^x0
d1050:	.long	^xFFFF40FF, ^xFFFFFFFF
d1052:	.long	^x2480, ^x0
d1053:	.long	^xFFFF40FF, ^xFFFFFFFF
d1055:	.long	^xFFFF247F, ^xFFFFFFFF
d1056:	.long	^xFFFF40FF, ^xFFFFFFFF
d1058:	.long	^xFFFF247F, ^xFFFFFFFF
d1059:	.long	^xFFFF40FF, ^xFFFFFFFF
d1061:	.long	^xFFFF247F, ^xFFFFFFFF
d1062:	.long	^xFFFF40FF, ^xFFFFFFFF
d1064:	.long	^xA480, ^x0
d1065:	.long	^x4080, ^x10000
d1067:	.long	^xA480, ^x0
d1068:	.long	^x4080, ^x10000
d1070:	.long	^xA480, ^x0
d1071:	.long	^x4080, ^x10000
d1073:	.long	^xA500, ^x0
d1074:	.long	^x4080, ^x10000
d1076:	.long	^xA500, ^x0
d1077:	.long	^x4080, ^x10000
d1079:	.long	^xA500, ^x0
d1080:	.long	^x4080, ^x10000
d1082:	.long	^xFFFFA57F, ^xFFFFFFFF
d1083:	.long	^x4080, ^x10000
d1085:	.long	^xFFFFA57F, ^xFFFFFFFF
d1086:	.long	^x4080, ^x10000
d1088:	.long	^xFFFFA57F, ^xFFFFFFFF
d1089:	.long	^x4080, ^x10000
d1091:	.long	^xC280, ^x55540015
d1092:	.long	^x4280, ^x55550015
d1094:	.long	^xC280, ^x55540015
d1095:	.long	^x4280, ^x55550015
d1097:	.long	^xC280, ^x55540015
d1098:	.long	^x4280, ^x55550015
d1100:	.long	^xFFFF41FF, ^xFFFFFFFF
d1101:	.long	^xFFFFC1FF, ^xFFFFFFFF
d1103:	.long	^xFFFF41FF, ^xFFFFFFFF
d1104:	.long	^xFFFFC1FF, ^xFFFFFFFF
d1106:	.long	^xFFFF41FF, ^xFFFFFFFF
d1107:	.long	^xFFFFC1FF, ^xFFFFFFFF
d1109:	.long	^x80, ^x0
d1110:	.long	^x4000, ^x0
d1112:	.long	^x80, ^x0
d1113:	.long	^x4000, ^x0
d1115:	.long	^x4000, ^x0
d1116:	.long	^x80, ^x0
d1118:	.long	^x80, ^x0
d1119:	.long	^x4000, ^x0
d1121:	.long	^x80, ^x0
d1122:	.long	^x4000, ^x0
d1124:	.long	^x4000, ^x0
d1125:	.long	^x80, ^x0
d1127:	.long	^x80, ^x0
d1128:	.long	^x4000, ^x10000
d1130:	.long	^x80, ^x0
d1131:	.long	^x4000, ^x10000
d1133:	.long	^x4000, ^x10000
d1134:	.long	^x80, ^x0
d1136:	.long	^x80, ^x0
d1137:	.long	^x4000, ^x10000
d1139:	.long	^x80, ^x0
d1140:	.long	^x4000, ^x10000
d1142:	.long	^x4000, ^x10000
d1143:	.long	^x80, ^x0
d1145:	.long	^xFFFF00FF, ^xFFFFFFFF
d1146:	.long	^x4000, ^x0
d1148:	.long	^xFFFF00FF, ^xFFFFFFFF
d1149:	.long	^x4000, ^x0
d1151:	.long	^x4000, ^x0
d1152:	.long	^xFFFF00FF, ^xFFFFFFFF
d1154:	.long	^xFFFF00FF, ^xFFFFFFFF
d1155:	.long	^x4000, ^x0
d1157:	.long	^xFFFF00FF, ^xFFFFFFFF
d1158:	.long	^x4000, ^x0
d1160:	.long	^x4000, ^x0
d1161:	.long	^xFFFF00FF, ^xFFFFFFFF
d1163:	.long	^x100, ^x0
d1164:	.long	^x4000, ^x0
d1166:	.long	^x100, ^x0
d1167:	.long	^x4000, ^x0
d1169:	.long	^x4000, ^x0
d1170:	.long	^x100, ^x0
d1172:	.long	^x100, ^x0
d1173:	.long	^x4000, ^x0
d1175:	.long	^x100, ^x0
d1176:	.long	^x4000, ^x0
d1178:	.long	^x4000, ^x0
d1179:	.long	^x100, ^x0
d1181:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1182:	.long	^x4100, ^x0
d1184:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1185:	.long	^x4100, ^x0
d1187:	.long	^x4100, ^x0
d1188:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1190:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1191:	.long	^x4100, ^x0
d1193:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1194:	.long	^x4100, ^x0
d1196:	.long	^x4100, ^x0
d1197:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1199:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1200:	.long	^x4080, ^x10000
d1202:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1203:	.long	^x4080, ^x10000
d1205:	.long	^x4080, ^x10000
d1206:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1208:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1209:	.long	^x4080, ^x10000
d1211:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1212:	.long	^x4080, ^x10000
d1214:	.long	^x4080, ^x10000
d1215:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1217:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1218:	.long	^x4080, ^x0
d1220:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1221:	.long	^x4080, ^x0
d1223:	.long	^x4080, ^x0
d1224:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1226:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1227:	.long	^x4080, ^x0
d1229:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1230:	.long	^x4080, ^x0
d1232:	.long	^x4080, ^x0
d1233:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1235:	.long	^xFFFF40FF, ^xFFFFFFFF
d1236:	.long	^xFFFF40FF, ^xFFFFFFFF
d1238:	.long	^xFFFF40FF, ^xFFFFFFFF
d1239:	.long	^xFFFF40FF, ^xFFFFFFFF
d1241:	.long	^xFFFF40FF, ^xFFFFFFFF
d1242:	.long	^xFFFF40FF, ^xFFFFFFFF
d1244:	.long	^xFFFF40FF, ^xFFFFFFFF
d1245:	.long	^xFFFF40FF, ^xFFFFFFFF
d1247:	.long	^xFFFF40FF, ^xFFFFFFFF
d1248:	.long	^xFFFF40FF, ^xFFFFFFFF
d1250:	.long	^xFFFF40FF, ^xFFFFFFFF
d1251:	.long	^xFFFF40FF, ^xFFFFFFFF
d1253:	.long	^x4080, ^x10000
d1254:	.long	^x4080, ^x10000
d1256:	.long	^x4080, ^x10000
d1257:	.long	^x4080, ^x10000
d1259:	.long	^x4080, ^x10000
d1260:	.long	^x4080, ^x10000
d1262:	.long	^x4080, ^x10000
d1263:	.long	^x4080, ^x10000
d1265:	.long	^x4080, ^x10000
d1266:	.long	^x4080, ^x10000
d1268:	.long	^x4080, ^x10000
d1269:	.long	^x4080, ^x10000
d1271:	.long	^x4080, ^x10000
d1272:	.long	^xFFFF40FF, ^xFFFFFFFF
d1274:	.long	^x4080, ^x10000
d1275:	.long	^xFFFF40FF, ^xFFFFFFFF
d1277:	.long	^xFFFF40FF, ^xFFFFFFFF
d1278:	.long	^x4080, ^x10000
d1280:	.long	^x4080, ^x10000
d1281:	.long	^xFFFF40FF, ^xFFFFFFFF
d1283:	.long	^x4080, ^x10000
d1284:	.long	^xFFFF40FF, ^xFFFFFFFF
d1286:	.long	^xFFFF40FF, ^xFFFFFFFF
d1287:	.long	^x4080, ^x10000
d1289:	.long	^x4140, ^x0
d1290:	.long	^xAAAA3FAA, ^xAAAAAAAA
d1292:	.long	^x4140, ^x0
d1293:	.long	^xAAAA3FAA, ^xAAAAAAAA
d1295:	.long	^xAAAA3FAA, ^xAAAAAAAA
d1296:	.long	^x4140, ^x0
d1298:	.long	^x4140, ^x0
d1299:	.long	^xAAAA3FAA, ^xAAAAAAAA
d1301:	.long	^x4140, ^x0
d1302:	.long	^xAAAA3FAA, ^xAAAAAAAA
d1304:	.long	^xAAAA3FAA, ^xAAAAAAAA
d1305:	.long	^x4140, ^x0
d1307:	.long	^x34564092, ^xCDEF78AB
d1308:	.long	^xEDCBC38F, ^x6543A987
d1310:	.long	^x34564092, ^xCDEF78AB
d1311:	.long	^xEDCBC38F, ^x6543A987
d1313:	.long	^xEDCBC38F, ^x6543A987
d1314:	.long	^x34564092, ^xCDEF78AB
d1316:	.long	^x34564092, ^xCDEF78AB
d1317:	.long	^xEDCBC38F, ^x6543A987
d1319:	.long	^x34564092, ^xCDEF78AB
d1320:	.long	^xEDCBC38F, ^x6543A987
d1322:	.long	^xEDCBC38F, ^x6543A987
d1323:	.long	^x34564092, ^xCDEF78AB
d1325:	.long	^x7F80, ^x0
d1326:	.long	^xFFFF40FF, ^xFFFFFFFF
d1328:	.long	^x7F80, ^x0
d1329:	.long	^xFFFF40FF, ^xFFFFFFFF
d1331:	.long	^xFFFF40FF, ^xFFFFFFFF
d1332:	.long	^x7F80, ^x0
d1334:	.long	^x7F80, ^x0
d1335:	.long	^xFFFF40FF, ^xFFFFFFFF
d1337:	.long	^x7F80, ^x0
d1338:	.long	^xFFFF40FF, ^xFFFFFFFF
d1340:	.long	^xFFFF40FF, ^xFFFFFFFF
d1341:	.long	^x7F80, ^x0
d1343:	.long	^x100, ^x0
d1344:	.long	^x100, ^x0
d1346:	.long	^x100, ^x0
d1347:	.long	^x100, ^x0
d1349:	.long	^x100, ^x0
d1350:	.long	^x100, ^x0
d1352:	.long	^x100, ^x0
d1353:	.long	^x100, ^x0
d1355:	.long	^x100, ^x0
d1356:	.long	^x100, ^x0
d1358:	.long	^x100, ^x0
d1359:	.long	^x100, ^x0
d1361:	.long	^xFFFF00FF, ^xFFFFFFFF
d1362:	.long	^x180, ^x0
d1364:	.long	^xFFFF00FF, ^xFFFFFFFF
d1365:	.long	^x180, ^x0
d1367:	.long	^x180, ^x0
d1368:	.long	^xFFFF00FF, ^xFFFFFFFF
d1370:	.long	^xFFFF00FF, ^xFFFFFFFF
d1371:	.long	^x180, ^x0
d1373:	.long	^xFFFF00FF, ^xFFFFFFFF
d1374:	.long	^x180, ^x0
d1376:	.long	^x180, ^x0
d1377:	.long	^xFFFF00FF, ^xFFFFFFFF
d1379:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1380:	.long	^x8000, ^x10000
d1382:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1383:	.long	^x8000, ^x10000
d1385:	.long	^x8000, ^x10000
d1386:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1388:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1389:	.long	^x8000, ^x10000
d1391:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1392:	.long	^x8000, ^x10000
d1394:	.long	^x8000, ^x10000
d1395:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1397:	.long	^x4140, ^x0
d1398:	.long	^x4080, ^x0
d1400:	.long	^x4140, ^x0
d1401:	.long	^x4100, ^x0
d1403:	.long	^xFFFF40FF, ^xFFFFFFFF
d1404:	.long	^x4080, ^x10000
d1406:	.long	^x4080, ^x10000
d1407:	.long	^xFFFF40FF, ^xFFFFFFFF
d1409:	.long	^x4140, ^x0
d1410:	.long	^x71C7421C, ^xC71C1C71
d1412:	.long	^x80, ^x0
d1413:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1415:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1416:	.long	^x80, ^x0
d1418:	.long	^x4120, ^x0
d1419:	.long	^x4140, ^x0
d1421:	.long	^x4000, ^x0
d1423:	.long	^x4000, ^x0
d1425:	.long	^x4000, ^x0
d1427:	.long	^x4000, ^x0
d1429:	.long	^x40C0, ^x0
d1431:	.long	^x40C0, ^x0
d1433:	.long	^x40C0, ^x0
d1435:	.long	^x40C0, ^x0
d1437:	.long	^x4120, ^x0
d1439:	.long	^x4120, ^x0
d1441:	.long	^x4120, ^x0
d1443:	.long	^x4120, ^x0
d1445:	.long	^xC000, ^x0
d1447:	.long	^xC000, ^x0
d1449:	.long	^xC000, ^x0
d1451:	.long	^xC000, ^x0
d1453:	.long	^xC0C0, ^x0
d1455:	.long	^xC0C0, ^x0
d1457:	.long	^xC0C0, ^x0
d1459:	.long	^xC0C0, ^x0
d1461:	.long	^x3F80, ^x0
d1463:	.long	^x3F80, ^x0
d1465:	.long	^x3F80, ^x0
d1467:	.long	^x3F80, ^x0
d1469:	.long	^xBF80, ^x0
d1471:	.long	^xBF80, ^x0
d1473:	.long	^xBF80, ^x0
d1475:	.long	^xBF80, ^x0
d1477:	.long	^x43FF, ^x0
d1479:	.long	^x43FF, ^x0
d1481:	.long	^x43FF, ^x0
d1483:	.long	^x43FF, ^x0
d1485:	.long	^x8000C400, ^x0
d1487:	.long	^x8000C400, ^x0
d1489:	.long	^x8000C400, ^x0
d1491:	.long	^x8000C400, ^x0
d1493:	.long	^xC401, ^x0
d1495:	.long	^xC401, ^x0
d1497:	.long	^xC401, ^x0
d1499:	.long	^xC401, ^x0
d1501:	.long	^x4400, ^x0
d1503:	.long	^x4400, ^x0
d1505:	.long	^x4400, ^x0
d1507:	.long	^x4400, ^x0
d1509:	.long	^xFF0047FF, ^x0
d1511:	.long	^xFF0047FF, ^x0
d1513:	.long	^xFF0047FF, ^x0
d1515:	.long	^xFF0047FF, ^x0
d1517:	.long	^x80C800, ^x0
d1519:	.long	^x80C800, ^x0
d1521:	.long	^x80C800, ^x0
d1523:	.long	^x80C800, ^x0
d1525:	.long	^x4800, ^x0
d1527:	.long	^x4800, ^x0
d1529:	.long	^x4800, ^x0
d1531:	.long	^x4800, ^x0
d1533:	.long	^x5000, ^x0
d1535:	.long	^x5000, ^x0
d1537:	.long	^x5000, ^x0
d1539:	.long	^x5000, ^x0
d1541:	.long	^xD000, ^x0
d1543:	.long	^xD000, ^x0
d1545:	.long	^xD000, ^x0
d1547:	.long	^xD000, ^x0
d1549:	.long	^xFFFF4FFF, ^x0
d1551:	.long	^xFFFF4FFF, ^x0
d1553:	.long	^xFFFF4FFF, ^x0
d1555:	.long	^xFFFF4FFF, ^x0
d1557:	.long	^x5080, ^x0
d1559:	.long	^x5080, ^x0
d1561:	.long	^x5080, ^x0
d1563:	.long	^x5080, ^x0
d1565:	.long	^xD080, ^x0
d1567:	.long	^xD080, ^x0
d1569:	.long	^xD080, ^x0
d1571:	.long	^xD080, ^x0
d1573:	.long	^x5480, ^x80000002
d1575:	.long	^x5480, ^x80000002
d1577:	.long	^x5480, ^x80000002
d1579:	.long	^x5480, ^x80000002
d1581:	.long	^xFFFF4FFF, ^xFF00
d1583:	.long	^xFFFF4FFF, ^xFF00
d1585:	.long	^xFFFF4FFF, ^xFF00
d1587:	.long	^xFFFF4FFF, ^xFF00
d1589:	.long	^xD000, ^x80
d1591:	.long	^xD000, ^x80
d1593:	.long	^xD000, ^x80
d1595:	.long	^xD000, ^x80
d1597:	.long	^xD000, ^x100
d1599:	.long	^xD000, ^x100
d1601:	.long	^xD000, ^x100
d1603:	.long	^xD000, ^x100
d1605:	.long	^x4C80, ^x8000
d1607:	.long	^x4C80, ^x8000
d1609:	.long	^x4C80, ^x8000
d1611:	.long	^x4C80, ^x8000
d1613:	.long	^x4C00, ^x8000
d1615:	.long	^x4C00, ^x8000
d1617:	.long	^x4C00, ^x8000
d1619:	.long	^x4C00, ^x8000
d1621:	.long	^xCC00, ^x8000
d1623:	.long	^xCC00, ^x8000
d1625:	.long	^xCC00, ^x8000
d1627:	.long	^xCC00, ^x8000
d1629:	.long	^x6380, ^x0
d1631:	.long	^x6380, ^x0
d1633:	.long	^x6380, ^x0
d1635:	.long	^x6380, ^x0
d1637:	.long	^x1D80, ^x0
d1639:	.long	^x1D80, ^x0
d1641:	.long	^x1D80, ^x0
d1643:	.long	^x1D80, ^x0
d1658:	.long	^x4220, ^x0
d1659:	.long	^xDDDD3FDD, ^xDDDDDDDD
d1661:	.long	^x4220, ^x0
d1662:	.long	^xDDDD3FDD, ^xDDDDDDDD
d1664:	.long	^x4120, ^x0
d1665:	.long	^x4120, ^x0
d1667:	.long	^x4120, ^x0
d1668:	.long	^x4120, ^x0
d1670:	.long	^xFFFF40FF, ^xFFFFFFFF
d1671:	.long	^xFFFF40FF, ^xFFFFFFFF
d1673:	.long	^xFFFF40FF, ^xFFFFFFFF
d1674:	.long	^xFFFF40FF, ^xFFFFFFFF
d1676:	.long	^x4140, ^x0
d1677:	.long	^xC160, ^x0
d1679:	.long	^x4140, ^x0
d1680:	.long	^xC160, ^x0
d1682:	.long	^x4A80, ^x0
d1683:	.long	^x44A80, ^x0
d1685:	.long	^x4A80, ^x0
d1686:	.long	^x44A80, ^x0
d1688:	.long	^x4F80, ^x0
d1689:	.long	^xC204, ^x0
d1691:	.long	^x4F80, ^x0
d1692:	.long	^xC204, ^x0
d1694:	.long	^x80, ^x0
d1695:	.long	^x4000, ^x0
d1697:	.long	^x80, ^x0
d1698:	.long	^x4000, ^x0
d1700:	.long	^xFFFF50FF, ^xFFFFFFFF
d1701:	.long	^xFFFF40FF, ^xFFFFFFFF
d1703:	.long	^xFFFF50FF, ^xFFFFFFFF
d1704:	.long	^xFFFF40FF, ^xFFFFFFFF
d1706:	.long	^xFFFF5C7F, ^xFFFFFFFF
d1707:	.long	^x4080, ^x10000
d1709:	.long	^xFFFF5C7F, ^xFFFFFFFF
d1710:	.long	^x4080, ^x10000
d1712:	.long	^x7000, ^x0
d1713:	.long	^x4080, ^x10000
d1715:	.long	^x7000, ^x0
d1716:	.long	^x4080, ^x10000
d1718:	.long	^x3F80, ^x0
d1719:	.long	^x4140, ^x0
d1721:	.long	^x3F80, ^x0
d1722:	.long	^x4140, ^x0
d1724:	.long	^xCF80, ^x0
d1725:	.long	^x4100, ^x0
d1727:	.long	^xCF80, ^x0
d1728:	.long	^x4100, ^x0
d1730:	.long	^xD000, ^x0
d1731:	.long	^x4080, ^x0
d1733:	.long	^xD000, ^x0
d1734:	.long	^x4080, ^x0
d1736:	.long	^xFFFF507F, ^xFFFFFFFF
d1737:	.long	^x4000, ^x0
d1739:	.long	^xFFFF507F, ^xFFFFFFFF
d1740:	.long	^x4000, ^x0
d1742:	.long	^x4080, ^x0, ^x4100, ^x0, ^x4140, ^x0
d1744:	.long	^x4000, ^x0
d1745:	.long	^xFFFF40FF, ^xFFFFFFFF, ^xFFFFC0FF, ^xFFFFFFFF, ^x4080, ^x10000
d1747:	.long	^xFFFF40FF, ^xFFFFFFFF
d1748:	.long	^x2400, ^x0, ^xC080, ^x0, ^xFFFF41FF, ^xFFFFFFFF, ^x80, ^x0
d1750:	.long	^x4140, ^x0
d1751:	.long	^xFFFF4A7F, ^xFFFFFFFF, ^x5900, ^x10000, ^xFFFFDE7F, ^xFFFFFFFF
d1753:	.long	^x4A00, ^x10000
d1754:	.long	^x80, ^x0, ^x80, ^x0
d1756:	.long	^x80, ^x0
d1758:	.long	^xFFFF40FF, ^xFFFFFFFF
d1759:	.long	^x4080, ^x0
d1760:	.long	^x2480, ^x0
d1762:	.long	^x4080, ^x0
d1763:	.long	^x4100, ^x0
d1764:	.long	^x4080, ^x0
d1766:	.long	^x4080, ^x10000
d1767:	.long	^x4100, ^x0
d1768:	.long	^x4080, ^x0
d1770:	.long	^x4100, ^x0
d1771:	.long	^x4080, ^x0
d1772:	.long	^xC080, ^x0
d1774:	.long	^x4100, ^x10000
d1775:	.long	^x4080, ^x0
d1776:	.long	^xC080, ^x0
d1778:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1779:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1780:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1782:	.long	^x4080, ^x0
d1783:	.long	^x4080, ^x0
d1784:	.long	^x2480, ^x0
d1785:	.long	^x7CA0, ^x0
d1786:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1788:	.long	^x7CA0, ^x0
d1789:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1791:	.long	^x7CA0, ^x0
d1792:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1794:	.long	^xFFFF7C9F, ^xFFFFFFFF
d1795:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1797:	.long	^xFFFF7C9F, ^xFFFFFFFF
d1798:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1800:	.long	^xFFFF7C9F, ^xFFFFFFFF
d1801:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1803:	.long	^x7CA0, ^x10000
d1804:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1806:	.long	^x7CA0, ^x10000
d1807:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1809:	.long	^x7CA0, ^x10000
d1810:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1812:	.long	^xFCA0, ^x0
d1813:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1815:	.long	^xFCA0, ^x0
d1816:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1818:	.long	^xFCA0, ^x0
d1819:	.long	^xFFFF7FFF, ^xFFFFFFFF
d1821:	.long	^x8010, ^x0
d1822:	.long	^x10, ^x0
d1824:	.long	^x8010, ^x0
d1825:	.long	^x10, ^x0
d1827:	.long	^x8010, ^x0
d1828:	.long	^x10, ^x0
d1830:	.long	^x8010, ^x0
d1831:	.long	^x10, ^x10000
d1833:	.long	^x8010, ^x0
d1834:	.long	^x10, ^x10000
d1836:	.long	^x8010, ^x0
d1837:	.long	^x10, ^x10000
d1839:	.long	^xFFFF801F, ^xFFFFFFFF
d1840:	.long	^x20, ^x0
d1842:	.long	^xFFFF801F, ^xFFFFFFFF
d1843:	.long	^x20, ^x0
d1845:	.long	^xFFFF801F, ^xFFFFFFFF
d1846:	.long	^x20, ^x0
d1848:	.long	^xBCC0, ^x0
d1849:	.long	^x4010, ^x0
d1851:	.long	^xBCC0, ^x0
d1852:	.long	^x4010, ^x0
d1854:	.long	^xBCC0, ^x0
d1855:	.long	^x4010, ^x0
d1857:	.long	^xFFFFBCBF, ^xFFFFFFFF
d1858:	.long	^x4010, ^x0
d1860:	.long	^xFFFFBCBF, ^xFFFFFFFF
d1861:	.long	^x4010, ^x0
d1863:	.long	^xFFFFBCBF, ^xFFFFFFFF
d1864:	.long	^x4010, ^x0
d1866:	.long	^xBCC0, ^x10000
d1867:	.long	^x4010, ^x0
d1869:	.long	^xBCC0, ^x10000
d1870:	.long	^x4010, ^x0
d1872:	.long	^xBCC0, ^x10000
d1873:	.long	^x4010, ^x0
d1875:	.long	^x3CC0, ^x0
d1876:	.long	^x4010, ^x0
d1878:	.long	^x3CC0, ^x0
d1879:	.long	^x4010, ^x0
d1881:	.long	^x3CC0, ^x0
d1882:	.long	^x4010, ^x0
d1884:	.long	^xFFFF3CBF, ^xFFFFFFFF
d1885:	.long	^x4010, ^x0
d1887:	.long	^xFFFF3CBF, ^xFFFFFFFF
d1888:	.long	^x4010, ^x0
d1890:	.long	^xFFFF3CBF, ^xFFFFFFFF
d1891:	.long	^x4010, ^x0
d1893:	.long	^xBCB0, ^x0
d1894:	.long	^x4010, ^x0
d1896:	.long	^xBCB0, ^x0
d1897:	.long	^x4010, ^x0
d1899:	.long	^xBCB0, ^x0
d1900:	.long	^x4010, ^x0
d1902:	.long	^xFFFFBC4F, ^xFFFFFFFF
d1903:	.long	^x4010, ^x0
d1905:	.long	^xFFFFBC4F, ^xFFFFFFFF
d1906:	.long	^x4010, ^x0
d1908:	.long	^xFFFFBC4F, ^xFFFFFFFF
d1909:	.long	^x4010, ^x0
d1911:	.long	^xFFFFBC0F, ^xFFFFFFFF
d1912:	.long	^x4010, ^x0
d1914:	.long	^xFFFFBC0F, ^xFFFFFFFF
d1915:	.long	^x4010, ^x0
d1917:	.long	^xFFFFBC0F, ^xFFFFFFFF
d1918:	.long	^x4010, ^x0
d1920:	.long	^xFFFFBBEF, ^xFFFFFFFF
d1921:	.long	^x4010, ^x0
d1923:	.long	^xFFFFBBEF, ^xFFFFFFFF
d1924:	.long	^x4010, ^x0
d1926:	.long	^xFFFFBBEF, ^xFFFFFFFF
d1927:	.long	^x4010, ^x0
d1929:	.long	^xFFFFB88F, ^xFFFFFFFF
d1930:	.long	^x4010, ^x0
d1932:	.long	^xFFFFB88F, ^xFFFFFFFF
d1933:	.long	^x4010, ^x0
d1935:	.long	^xFFFFB88F, ^xFFFFFFFF
d1936:	.long	^x4010, ^x0
d1938:	.long	^x3CC0, ^x0
d1939:	.long	^xFFFF401F, ^xFFFFFFFF
d1941:	.long	^x3CC0, ^x0
d1942:	.long	^xFFFF401F, ^xFFFFFFFF
d1944:	.long	^x3CC0, ^x0
d1945:	.long	^xFFFF401F, ^xFFFFFFFF
d1947:	.long	^xFFFF3CBF, ^xFFFFFFFF
d1948:	.long	^xFFFF401F, ^xFFFFFFFF
d1950:	.long	^xFFFF3CBF, ^xFFFFFFFF
d1951:	.long	^xFFFF401F, ^xFFFFFFFF
d1953:	.long	^xFFFF3CBF, ^xFFFFFFFF
d1954:	.long	^xFFFF401F, ^xFFFFFFFF
d1956:	.long	^xBCC0, ^x0
d1957:	.long	^x4010, ^x10000
d1959:	.long	^xBCC0, ^x0
d1960:	.long	^x4010, ^x10000
d1962:	.long	^xBCC0, ^x0
d1963:	.long	^x4010, ^x10000
d1965:	.long	^xBCD0, ^x0
d1966:	.long	^x4010, ^x10000
d1968:	.long	^xBCD0, ^x0
d1969:	.long	^x4010, ^x10000
d1971:	.long	^xBCD0, ^x0
d1972:	.long	^x4010, ^x10000
d1974:	.long	^xFFFFBCDF, ^xFFFFFFFF
d1975:	.long	^x4010, ^x10000
d1977:	.long	^xFFFFBCDF, ^xFFFFFFFF
d1978:	.long	^x4010, ^x10000
d1980:	.long	^xFFFFBCDF, ^xFFFFFFFF
d1981:	.long	^x4010, ^x10000
d1983:	.long	^xC050, ^x55540015
d1984:	.long	^x4050, ^x55550015
d1986:	.long	^xC050, ^x55540015
d1987:	.long	^x4050, ^x55550015
d1989:	.long	^xC050, ^x55540015
d1990:	.long	^x4050, ^x55550015
d1992:	.long	^xFFFF403F, ^xFFFFFFFF
d1993:	.long	^xFFFFC03F, ^xFFFFFFFF
d1995:	.long	^xFFFF403F, ^xFFFFFFFF
d1996:	.long	^xFFFFC03F, ^xFFFFFFFF
d1998:	.long	^xFFFF403F, ^xFFFFFFFF
d1999:	.long	^xFFFFC03F, ^xFFFFFFFF
d2001:	.long	^x10, ^x0
d2002:	.long	^x4000, ^x0
d2004:	.long	^x10, ^x0
d2005:	.long	^x4000, ^x0
d2007:	.long	^x4000, ^x0
d2008:	.long	^x10, ^x0
d2010:	.long	^x10, ^x0
d2011:	.long	^x4000, ^x0
d2013:	.long	^x10, ^x0
d2014:	.long	^x4000, ^x0
d2016:	.long	^x4000, ^x0
d2017:	.long	^x10, ^x0
d2019:	.long	^x10, ^x0
d2020:	.long	^x4000, ^x10000
d2022:	.long	^x10, ^x0
d2023:	.long	^x4000, ^x10000
d2025:	.long	^x4000, ^x10000
d2026:	.long	^x10, ^x0
d2028:	.long	^x10, ^x0
d2029:	.long	^x4000, ^x10000
d2031:	.long	^x10, ^x0
d2032:	.long	^x4000, ^x10000
d2034:	.long	^x4000, ^x10000
d2035:	.long	^x10, ^x0
d2037:	.long	^xFFFF001F, ^xFFFFFFFF
d2038:	.long	^x4000, ^x0
d2040:	.long	^xFFFF001F, ^xFFFFFFFF
d2041:	.long	^x4000, ^x0
d2043:	.long	^x4000, ^x0
d2044:	.long	^xFFFF001F, ^xFFFFFFFF
d2046:	.long	^xFFFF001F, ^xFFFFFFFF
d2047:	.long	^x4000, ^x0
d2049:	.long	^xFFFF001F, ^xFFFFFFFF
d2050:	.long	^x4000, ^x0
d2052:	.long	^x4000, ^x0
d2053:	.long	^xFFFF001F, ^xFFFFFFFF
d2055:	.long	^x20, ^x0
d2056:	.long	^x4000, ^x0
d2058:	.long	^x20, ^x0
d2059:	.long	^x4000, ^x0
d2061:	.long	^x4000, ^x0
d2062:	.long	^x20, ^x0
d2064:	.long	^x20, ^x0
d2065:	.long	^x4000, ^x0
d2067:	.long	^x20, ^x0
d2068:	.long	^x4000, ^x0
d2070:	.long	^x4000, ^x0
d2071:	.long	^x20, ^x0
d2073:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2074:	.long	^x4020, ^x0
d2076:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2077:	.long	^x4020, ^x0
d2079:	.long	^x4020, ^x0
d2080:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2082:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2083:	.long	^x4020, ^x0
d2085:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2086:	.long	^x4020, ^x0
d2088:	.long	^x4020, ^x0
d2089:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2091:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2092:	.long	^x4010, ^x10000
d2094:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2095:	.long	^x4010, ^x10000
d2097:	.long	^x4010, ^x10000
d2098:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2100:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2101:	.long	^x4010, ^x10000
d2103:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2104:	.long	^x4010, ^x10000
d2106:	.long	^x4010, ^x10000
d2107:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2109:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2110:	.long	^x4010, ^x0
d2112:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2113:	.long	^x4010, ^x0
d2115:	.long	^x4010, ^x0
d2116:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2118:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2119:	.long	^x4010, ^x0
d2121:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2122:	.long	^x4010, ^x0
d2124:	.long	^x4010, ^x0
d2125:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2127:	.long	^xFFFF401F, ^xFFFFFFFF
d2128:	.long	^xFFFF401F, ^xFFFFFFFF
d2130:	.long	^xFFFF401F, ^xFFFFFFFF
d2131:	.long	^xFFFF401F, ^xFFFFFFFF
d2133:	.long	^xFFFF401F, ^xFFFFFFFF
d2134:	.long	^xFFFF401F, ^xFFFFFFFF
d2136:	.long	^xFFFF401F, ^xFFFFFFFF
d2137:	.long	^xFFFF401F, ^xFFFFFFFF
d2139:	.long	^xFFFF401F, ^xFFFFFFFF
d2140:	.long	^xFFFF401F, ^xFFFFFFFF
d2142:	.long	^xFFFF401F, ^xFFFFFFFF
d2143:	.long	^xFFFF401F, ^xFFFFFFFF
d2145:	.long	^x4010, ^x10000
d2146:	.long	^x4010, ^x10000
d2148:	.long	^x4010, ^x10000
d2149:	.long	^x4010, ^x10000
d2151:	.long	^x4010, ^x10000
d2152:	.long	^x4010, ^x10000
d2154:	.long	^x4010, ^x10000
d2155:	.long	^x4010, ^x10000
d2157:	.long	^x4010, ^x10000
d2158:	.long	^x4010, ^x10000
d2160:	.long	^x4010, ^x10000
d2161:	.long	^x4010, ^x10000
d2163:	.long	^x4010, ^x10000
d2164:	.long	^xFFFF401F, ^xFFFFFFFF
d2166:	.long	^x4010, ^x10000
d2167:	.long	^xFFFF401F, ^xFFFFFFFF
d2169:	.long	^xFFFF401F, ^xFFFFFFFF
d2170:	.long	^x4010, ^x10000
d2172:	.long	^x4010, ^x10000
d2173:	.long	^xFFFF401F, ^xFFFFFFFF
d2175:	.long	^x4010, ^x10000
d2176:	.long	^xFFFF401F, ^xFFFFFFFF
d2178:	.long	^xFFFF401F, ^xFFFFFFFF
d2179:	.long	^x4010, ^x10000
d2181:	.long	^x4028, ^x0
d2182:	.long	^xAAAA3FFA, ^xAAAAAAAA
d2184:	.long	^x4028, ^x0
d2185:	.long	^xAAAA3FFA, ^xAAAAAAAA
d2187:	.long	^xAAAA3FFA, ^xAAAAAAAA
d2188:	.long	^x4028, ^x0
d2190:	.long	^x4028, ^x0
d2191:	.long	^xAAAA3FFA, ^xAAAAAAAA
d2193:	.long	^x4028, ^x0
d2194:	.long	^xAAAA3FFA, ^xAAAAAAAA
d2196:	.long	^xAAAA3FFA, ^xAAAAAAAA
d2197:	.long	^x4028, ^x0
d2199:	.long	^x34564012, ^xCDEF78AB
d2200:	.long	^xEDCBC07F, ^x6543A987
d2202:	.long	^x34564012, ^xCDEF78AB
d2203:	.long	^xEDCBC07F, ^x6543A987
d2205:	.long	^xEDCBC07F, ^x6543A987
d2206:	.long	^x34564012, ^xCDEF78AB
d2208:	.long	^x34564012, ^xCDEF78AB
d2209:	.long	^xEDCBC07F, ^x6543A987
d2211:	.long	^x34564012, ^xCDEF78AB
d2212:	.long	^xEDCBC07F, ^x6543A987
d2214:	.long	^xEDCBC07F, ^x6543A987
d2215:	.long	^x34564012, ^xCDEF78AB
d2217:	.long	^x7FF0, ^x0
d2218:	.long	^xFFFF401F, ^xFFFFFFFF
d2220:	.long	^x7FF0, ^x0
d2221:	.long	^xFFFF401F, ^xFFFFFFFF
d2223:	.long	^xFFFF401F, ^xFFFFFFFF
d2224:	.long	^x7FF0, ^x0
d2226:	.long	^x7FF0, ^x0
d2227:	.long	^xFFFF401F, ^xFFFFFFFF
d2229:	.long	^x7FF0, ^x0
d2230:	.long	^xFFFF401F, ^xFFFFFFFF
d2232:	.long	^xFFFF401F, ^xFFFFFFFF
d2233:	.long	^x7FF0, ^x0
d2235:	.long	^x20, ^x0
d2236:	.long	^x20, ^x0
d2238:	.long	^x20, ^x0
d2239:	.long	^x20, ^x0
d2241:	.long	^x20, ^x0
d2242:	.long	^x20, ^x0
d2244:	.long	^x20, ^x0
d2245:	.long	^x20, ^x0
d2247:	.long	^x20, ^x0
d2248:	.long	^x20, ^x0
d2250:	.long	^x20, ^x0
d2251:	.long	^x20, ^x0
d2253:	.long	^xFFFF001F, ^xFFFFFFFF
d2254:	.long	^x30, ^x0
d2256:	.long	^xFFFF001F, ^xFFFFFFFF
d2257:	.long	^x30, ^x0
d2259:	.long	^x30, ^x0
d2260:	.long	^xFFFF001F, ^xFFFFFFFF
d2262:	.long	^xFFFF001F, ^xFFFFFFFF
d2263:	.long	^x30, ^x0
d2265:	.long	^xFFFF001F, ^xFFFFFFFF
d2266:	.long	^x30, ^x0
d2268:	.long	^x30, ^x0
d2269:	.long	^xFFFF001F, ^xFFFFFFFF
d2271:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2272:	.long	^x8000, ^x10000
d2274:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2275:	.long	^x8000, ^x10000
d2277:	.long	^x8000, ^x10000
d2278:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2280:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2281:	.long	^x8000, ^x10000
d2283:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2284:	.long	^x8000, ^x10000
d2286:	.long	^x8000, ^x10000
d2287:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2289:	.long	^x4028, ^x0
d2290:	.long	^x4010, ^x0
d2292:	.long	^x4028, ^x0
d2293:	.long	^x4020, ^x0
d2295:	.long	^xFFFF401F, ^xFFFFFFFF
d2296:	.long	^x4010, ^x10000
d2298:	.long	^x4010, ^x10000
d2299:	.long	^xFFFF401F, ^xFFFFFFFF
d2301:	.long	^x4028, ^x0
d2302:	.long	^x71C7404C, ^xC71C1C71
d2304:	.long	^x10, ^x0
d2305:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2307:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2308:	.long	^x10, ^x0
d2310:	.long	^x4024, ^x0
d2311:	.long	^x4028, ^x0
d2313:	.long	^x4000, ^x0
d2315:	.long	^x4000, ^x0
d2317:	.long	^x4000, ^x0
d2319:	.long	^x4000, ^x0
d2321:	.long	^x4018, ^x0
d2323:	.long	^x4018, ^x0
d2325:	.long	^x4018, ^x0
d2327:	.long	^x4018, ^x0
d2329:	.long	^x4024, ^x0
d2331:	.long	^x4024, ^x0
d2333:	.long	^x4024, ^x0
d2335:	.long	^x4024, ^x0
d2337:	.long	^xC000, ^x0
d2339:	.long	^xC000, ^x0
d2341:	.long	^xC000, ^x0
d2343:	.long	^xC000, ^x0
d2345:	.long	^xC018, ^x0
d2347:	.long	^xC018, ^x0
d2349:	.long	^xC018, ^x0
d2351:	.long	^xC018, ^x0
d2353:	.long	^x3FF0, ^x0
d2355:	.long	^x3FF0, ^x0
d2357:	.long	^x3FF0, ^x0
d2359:	.long	^x3FF0, ^x0
d2361:	.long	^xBFF0, ^x0
d2363:	.long	^xBFF0, ^x0
d2365:	.long	^xBFF0, ^x0
d2367:	.long	^xBFF0, ^x0
d2369:	.long	^xE000407F, ^x0
d2371:	.long	^xE000407F, ^x0
d2373:	.long	^xE000407F, ^x0
d2375:	.long	^xE000407F, ^x0
d2377:	.long	^x1000C080, ^x0
d2379:	.long	^x1000C080, ^x0
d2381:	.long	^x1000C080, ^x0
d2383:	.long	^x1000C080, ^x0
d2385:	.long	^x2000C080, ^x0
d2387:	.long	^x2000C080, ^x0
d2389:	.long	^x2000C080, ^x0
d2391:	.long	^x2000C080, ^x0
d2393:	.long	^x4080, ^x0
d2395:	.long	^x4080, ^x0
d2397:	.long	^x4080, ^x0
d2399:	.long	^x4080, ^x0
d2401:	.long	^xFFE040FF, ^x0
d2403:	.long	^xFFE040FF, ^x0
d2405:	.long	^xFFE040FF, ^x0
d2407:	.long	^xFFE040FF, ^x0
d2409:	.long	^x10C100, ^x0
d2411:	.long	^x10C100, ^x0
d2413:	.long	^x10C100, ^x0
d2415:	.long	^x10C100, ^x0
d2417:	.long	^x4100, ^x0
d2419:	.long	^x4100, ^x0
d2421:	.long	^x4100, ^x0
d2423:	.long	^x4100, ^x0
d2425:	.long	^x4200, ^x0
d2427:	.long	^x4200, ^x0
d2429:	.long	^x4200, ^x0
d2431:	.long	^x4200, ^x0
d2433:	.long	^xC200, ^x0
d2435:	.long	^xC200, ^x0
d2437:	.long	^xC200, ^x0
d2439:	.long	^xC200, ^x0
d2441:	.long	^xFFFF41FF, ^xE000
d2443:	.long	^xFFFF41FF, ^xE000
d2445:	.long	^xFFFF41FF, ^xE000
d2447:	.long	^xFFFF41FF, ^xE000
d2449:	.long	^x4210, ^x0
d2451:	.long	^x4210, ^x0
d2453:	.long	^x4210, ^x0
d2455:	.long	^x4210, ^x0
d2457:	.long	^xC210, ^x0
d2459:	.long	^xC210, ^x0
d2461:	.long	^xC210, ^x0
d2463:	.long	^xC210, ^x0
d2465:	.long	^x4290, ^x50000000
d2467:	.long	^x4290, ^x50000000
d2469:	.long	^x4290, ^x50000000
d2471:	.long	^x4290, ^x50000000
d2473:	.long	^xFFFF41FF, ^xFFE0
d2475:	.long	^xFFFF41FF, ^xFFE0
d2477:	.long	^xFFFF41FF, ^xFFE0
d2479:	.long	^xFFFF41FF, ^xFFE0
d2481:	.long	^xC200, ^x10
d2483:	.long	^xC200, ^x10
d2485:	.long	^xC200, ^x10
d2487:	.long	^xC200, ^x10
d2489:	.long	^xC200, ^x20
d2491:	.long	^xC200, ^x20
d2493:	.long	^xC200, ^x20
d2495:	.long	^xC200, ^x20
d2497:	.long	^x4190, ^x1000
d2499:	.long	^x4190, ^x1000
d2501:	.long	^x4190, ^x1000
d2503:	.long	^x4190, ^x1000
d2505:	.long	^x4180, ^x1000
d2507:	.long	^x4180, ^x1000
d2509:	.long	^x4180, ^x1000
d2511:	.long	^x4180, ^x1000
d2513:	.long	^xC180, ^x1000
d2515:	.long	^xC180, ^x1000
d2517:	.long	^xC180, ^x1000
d2519:	.long	^xC180, ^x1000
d2521:	.long	^x4470, ^x0
d2523:	.long	^x4470, ^x0
d2525:	.long	^x4470, ^x0
d2527:	.long	^x4470, ^x0
d2529:	.long	^x3BB0, ^x0
d2531:	.long	^x3BB0, ^x0
d2533:	.long	^x3BB0, ^x0
d2535:	.long	^x3BB0, ^x0
d2550:	.long	^x4044, ^x0
d2551:	.long	^xBBBB3FFB, ^xBBBBBBBB
d2553:	.long	^x4044, ^x0
d2554:	.long	^xBBBB3FFB, ^xBBBBBBBB
d2556:	.long	^x4024, ^x0
d2557:	.long	^x4024, ^x0
d2559:	.long	^x4024, ^x0
d2560:	.long	^x4024, ^x0
d2562:	.long	^xFFFF401F, ^xFFFFFFFF
d2563:	.long	^xFFFF401F, ^xFFFFFFFF
d2565:	.long	^xFFFF401F, ^xFFFFFFFF
d2566:	.long	^xFFFF401F, ^xFFFFFFFF
d2568:	.long	^x4028, ^x0
d2569:	.long	^xC02C, ^x0
d2571:	.long	^x4028, ^x0
d2572:	.long	^xC02C, ^x0
d2574:	.long	^x4150, ^x0
d2575:	.long	^x4150, ^x8000
d2577:	.long	^x4150, ^x0
d2578:	.long	^x4150, ^x8000
d2580:	.long	^x41F0, ^x0
d2581:	.long	^x8000C040, ^x0
d2583:	.long	^x41F0, ^x0
d2584:	.long	^x8000C040, ^x0
d2586:	.long	^x10, ^x0
d2587:	.long	^x4000, ^x0
d2589:	.long	^x10, ^x0
d2590:	.long	^x4000, ^x0
d2592:	.long	^xFFFF421F, ^xFFFFFFFF
d2593:	.long	^xFFFF401F, ^xFFFFFFFF
d2595:	.long	^xFFFF421F, ^xFFFFFFFF
d2596:	.long	^xFFFF401F, ^xFFFFFFFF
d2598:	.long	^xFFFF435F, ^xFFFFFFFF
d2599:	.long	^x4010, ^x10000
d2601:	.long	^xFFFF435F, ^xFFFFFFFF
d2602:	.long	^x4010, ^x10000
d2604:	.long	^x45D0, ^x0
d2605:	.long	^x4010, ^x10000
d2607:	.long	^x45D0, ^x0
d2608:	.long	^x4010, ^x10000
d2610:	.long	^x3FF0, ^x0
d2611:	.long	^x4028, ^x0
d2613:	.long	^x3FF0, ^x0
d2614:	.long	^x4028, ^x0
d2616:	.long	^xC1F0, ^x0
d2617:	.long	^x4020, ^x0
d2619:	.long	^xC1F0, ^x0
d2620:	.long	^x4020, ^x0
d2622:	.long	^xC200, ^x0
d2623:	.long	^x4010, ^x0
d2625:	.long	^xC200, ^x0
d2626:	.long	^x4010, ^x0
d2628:	.long	^xFFFF420F, ^xFFFFFFFF
d2629:	.long	^x4000, ^x0
d2631:	.long	^xFFFF420F, ^xFFFFFFFF
d2632:	.long	^x4000, ^x0
d2634:	.long	^x4010, ^x0, ^x4020, ^x0, ^x4028, ^x0
d2636:	.long	^x4000, ^x0
d2637:	.long	^xFFFF401F, ^xFFFFFFFF, ^xFFFFC01F, ^xFFFFFFFF, ^x4010, ^x10000
d2639:	.long	^xFFFF401F, ^xFFFFFFFF
d2640:	.long	^x3CB0, ^x0, ^xC010, ^x0, ^xFFFF403F, ^xFFFFFFFF, ^x10, ^x0
d2642:	.long	^x4028, ^x0
d2643:	.long	^xFFFF414F, ^xFFFFFFFF, ^x4320, ^x10000, ^xFFFFC3CF, ^xFFFFFFFF
d2645:	.long	^x4140, ^x10000
d2646:	.long	^x10, ^x0, ^x10, ^x0
d2648:	.long	^x10, ^x0
d2650:	.long	^xFFFF401F, ^xFFFFFFFF
d2651:	.long	^x4010, ^x0
d2652:	.long	^x3CC0, ^x0
d2654:	.long	^x4010, ^x0
d2655:	.long	^x4020, ^x0
d2656:	.long	^x4010, ^x0
d2658:	.long	^x4010, ^x10000
d2659:	.long	^x4020, ^x0
d2660:	.long	^x4010, ^x0
d2662:	.long	^x4020, ^x0
d2663:	.long	^x4010, ^x0
d2664:	.long	^xC010, ^x0
d2666:	.long	^x4020, ^x10000
d2667:	.long	^x4010, ^x0
d2668:	.long	^xC010, ^x0
d2670:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2671:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2672:	.long	^xFFFF7FFF, ^xFFFFFFFF
d2674:	.long	^x4010, ^x0
d2675:	.long	^x4010, ^x0
d2676:	.long	^x3CC0, ^x0
