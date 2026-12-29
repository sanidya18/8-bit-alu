module arithematic_block(
	input      [7:0] accumulator,
	input      [7:0] auxiliary_b_register,
	input      arithematic_enable,
	input      [3:0]opcode,
	output reg [15:0] arithematic_output,
	output reg add_flag,sub_flag,mul_flag,twocomp_flag,  // respective operation flags to be turned on after execution of operation
	output reg carry);
	 reg [7:0] add_output;
	 reg [7:0] sub_output;

// representation of signed numbers not possible

always@(*)
	begin
		{twocomp_flag,add_flag,sub_flag,mul_flag,carry} = 5'b0; // cleared first, so no flag is left over from the last operation
		if(!arithematic_enable)begin // active low enable
			case(opcode[1:0])
			2'b00  : begin
   							{arithematic_output[15:0]} = (accumulator + ((~auxiliary_b_register) + 1'b1)); // 2's complement addition - no carry
			          twocomp_flag=1'b1;
						   end

			2'b10  : begin
								arithematic_output[15:0] = (accumulator - auxiliary_b_register); // sub - borrow
								sub_flag = 1'b1;
								carry = arithematic_output[8]; // borrow, set when accumulator < auxiliary_b_register
							 end

			2'b01  : begin
									{arithematic_output[15:0]} = (accumulator + auxiliary_b_register);// addition - carry on 9th bit
								  add_flag = 1'b1;
									  carry = arithematic_output[8];

							 end

			2'b11  : begin
								arithematic_output = (accumulator*auxiliary_b_register); // multiplication -no carry
								mul_flag = 1'b1;
							 end

			endcase
		end
	end
endmodule
