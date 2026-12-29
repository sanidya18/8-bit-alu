module top_module(
	input signed [7:0] accumulator,
	input signed [7:0] auxiliary_b_register,
	input [3:0] opcode,
	input [7:0] dip_switches,
	input [2:0] configuration_code,
	input [7:0] key,
	input init,
	output signed [15:0] Result,
	output  cc_done_flag,
	output  status_flag,
	output  zero_flag,
	output  carry);

	wire [7:0] cc_input;  //code conversion input (selects either DIP SWITTCH or Config Result
	wire [7:0] secure_input;

	wire [15:0] sum;             //arithmatic block result - to be fed to mux
	wire [15:0] logical_result;  //logical block result - to be fed to mux
  wire [15:0] comparator_result; // comparator_result - to be fed to mux
	wire [7:0] config_result; // configuration result - to be fed to mux
	wire [15:0] result_register; // to be fed to mux

	reg  [7:0] config_result_reg;

	wire [4:0] cc_result;         // code-conversion result - to be fed to mux

	wire [15:0]d_out;         // decoder outputs intermediate
	wire arithematic_enable;  // en arithematic
	wire logical_enable;      // en logical
	wire comparator_enable;   // en comparator
	wire config_enable;       // en config
	wire cc_enable;           //code conversion enable
	wire secure_enable;       // secure enable
	wire result_block_enable; // result reg enable

	wire add_flag,sub_flag,mul_flag,twocomp_flag;        //flag regs for arithematic block
	reg add_flag_reg,sub_flag_reg,mul_flag_reg,twocomp_flag_reg;

  wire and_flag,or_flag,not_flag,nand_flag,nor_flag;  //flag regs for logical block
	reg and_flag_reg,or_flag_reg,not_flag_reg,nand_flag_reg,nor_flag_reg;

	reg cc_done_flag_reg;

	wire comp_flag;                                     // flags for comparator block
  reg comp_flag_reg;

	wire config_done;																		// flag for configuration block
	reg config_done_reg	;	                              // temp reg

	wire secure_done;                                   // flag reg for secure block

	reg [12:0] flags;                                    //overall flag reg

//--------------OPCODE DECODER INSTANTIATION - 	BLOCK 1 ------------

	opcode_decoder_B1 OPDECODER(
					.opcode(opcode),
					.init(init),
					.data_out(d_out));

	assign arithematic_enable = (~(d_out[1]|d_out[2]|d_out[3]|d_out[4]));
	assign logical_enable 	= (~(d_out[5]|d_out[6]|d_out[7]|d_out[8]|d_out[9]));
	assign comparator_enable = (~d_out[12]);
	assign config_enable = (~d_out[11]);
	assign cc_enable = ((~d_out[13]));
	assign secure_enable = ((~d_out[10]));
	assign result_block_enable = (~(d_out[14]));

	//-------------ARITHEMATIC BLOCK INSTANTIATION - BLOCK 2-----------

	arithematic_block ARITHEMATIC(
					.arithematic_output(sum),                           // arithematic block outputs
					.add_flag(add_flag),
					.sub_flag(sub_flag),
					.mul_flag(mul_flag),
					.twocomp_flag(twocomp_flag),
					.carry(carry),
					.accumulator(accumulator),                          // arithematic block inputs
					.auxiliary_b_register(auxiliary_b_register),
					.arithematic_enable(arithematic_enable),
					.opcode(opcode));

 //------------------------------------------------------------------------

 //-------------- LOGICAL BLOCK INSTANTIATION - BLOCK 3---------------

 	logical_block LOGICAL(
				.accumulator(accumulator),                            // logical block inputs
				.auxiliary_b_register(auxiliary_b_register),
				.logical_enable(logical_enable),
				.opcode(opcode),
				.or_flag(or_flag),                                   // logical block outputs
				.and_flag(and_flag),
				.not_flag(not_flag),
				.nand_flag(nand_flag),
				.nor_flag(nor_flag),
				.logical_output(logical_result));
//---------------------------------------------------------------

  // --------- 8 BIT COMPARATOR INSTANTIATION - BLOCK 4---------------

	comparator_block COMPARATOR(
		.accumulator(accumulator),
		.auxiliary_b_register(auxiliary_b_register),
		.comparator_enable(comparator_enable),
		.zero_flag(zero_flag),
		.comp_flag(comp_flag),
		.comparator_result(comparator_result));

//-------------CONFIGURATION BLOCK - BLOCK 7--------------------

		configuration_block CONFIGURATION(
				.dip_switches(dip_switches),
				.config_code(configuration_code),
				.config_enable(config_enable),
				.config_result(config_result),
				.config_done(config_done));

//-------------------------------------------------------------
		always@(*)begin
		config_result_reg = config_result;
		config_done_reg = config_done;
		end

		assign cc_input = (config_done_reg)?(config_result_reg):(dip_switches); // assigning input for code conversion || 1st nibble - select code, 2nd nibble - value

	//always@(*)begin
	//	if(config_done_reg)begin

//---------CODE CONVERSION - BLOCK 5----------------------------

	 	code_conversion_block CODE_CONVERSION(
			.cc_input(cc_input),
			.cc_enable(cc_enable),
			.cc_result(cc_result),
			.cc_done(cc_done_flag));

	always@(*)begin
	 cc_done_flag_reg = cc_done_flag;
	end

//-------------------------------------------------------------

		assign secure_input = (config_done_reg)?(config_result_reg):(dip_switches); // assigning input for secure block

//-----------SECURE BLOCK - BLOCK 6 ---------------------------

		secure_block SECURE(
			.key(key),
			.secure_input(secure_input),
			.secure_enable(secure_enable),
			.secure_done(secure_done),
			.status_flag(status_flag));
//-------------------------------------------------------------------

	always@(*)begin
	flags = ({cc_done_flag,comp_flag,config_done,secure_done,nor_flag,nand_flag,not_flag,or_flag,and_flag,twocomp_flag,mul_flag,sub_flag,add_flag});
	end

//--------------RESULT REG-------------------------------------------

	result_block RESULT_REG(
		.flags(flags),
		.result_block_enable(result_block_enable),
		.result_register(result_register));

//result16to1mux

 result16to1mux RESULT(
				.blockresult_in0(16'b0),
				.blockresult_in1(sum),
				.blockresult_in2(sum),
				.blockresult_in3(sum),
				.blockresult_in4(sum),
				.blockresult_in5(logical_result),
				.blockresult_in6(logical_result),
				.blockresult_in7(logical_result),
				.blockresult_in8(logical_result),
				.blockresult_in9(logical_result),
				.blockresult_in10(16'b0),
				.blockresult_in11({8'b0,config_result}),//{8'b0,config_result}),
				.blockresult_in12(comparator_result),//{8'b0,comp_result}),
				.blockresult_in13({11'b0,cc_result}),//5cc_result),
				//.blockresult_in14({1'b0,1'b0,cc_done_flag_reg,comp_flag_reg,config_done_reg,secure_done,nor_flag_reg,nand_flag_reg,not_flag_reg,or_flag_reg,and_flag_reg,twocomp_flag_reg,mul_flag_reg,sub_flag_reg,add_flag_reg,1'b0}),//result_reg),
				.blockresult_in14(result_register),
				.blockresult_in15(16'b0),
				.opcode(opcode),
				.Result_out(Result));

endmodule
