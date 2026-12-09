		// zero-width lines as the X server writes them (registers by code
		// address; GXcopy, so COMMAND bit 18 is masked off)
		// PolyLine, CoordModeOrigin, CapButt (X:C42DC): 0x300, then 0x308
		// per point, then 0x31C = 1 for the last pixel
		lclear;
		lgc(32'h848B0428, 8'h09, 8'h04, 600, 400, 600, 400, 728, 480, 16'h639C, 16'h03B3);
		lw(32'h3900D300, 5, 5);
		lw(32'h3900D308, 20, 60);   lref(5, 5, 60, 20, 1);
		lw(32'h3900D308, 70, 30);   lref(60, 20, 30, 70, 1);
		lw(32'h3900D308, 40, 100);  lref(30, 70, 100, 40, 1);
		lw(32'h3900D308, 5, 100);   lref(100, 40, 100, 5, 1);
		bus(1, 4'hF, 32'h3900D31C, 32'h00000001);  lref(100, 5, 101, 5, 1);
		lchk("PolyLine");
		// CoordModePrevious: {dy, dx} to 0x31C; origin 610,405, clipped
		lclear;
		lgc(32'h848B0428, 8'h09, 8'h04, 610, 405, 615, 410, 690, 450, 16'h639C, 16'h03B3);
		lw(32'h3900D300, 3, 3);
		lw(32'h3900D31C, 10, 60);   lref(3, 3, 63, 13, 1);
		lw(32'h3900D31C, 40, -20);  lref(63, 13, 43, 53, 1);
		lw(32'h3900D31C, -30, 0);   lref(43, 53, 43, 23, 1);
		lw(32'h3900D31C, -20, 50);  lref(43, 23, 93, 3, 1);
		lw(32'h3900D31C, -7, -7);   lref(93, 3, 86, -4, 1);
		bus(1, 4'hF, 32'h3900D31C, 32'h00000001);  lref(86, -4, 87, -4, 1);
		lchk("PolyLine relative, clip");
		// CapNotLast: no closing write, the last point stays undrawn
		lclear;
		lgc(32'h848B0428, 8'h09, 8'h04, 600, 400, 600, 400, 728, 480, 16'h639C, 16'h03B3);
		lw(32'h3900D300, 60, 10);
		lw(32'h3900D308, 75, 40);   lref(10, 60, 40, 75, 1);
		lw(32'h3900D308, 75, 10);   lref(40, 75, 10, 75, 1);
		lchk("PolyLine CapNotLast");
		// PolySegment, CapButt (X:C47D0): COMMAND bit 10 cleared for the
		// loop, 0x330 = start, page E 0x310 = end
		lclear;
		lgc(32'h848B0428, 8'h09, 8'h04, 600, 400, 600, 400, 728, 480, 16'h639C, 16'h03B3);
		bus(1, 4'hF, 32'h390011EC, 32'h848B0028);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 9, 120);  lref(5, 5, 120, 9, 0);
		lw(32'h3900D330, 70, 8);   lw(32'h3900E310, 20, 8);   lref(8, 70, 8, 20, 0);
		lw(32'h3900D330, 50, 50);  lw(32'h3900E310, 50, 50);  lref(50, 50, 50, 50, 0);
		lw(32'h3900D330, 70, 120); lw(32'h3900E310, 10, 70);  lref(120, 70, 70, 10, 0);
		lw(32'h3900D330, 40, 20);  lw(32'h3900E310, 45, 0);   lref(20, 40, 0, 45, 0);
		bus(1, 4'hF, 32'h390011EC, 32'h848B0428);
		lchk("PolySegment");
		// pixmap descriptor (MPC 0x6000, 0x2001), CapNotLast segments
		lclear;
		lgc(32'h848B0420, 8'h0B, 8'h04, 600, 400, 600, 400, 728, 480, 16'h6000, 16'h2001);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 5, 30);   lref(5, 5, 30, 5, 1);
		lw(32'h3900D330, 6, 30);   lw(32'h3900E310, 60, 3);   lref(30, 6, 3, 60, 1);
		lchk("PolySegment CapNotLast");
		// PolyPoint (X:C3F6C): 0x338 per point, clipped
		lclear;
		lgc(32'h848B0428, 8'h09, 8'h04, 600, 400, 600, 400, 700, 470, 16'h639C, 16'h03B3);
		lw(32'h3900D338, 0, 0);     lref(0, 0, 0, 0, 0);
		lw(32'h3900D338, 79, 127);  lref(127, 79, 127, 79, 0);
		lw(32'h3900D338, 60, 50);   lref(50, 60, 50, 60, 0);
		lw(32'h3900D338, 69, 99);   lref(99, 69, 99, 69, 0);
		lchk("PolyPoint");
		// dashed PolyLine (X:C3AE4), dashes {4, 2} offset 3: mask and
		// length from X:B65C0 (5 periods, 30 bits)
		lclear;
		lgc(32'h848B0420, 8'h09, 8'h04, 600, 400, 600, 400, 728, 480, 16'h0000, 16'h0000);
		ldash(3, 32'h0F3CF3CF, 30, 0);
		bus(1, 4'hF, 32'h390011FC, 32'h00006134);
		bus(1, 4'hF, 32'h3900D7A4, 32'h00002137);
		bus(1, 4'hF, 32'h3900226C, 32'h000C000C);
		lw(32'h3900D300, 2, 2);     lph = 3;
		lw(32'h3900D308, 2, 120);   lref(2, 2, 120, 2, 1);
		lw(32'h3900D308, 60, 120);  lref(120, 2, 120, 60, 1);
		lw(32'h3900D308, 30, 5);    lref(120, 60, 5, 30, 1);
		bus(1, 4'hF, 32'h3900D31C, 32'h00000001);  lref(5, 30, 6, 30, 1);
		lchk("dashed PolyLine");
		// double-dashed PolySegment (X:C3D7C), {5, 3, 2, 2} offset 7, BG in
		// the gaps, each segment from the offset
		lclear;
		lgc(32'h848B0420, 8'h0A, 8'h05, 600, 400, 600, 400, 728, 480, 16'h0000, 16'h0000);
		ldash(7, 32'h0031F31F, 24, 1);
		bus(1, 4'hF, 32'h390011FC, 32'h00006134);
		bus(1, 4'hF, 32'h3900D7A4, 32'h000023B9);
		bus(1, 4'hF, 32'h390011EC, 32'h848B0020);
		bus(1, 4'hF, 32'h3900126C, 32'h001C001C);
		lw(32'h3900D330, 10, 3);   lw(32'h3900E310, 10, 100); lph = 7; lref(3, 10, 100, 10, 0);
		lw(32'h3900D330, 20, 100); lw(32'h3900E310, 25, 3);   lph = 7; lref(100, 20, 3, 25, 0);
		lw(32'h3900D330, 30, 60);  lw(32'h3900E310, 75, 60);  lph = 7; lref(60, 30, 60, 75, 0);
		bus(1, 4'hF, 32'h390011EC, 32'h848B0420);
		lchk("2-dash PolySegment");
		// page E 0x310 still ends a copy after the lines
		tcopy(101, 300, 106, 300, 61, 13, "right 5 after lines");
