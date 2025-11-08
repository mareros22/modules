module D_FF(clk, reset, enable, d, q);
	input logic clk, reset, enable, d;
	output logic q;
	always_ff @(posedge clk) begin
		if (reset) begin
			q <= 1'b0;
		end else begin
			q <= enable ? d : q;
		end
	end
endmodule // D_FF

module register #(parameter n = 8) (clk, reset, enable, d, q);
	input logic clk, reset, enable;
	input logic [n-1:0] d;
	output logic [n-1:0] q;
	
	genvar i;
	generate
		for (i = 0; i < n; i++) begin : iter_i
				D_FF ff_i(.clk, .reset, .enable, .d(d[i]), .q(q[i]));
		end
	endgenerate
endmodule // register

module memory_unit_2port #(parameter dw = 8, parameter aw = 4) (clk, wr_en, rd_addr, wr_addr, wr_data, rd_data);
	input logic clk, wr_en;
	input logic [aw-1:0] rd_addr, wr_addr;
	input logic [dw-1:0] wr_data;
	output logic [dw-1:0] rd_data;
	
	logic [2**aw -1 : 0] mem [dw-1:0];
	
	always_ff @(posedge clk)begin
		if(wr_en) begin
			mem[wr_addr] <= wr_data;
		end
		rd_data <= mem[rd_addr]; // output previous data in case of reading and writing to same address
	end

endmodule //memory_unit_2port 

