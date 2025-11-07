module fifo #(parameter dw=8, aw=4) (clk, reset, rd, wr, empty, full, w_data, r_data);

	input logic clk, reset, rd, wr;
	output logic empty, full;
	input logic [dw-1:0] w_data;
	output logic [dw-1:0] r_data;
	
	logic [aw-1:0] w_addr, r_addr;
	logic w_en;
	
	assign w_en = wr & (~full | rd);
	
	fifo_ctrl #(aw) control (.*);
	fifo_reg #(dw, aw) registers (.*);
endmodule // fifo

module fifo_ctrl #(parameter aw=4) (clk, reset, rd, wr, empty, full, w_addr, r_addr)
	input logic clk, reset, rd, wr;
	output logic empty, full;
	output logic [aw-1:0] w_addr, r_addr;
	
	logic [aw-1:0] r_addr_next, wr_addr_next;
	logic empty_next, full_next;
	
	always_comb begin
		r_addr_next <= r_addr;
		wr_addr_next <= w_addr;
		full_next <= full;
		empty_next <= empty;
		case ({rd, wr})
			2'b11 : begin
					r_addr_next <= r_addr + 1'b1;
					w_addr_next <= w_addr + 1'b1;
				end
			2'b10 : begin
					if (~empty) begin
						r_addr_next <= r_addr + 1'b1;
						empty <= (r_addr + 1'b1 == w_addr);
						full <= 1'b0;
					end
				end
			2'b01 : begin
					if (~full) begin
						w_addr_next <= w_addr + 1'b1;
						full <= (w_addr + 1'b1 == r_addr);
						empty <= 1'b0;
					
					end
				end
		endcase
	end // always_comb
	
	always_ff @(posedge clk) begin // synchronized updates
		if (reset) begin
			w_addr <= 0;
			r_addr <= 0;
			empty <= 1;
			full <= 0;
		end else begin
			w_addr <= w_addr_next;
			r_addr <= r_addr_next;
			empty <= empty_next;
			full <= full_next;
		end
	end
endmodule // fifo_ctrl

module fifo_reg #(parameter aw = 4, parameter dw = 8) (clk, w_data, w_en, w_addr, r_addr, r_data);
	input logic clk, w_en;
	input logic [dw-1:0] w_data;
	input logic [aw-1:0] w_addr, r_addr;
	output logic [dw-1:0] r_data;
	
	logic [dw-1:0] array [0:2**aw-1];
	
	always_ff @(posedge clk) begin
		r_data <= array[r_addr];
		if (w_en) begin
			array[w_addr] <= w_data;
		end
	end

endmodule // fifo_reg