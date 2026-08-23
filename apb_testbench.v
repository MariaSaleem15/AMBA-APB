`include "apb_top.v"
`timescale 1ns / 1ps

module apb_testbench;
	reg pclk;
	reg presetn;
	reg transfer, read, write;
	reg [8:0] apb_write_paddr;
	reg [7:0] apb_write_data;
	reg [8:0] apb_read_paddr;
	wire pslverr;
	wire [7:0] apb_read_data_out;

	initial begin
		pclk = 0;
		forever #5 pclk = ~pclk;
	end
	apb_top dut (
		.pclk(pclk),
		.presetn(presetn),
		.transfer(transfer),
		.read(read),
		.write(write),
		.apb_write_paddr(apb_write_paddr),
		.apb_write_data(apb_write_data),
		.apb_read_paddr(apb_read_paddr),
		.pslverr(pslverr),
		.apb_read_data_out(apb_read_data_out)
	);
	task reset_and_init;
		begin
			presetn = 0;
			transfer = 0;
			read = 0;
			write = 0;
			apb_write_paddr = 9'b0;
			apb_write_data = 8'b0;
			apb_read_paddr = 9'b0;
			#20;
			presetn = 1;
			#10;
		end
	endtask
	initial begin
		$display("APB System Testbench Start");
		reset_and_init;
		
		$display("APB System Testbench Complete");
		$finish;
	end
endmodule


