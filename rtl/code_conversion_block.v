module code_conversion_block(
	input [7:0] cc_input,
	input cc_enable,
	output reg [4:0]cc_result,
	output reg cc_done);

	always@(*)begin
		if(!cc_enable)begin
			 cc_done = 1'b1;
			 	case(cc_input[7:4])

					4'b0001: begin //binary to bcd -optimized
								 cc_result = (cc_input[3:0] > 9)?{4'd1,cc_input[3:0] - 4'd10}:{4'd0,cc_input[3:0]};
								 end

				4'b0010: begin
									cc_result = cc_input[3:0] ^ (cc_input[3:0] >> 1);
									end

				4'b0011: begin //binary to xs-3
									cc_result = cc_input[3:0] + 4'b0011;
								 end

				4'b0100: begin//binary to xs-5
									cc_result = cc_input[3:0] + 4'b0101;
								end

				default: cc_result = 5'b00000;

				endcase
			end
	end
endmodule
