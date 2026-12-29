module configuration_block(
	input [7:0] dip_switches,
	input [2:0] config_code,
	input config_enable,
	output reg [7:0] config_result,
	output reg config_done);

	reg [7:0]temp_reg; // temporary register to store values to concatinate

	always@(*)begin
		temp_reg = dip_switches;
	 if(!config_enable)begin
		config_done = 1'b1;

			case(config_code) // 8:1 mux

				3'b001 : begin
								 config_result[7:0] = {temp_reg[2],temp_reg[2],temp_reg[0],temp_reg[1],temp_reg[4],temp_reg[4],temp_reg[0],temp_reg[3]};
								 end

				3'b010 : begin
								 config_result[7:0] = {temp_reg[2],temp_reg[3],temp_reg[4],temp_reg[7],temp_reg[5],temp_reg[1],temp_reg[6],temp_reg[0]};
								 end

				3'b011 : begin
								 config_result[7:0] = {temp_reg[7],temp_reg[5],temp_reg[4],temp_reg[2],temp_reg[3],temp_reg[1],temp_reg[2],temp_reg[0]};
								 end

				3'b100 : begin
								 config_result[7:0] = {temp_reg[1],temp_reg[1],temp_reg[2],temp_reg[2],temp_reg[4],temp_reg[4],temp_reg[6],temp_reg[6]};
								 end

				3'b101 : begin
								 config_result[7:0] = {temp_reg[4],temp_reg[0],temp_reg[5],temp_reg[0],temp_reg[6],temp_reg[0],temp_reg[7],temp_reg[0]};
								 end

				default : begin
								 	config_result[7:0] = temp_reg;
								  end
				endcase
		end
		else config_done = 1'b0;
	end
endmodule
