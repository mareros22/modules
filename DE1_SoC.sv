module DE1_SoC (CLOCK_50, HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, LEDR, SW, KEY);

	input  logic		 CLOCK_50;	// 50MHz clock
	input logic [9:0] SW;
	input logic [3:0] KEY;
	output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;	// active low
	output logic [9:0] LEDR;
	logic reset, start;
	logic [7:0] result;
	logic [6:0] digits2, digits1, digits0;
	logic [6:0] results_digits2, results_digits1, results_digits0;
	logic [6:0] op_digits0, op_digits1, op_digits2;
	logic [2:0] stage;
	
	pulse_gen_synch reset_synch (.clk(CLOCK_50), .d(KEY[0]), .q(reset));
	pulse_gen_synch start_synch (.clk(CLOCK_50), .d(KEY[3]), .q(start));
	
	calculator calc (.clk(CLOCK_50), .start(start), .accept(start), .reset(reset), .sw(SW[7:0]), .result(result), .stage(stage), .finished(LEDR[0]));
	calc_seg7s_nums seg_SW(.hex(SW[7:0]), .base(SW[9]), .leds2(digits2), .leds1(digits1), .leds0(digits0));
	calc_seg7s_nums seg_val(.hex(result), .base(SW[9]), .leds2(results_digits2), .leds1(results_digits1), .leds0(results_digits0));
	calc_seg7s_ops seg_op (.hex(SW[2:0]), .leds2(op_digits2), .leds1(op_digits1), .leds0(op_digits0));
	
	assign HEX5 = 7'b1111111;
	assign HEX4 = 7'b1111111;
	assign HEX3 = 7'b1111111;
	always_comb begin
		case (stage) 
			3'b000, 3'b100 : begin
					HEX2 <= 7'b1111111;
					HEX1 <= 7'b1111111;
					HEX0 <= 7'b1111111;
				end
			3'b001 : begin
					HEX2 <= op_digits2;
					HEX1 <= op_digits1;
					HEX0 <= op_digits0;
				end
			3'b010, 3'b011 : begin
					HEX2 <= digits2;
					HEX1 <= digits1;
					HEX0 <= digits0;
				end
			3'b101 : begin
				HEX2 <= results_digits2;
				HEX1 <= results_digits1;
				HEX0 <= results_digits0;
			
			end
			default : begin
			    HEX2 <= 7'b0111111;
				HEX1 <= 7'b0111111;
				HEX0 <= 7'b0111111;
			end
		endcase
	
	end
	assign LEDR[9] = (stage >= 1);
	assign LEDR[8] = (stage >= 2);
	assign LEDR[7] = (stage >= 3);
	assign LEDR[6] = (stage >= 4);
endmodule  // DE1_SoC
