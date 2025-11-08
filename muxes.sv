module mux_2_1(a, b, s, c);
	input logic a, b, s;
	output logic c;
	
	logic as, bs, ns;
	 
	not (ns, s);
	and (as, a, ns);
	and (bs, b, s);
	
	or(c, as, bs);

endmodule // mux_2_1

module mux_2 #(parameter n) (a, b, s, c);
	input logic [n-1:0] a, b;
	input logic s;
	output logic [n-1:0] c;
	
	genvar i;
	
	generate
		for(i=0; i < n; i++) begin : iter_i
			mux_2_1 mux_i(.a(a[i]), .b(b[i]), .s, .c(c[i]));
		end
	endgenerate
endmodule // mux_2

module mux_4_1(a, b, c, d, s, e);
	input logic a, b, c, d;
	input logic [1:0] s;
	output logic e;
	
	logic sel0, sel1;
	
	mux_2_1 m0 (.a(a), .b(b), .s(s[0]), .c(sel0));
	mux_2_1 m1 (.a(c), .b(d), .s(s[0]), .c(sel1));

	mux_2_1 m2(.a(sel0), .b(sel1), .s(s[1]), .c(e));
endmodule // mux_4_1

module mux_4 #(parameter n) (a, b, c, d, s, e);
	input logic [n-1:0] a, b, c, d;
	input logic [1:0] s;
	output logic [n-1:0] e;
	
	genvar i;
	
	generate
		for(i=0; i < n; i++) begin : iter_i
			mux_4_1 mux_i(.a(a[i]), .b(b[i]), .c(c[i]), .d(d[i]), .s(s), .e(e[i]));
		end
	endgenerate
endmodule // mux_4

module mux_8_1(a, b, c, d, e, f, g, h, s, o);
	input logic a, b, c, d, e, f, g, h;
	input logic [2:0] s;
	output logic o;
	
	logic sel0, sel2;
	
	mux_4_1 m0(.a(a), .b(b), .c(c), .d(d), .s(s[1:0]), .e(sel0));
	mux_4_1 m1(.a(e), .b(f), .c(g), .d(h), .s(s[1:0]), .e(sel1));
	mux_2_1 m2(.a(sel0), .b(sel1), .s(s[2]), .c(o));
endmodule // mux_8_1

module mux_8 #(parameter n) (a, b, c, d, e, f, g, h, s, o);
	input logic [n-1:0] a, b, c, d, e, f, g, h;
	input logic [2:0]s;
	output logic [n-1:0] o;
	
	genvar i;
	
	generate
		for(i=0; i < n; i++) begin : iter_i
			mux_8_1 mux_i(.a(a[i]), .b(b[i]), .c(c[i]), .d(d[i]), .e(e[i]), .f(f[i]), .g(g[i]), .h(h[i]), .s(s), .o(o[i]));
		end
	endgenerate
endmodule // mux_8

module demux_2_1 (a, s, b, c);
	input logic a, s;
	output logic b, c;
	logic ns;
	not (ns, s);
	
	and(b, a, ns);
	and(c, a, s);
endmodule // demux_2_1

module demux_2 #(parameter n) (a, s, b, c);
	input logic [n-1:0] a;
	input logic s;
	output logic [n-1:0] b, c;
	
	genvar i;
	
	generate
		for(i=0; i < n; i++) begin : iter_i
			demux_2_1 demux_i(.a(a[i]), .s, .b(b[i]), .c(c[i]));
		end
	endgenerate
endmodule // demux_2
