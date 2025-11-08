module full_adder_1(a, b, cin, s, cout);
	input logic a, b, cin;
	output logic s, cout;
	
	logic xab, xabc, ab, abc;
	
	xor (xab, a, b);
	xor (xabc, xab, cin);
	and(ab, a, b);
	and(abc, xab, c);
	or(cout, ab, abc);
	
endmodule // full_adder_1

module full_adder #(n = 8)(a, b, cin, s, cout);
	input logic [n-1:0] a, b;
	input logic cin;
	output logic [n-1:0] s;
	output logic cout;
	
	logic [n-1:0] carries;
	genvar i;
	full_adder_1 adder_0(.a(a[0]), .b(b[0]), .cin(cin), .s(s[0]), .cout(carries[0]));
	generate
		for(i=1; i < n; i++) begin : iter_i
			full_adder_1 adder_i(.a(a[i]), .b(b[i]), .cin(carries[n-1]), .s(s[i]), .cout(carries[n]));
		end
	endgenerate
	assign cout = carries[n-1];
endmodule // full_adder 

module full_adder_subtracter #(n=8)(a, b, op, s, cout);
	// perform addition with op=0, subtraction with op=1
	input logic [n-1:0] a, b;
	input logic op;
	output logic [n-1:0] s;
	output logic cout;
	
	logic [n-1:0] xb;
	
	xor(xb, b, op);
	
	full_adder #(.n(n)) adder (.a(a), .b(xb), .cin(op), .s(s), .cout(cout));
endmodule // full_adder_subtracter

module alu #(n=8)(a, b, op, s);
	/*op codes:
		000 : a
		001 : b
		010 : !a
		011 : !b
		100 : a&b
		101 : a|b
		110 : a+b
		111 : a-b
	*/
	input logic [n-1:0] a, b;
	input logic [2:0] op;
	output logic [n-1:0] s;
	logic na, nb, and_, or_, fa;
	logic co;
	
	not (na, a);
	not (nb, b);
	
	and (and_,a, b);
	or (or_, a, b);
	full_adder #(.n(n)) add (.a(a), .b(b), .cin(op[0]), .s(fa), .cout(co));
	
	mux_8 #(.n(8)) mux (.a(a), .b(b), .c(na), .d(nb), .e(and_), .f(or_), .g(fa), .h(fa), .s(op), .o(s));
	
endmodule // alu