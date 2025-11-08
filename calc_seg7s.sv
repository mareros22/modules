module calc_seg7s_nums (hex, base, leds2, leds1, leds0);
	input logic [6:0] hex;
	input logic base; // 0=hex, 1=dec
	output logic [6:0] leds2, leds1, leds0;
	logic [6:0] num;
	logic [4:0] divisor;
	assign divisor = base ? 16 : 10;
	logic [3:0] digit0, digit1, digit2;
	logic [6:0] leds2_int;
	logic neg;
	assign neg = (!base & hex[6]);
	assign num = neg ? (~hex) + 1 : hex;
	assign digit2 = base ? num/ (256) : num / 100;
	assign digit1 = base ? (num % 256) / 16 : (num % 100)/10;
	assign digit0 = base ? num % 16 : num % 10;
	assign leds2 = neg ? 7'b0111111 : leds2_int;
	seg7 seg2 (.hex(digit2), .leds(leds2_int));
	seg7 seg1 (.hex(digit1), .leds(leds1));
	seg7 seg0 (.hex(digit0), .leds(leds0));

endmodule

module seg7(hex, leds);
	input logic [3:0] hex;
	output logic [6:0] leds;
	always_comb begin
		case (hex)
			4'b0000 : leds <= ~7'b0111111;
			4'b0001 : leds <= ~7'b0000110;
			4'b0010 : leds <= ~7'b1011011;
			4'b0011 : leds <= ~7'b1001111;
			4'b0100 : leds <= ~7'b1100110;
			4'b0101 : leds <= ~7'b1101101;
			4'b0110 : leds <= ~7'b1111101;
			4'b0111 : leds <= ~7'b0000111;
			4'b1000 : leds <= ~7'b1111111;
			4'b1001 : leds <= ~7'b1101111;
			4'b1010 : leds <= ~7'b1110111;
			4'b1011 : leds <= ~7'b1111100;
			4'b1100 : leds <= ~7'b0111001;
			4'b1101 : leds <= ~7'b1011110;
			4'b1110 : leds <= ~7'b1111001;
			4'b1111 : leds <= ~7'b1110001;
		endcase
	end
endmodule

module calc_seg7s_ops (hex, leds2, leds1, leds0);
	input logic [2:0] hex;
	output logic [6:0]leds2, leds1, leds0;

	// 00 : !, 001 : &, 010 : |, 011 : ^, 100 : +, 101 : -, 110: <<, 111: >>
	always_comb begin
		case (hex)
			3'b000 : begin
					leds2 <= ~7'b1010100; // N
					leds1 <= ~7'b1011100; // O
					leds0 <= ~7'b1111000; // T
				end
			3'b001 : begin
					leds2 <= ~7'b1110111; // A
					leds1 <= ~7'b1010100; // N
					leds0 <= ~7'b1011110; // D
				end
			3'b010 : begin
					leds2 <= ~7'b0;
					leds1 <= ~7'b1011100; // O
					leds0 <= ~7'b1010000; // R
					
				end
			3'b011 : begin
				leds2 <= ~7'b1110110; // X
				leds1 <= ~7'b1011100; // O
				leds0 <= ~7'b1010000; // R
			
			end
			3'b100 : begin
				leds2 <= ~7'b1101101; // S
				leds1 <= ~7'b0111110; // U
				leds0 <= ~7'b1010101; // M
			end
			3'b101 : begin
				leds2 <= ~7'b1011110; // D
				leds1 <= ~7'b0000100; // I
				leds0 <= ~7'b1110001; // F
			end
			3'b110 : begin
				leds2 <= ~7'b1101101; // S
				leds1 <= ~7'b1110110; // H
				leds0 <= ~7'b0111000; // L
			end
			3'b111 : begin
				leds2 <= ~7'b1101101; // S
				leds1 <= ~7'b1110110; // H
				leds0 <= ~7'b1010000; // R
			end
		endcase
	end

endmodule

