module calculator (clk, start, accept, reset, sw, result, stage, finished);

	input logic clk, start, accept, reset; // ext inputs
	input logic [7:0] sw;
	output logic [7:0] result;
	output logic [2:0] stage;
	output logic finished;
	
	enum logic [2:0]{idle, op_input, a_input, b_input, calculate, done} ps, ns;
	logic [7:0] a, b, current;
	logic [2:0] op; // 000 : !, 001 : &, 010 : |, 011 : ^, 100 : +, 101 : -, 110 : <<, 111 : >>
	logic operand_num;
	logic save_a, save_b, save_op;
	assign stage = ps;
	assign finished = (ps == done);
	always_comb begin
		case (ps)
			idle : ns <= start ? op_input : idle;
			op_input : ns <= accept ? a_input : op_input;
			a_input : ns <= accept ? (operand_num ? b_input : calculate): a_input;
			b_input : ns <= accept ? calculate : b_input;
			calculate : ns <= done;
			done : ns <= reset ? idle : done;
		endcase
	end
	assign save_a = (ps == a_input && accept);
	assign save_b = (ps == b_input && accept);
	assign save_op = (ps == op_input && accept);
	assign operand_num = ~(op == 3'b000 || op == 3'b110 || op == 3'b111);
	register #(.n(8)) a_reg (.clk(clk), .reset(reset), .enable(save_a), .d(sw), .q(a));
	register #(.n(8)) b_reg (.clk(clk), .reset(reset), .enable(save_b), .d(sw), .q(b));
	register #(.n(3)) op_reg (.clk(clk), .reset(reset), .enable(save_op), .d(sw[2:0]), .q(op));
	
	mux_8 #(.n(8)) selector (.a(~a), .b(a&b), .c(a|b), .d(a^b), .e(a+b), .f(a-b), .g({a[6:0], 1'b0}), .h({a[7], a[7:1]}), .s(op), .o(result));
	always_ff @(posedge clk) begin
		ps <= reset ? idle : ns;
	end
endmodule // calculator

module calculator_tb();
	parameter T = 20;
	logic clk, start, accept, reset; // ext inputs
	logic [7:0] sw;
	logic [7:0] result;
	logic [2:0] stage;
	logic finished;
	calculator dut(.*);
	initial begin
		clk <= 0;
		forever #(T/2) clk <= ~clk;
	end
	
	initial begin 
		start <= 1'b0; accept <= 1'b0; reset <= 1'b1; sw <= 8'b00000000; @(posedge clk)
		// test operation 000 (!)			
		$display("Testing NOT");
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b00000000)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("NOT of %8b is %8b", 8'b00000000, result);
												reset <= 1'b1; 						  @(posedge clk)
		assert(result == 8'b11111111);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11111111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("NOT of %8b is %8b", 8'b11111111, result);
		assert(result == 8'b00000000);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b10101110)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b10101110;  @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("NOT of %8b is %8b", 8'b10101110, result);
		assert(result == 8'b01010001);
												reset <= 1'b1; 						  @(posedge clk)
		// test operation 001 (&)
		$display("Testing AND");
										reset <= 1'b0;							  @(posedge clk) // Test (8'b11110000 & 8'b00001111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000001; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11110000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00001111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
		$display("AND of %8b and %8b is %8b", 8'b11110000, 8'b00001111, result);
		assert(result == 8'b00000000);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test (8'b00110011 & 8'b01010101)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000001; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00110011; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b01010101; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
		$display("AND of %8b and %8b is %8b", 8'b00110011, 8'b01010101, result);
		assert(result == 8'b00010001);
												reset <= 1'b1; 						  @(posedge clk)
		// test operation 010 (|)
		$display("Testing OR");
										reset <= 1'b0;							  @(posedge clk) // Test (8'b11110000 & 8'b00001111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000010; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11110000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00001111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
		$display("OR of %8b and %8b is %8b", 8'b11110000, 8'b00001111, result);
		assert(result == 8'b11111111);
												reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b0000000 & 8'b01010101)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000010; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b01010101; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
		$display("OR of %8b and %8b is %8b", 8'b00000000, 8'b01010101, result);
		assert(result == 8'b01010101);
												reset <= 1'b1; 						  @(posedge clk)
		// test operation 011 (^)
		$display("Testing XOR");
										reset <= 1'b0;							  @(posedge clk) // Test (8'b11110000 ^ 8'b00001111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000011; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11110000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00001111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
		$display("OR of %8b and %8b is %8b", 8'b11110000, 8'b00001111, result);
		assert(result == 8'b11111111);
												reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b0000000 ^ 8'b00000000)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000011; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
		$display("OR of %8b and %8b is %8b", 8'b00000000, 8'b00000000, result);
		assert(result == 8'b00000000);
												reset <= 1'b1; 						  @(posedge clk)
		// test operation 100 (+)
		$display("Testing SUM");
															reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b0000001 & 8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000100; @(posedge clk)
		@(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00001111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11110000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
		$display("SUM of %8b and %8b is %8b", 8'b11110000, 8'b00001111, result);
		assert(result == 8'b11111111);
												reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b0000001 & 8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000100; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11111111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000001; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
		$display("SUM of %8b and %8b is %8b", 8'b00000001, 8'b11111111, result);
		assert(result == 8'b00000000);
												reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b00000011 & 8'b00000001)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000100; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000011; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000001; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
		$display("SUM of %8b and %8b is %8b", 8'b00000011, 8'b00000001, result);
		assert(result == 8'b00000100);
												reset <= 1'b1; 						  @(posedge clk)
		// test operation 101 (-)
		$display("Testing DIF");
															reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b0000001 & 8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000101; @(posedge clk)
		@(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 16; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 17; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
		$display("DIF of %8b and %8b is %8b", 16, 17, result);
		assert(result == 8'b11111111);
												reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b0000001 & 8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000101; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 100; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 25; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
		$display("DIF of %8b and %8b is %8b", 100, 25, result);
		assert(result == 8'b01001011);
												reset <= 1'b1; 						  @(posedge clk)
												reset <= 1'b0;							  @(posedge clk) // Test (8'b00000011 & 8'b00000001)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000101; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= -5; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 				 sw <= -10; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0;                                @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
																					  @(posedge clk)
		$display("DIF of %8b and %8b is %8b", -5, -10, result);
		assert(result == 8'b00000101);
												reset <= 1'b1; 						  @(posedge clk)
		// test operation 110 (<<)
		$display("Testing LSH");
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b00000000)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000110; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("LSH of %8b is %8b", 8'b00000000, result);
												reset <= 1'b1; 						  @(posedge clk)
		assert(result == 8'b00000000);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000110; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11111111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("LSH of %8b is %8b", 8'b11111111, result);
		assert(result == 8'b11111110);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b10101110)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000110; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b10101110;  @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("LSH of %8b is %8b", 8'b10101110, result);
		assert(result == 8'b01011100);
												reset <= 1'b1; 						  @(posedge clk)
		
		// test operation 111 (>>)
		$display("Testing RSH");
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b00000000)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000111; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b00000000; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("RSH of %8b is %8b", 8'b00000000, result);
												reset <= 1'b1; 						  @(posedge clk)
		assert(result == 8'b00000000);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b11111111)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000111; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b11111111; @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("RSH of %8b is %8b", 8'b11111111, result);
		assert(result == 8'b11111111);
												reset <= 1'b1; 						  @(posedge clk)
										reset <= 1'b0;							  @(posedge clk) // Test !(8'b10101110)
		start <= 1'b1; accept <= 1'b0; 				 sw <= 8'b00000111; @(posedge clk)
		start <= 1'b0; accept <= 1'b1;										  @(posedge clk)
						accept <= 1'b0; 				 sw <= 8'b10101110;  @(posedge clk)
						accept <= 1'b1; 										  @(posedge clk)
						accept <= 1'b0; 										  @(posedge clk)
		$display("RSH of %8b is %8b", 8'b10101110, result);
		assert(result == 8'b11010111);
												reset <= 1'b1; 						  @(posedge clk)
		
	$stop;	
	end

endmodule // calculator_tb