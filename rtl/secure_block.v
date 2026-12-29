module secure_block(
		input [7:0]key,
		input [7:0]secure_input,
		input secure_enable,
		output reg secure_done,
		output reg status_flag);

	always@(*)begin
		if(!secure_enable)begin
			secure_done = 1'b1;
				if(key == secure_input)begin
					status_flag = 1'b1;
				end
				else status_flag = 1'b0;
		end
	end
endmodule
