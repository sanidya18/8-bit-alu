module opcode_decoder_B1(
	input [3:0] opcode,
	input init,
	output reg [15:0] data_out);

	always@(*)
	begin
	if(!init)
	begin data_out = 16'b0000000000000001<<opcode;
	end
	else data_out = 16'b0000000000000000;
	data_out[0] = 0;
	data_out[15] = 0;
	end
endmodule
