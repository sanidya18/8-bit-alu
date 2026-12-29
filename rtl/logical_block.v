module logical_block(
	input  [7:0] accumulator,
	input  [7:0] auxiliary_b_register,
	input  [3:0] opcode,
	input  logical_enable,
	output reg [15:0]logical_output,
	output reg and_flag,or_flag,not_flag,nand_flag,
	output reg nor_flag);
	integer i;

	reg [7:0] temp_output;

	always@(*)
	begin
		if(!logical_enable)begin
			case(opcode[2:0])
			3'b101  : begin // AND
						     temp_output[7:0] = accumulator & auxiliary_b_register;
								and_flag = 1;
							  // {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b10000;
								 logical_output = temp_output;
                end

      3'b110  : begin       // OR
						     temp_output[7:0] = accumulator | auxiliary_b_register;
									or_flag = 1;
							  // {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b01000;
									logical_output = temp_output;
								end

      3'b111  : begin       // NOT
						     temp_output[7:0] = ~accumulator;
									not_flag =1;
							  // {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b00100;
									logical_output = temp_output;
								end

      3'b000  : begin       // NAND
						     temp_output[7:0] = (~(accumulator & auxiliary_b_register));
									nand_flag =1;
							  // {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b00010;
									logical_output = temp_output;
								end

      3'b001  : begin       // NOR
						     temp_output[7:0] = (~(accumulator | auxiliary_b_register));
									nor_flag =1;
							  // {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b00001;
								logical_output = temp_output;
								end

			default: begin
							 logical_output = 1'b0;
							// {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b00000;
							 end
			endcase
		end
		else {and_flag,or_flag,not_flag,nand_flag,nor_flag}=5'b00000;
	end
endmodule
