module comparator_block(
	input [7:0] accumulator,
	input [7:0] auxiliary_b_register,
	input comparator_enable,
	output reg [15:0] comparator_result,
	output reg zero_flag, comp_flag);
	reg [7:0]w1,w2;

	always@(*)
	begin
		if(!comparator_enable)begin
			comp_flag = 1'b1;
				if(accumulator==auxiliary_b_register)
					begin
						zero_flag = 1'b1;
						w1 = 8'b00000000;
	  	  	end
					else begin
						w1=8'b10000000;
						zero_flag = 1'b0;
					end

			if(accumulator<auxiliary_b_register)
				begin
					w2 = 8'b00000001;
					zero_flag = 1'b0;
				end
				else w2 = w1;

			comparator_result = w2;
		end
		else {comp_flag,zero_flag} = 2'b00;
	end
endmodule
