module result_block(
		input [12:0] flags,
		input result_block_enable,
		output reg [15:0] result_register);

		always@(*)begin
			if(!result_block_enable)begin
			 result_register[13:1] = flags;
			 result_register[15] = 1'b0;
			 result_register[14] = 1'b0;
			 result_register[0] = 1'b0;
				end
			else result_register = 0;

	end

endmodule
