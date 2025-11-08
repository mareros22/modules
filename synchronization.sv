module pulse_gen_synch(clk, d, q) begin
	input logic clk, d;
	output logic q;
	logic mid;
	initial mid = 0;
	always_ff @(posedge clk) begin
		mid <= mid ? 1'b0 : d;
		q <= mid;
	end

endmodule // pulse_gen_synch

module synch(clk, d, q)
	input logic clk, d;
	output logic q;
	logic mid;
	
	always_ff @(posedge clk) begin
		mid <= d;
		q <= mid;
	end

endmodule // synch

module pulse_generator (clk, d, q)
	input logic clk, d;
	output logic q;
	
	always_ff @(posedge clk) begin
		q <= q ? 1'b0 : d;
	end

module // pulse_generator