module result16to1mux(
		input [15:0] 	blockresult_in0,
									blockresult_in1,
									blockresult_in2,
									blockresult_in3,
									blockresult_in4,
									blockresult_in5,
									blockresult_in6,
									blockresult_in7,
									blockresult_in8,
									blockresult_in9,
									blockresult_in10,
									blockresult_in11,
									blockresult_in12,
									blockresult_in13,
									blockresult_in14,
									blockresult_in15,
		input [3:0] opcode,
		output reg [15:0] Result_out);

		always@(*)begin
			case(opcode)
			4'b0000 : Result_out = blockresult_in0;
			4'b0001 : Result_out = blockresult_in1;
			4'b0010 : Result_out = blockresult_in2;
			4'b0011 : Result_out = blockresult_in3;
			4'b0100 : Result_out = blockresult_in4;
			4'b0101 : Result_out = blockresult_in5;
			4'b0110 : Result_out = blockresult_in6;
			4'b0111 : Result_out = blockresult_in7;
			4'b1000 : Result_out = blockresult_in8;
			4'b1001 : Result_out = blockresult_in9;
			4'b1010 : Result_out = blockresult_in10;
			4'b1011 : Result_out = blockresult_in11;
			4'b1100 : Result_out = blockresult_in12;
			4'b1101 : Result_out = blockresult_in13;
			4'b1110 : Result_out = blockresult_in14;
			4'b1111 : Result_out = blockresult_in15;
			endcase
		end

endmodule
