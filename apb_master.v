module apb_master (
	input wire presetn,
	input wire pclk,
	input wire transfer,
	input wire read,
	input wire write,
	input wire [8:0] apb_write_paddr,
	input wire [7:0] apb_write_data,
	input wire [8:0] apb_read_paddr,
	input wire pready,
	input wire pslverr,
	input wire [7:0] prdata,

	output reg psel1,
	output reg psel2,
	output reg penable,
	output reg pwrite,
	output reg [8:0] paddr,
	output reg [7:0] pwdata,
	output reg [7:0] apb_read_data_out
);

	parameter IDLE = 2'b00;
	parameter SETUP = 2'b01;
	parameter ENABLE = 2'b10;

	reg [1:0] state;
	reg [1:0] next_state;

	reg psel1_reg;
	reg psel2_reg;
	reg pwrite_reg;
	reg [8:0] paddr_reg;
	reg [7:0] pwdata_reg;
	reg read_reg;
	reg transfer_reg;

	always @(posedge pclk or negedge presetn) begin
		if (!presetn) begin
			state <= IDLE;
			psel1_reg <= 0;
			psel2_reg <= 0;
			pwrite_reg <= 0;
			paddr_reg <= 9'b0;
			pwdata_reg <= 8'b0;
			read_reg <= 0;
			transfer_reg <= 0;
			apb_read_data_out <= 8'b0;
		end else begin
			state <= next_state;
			transfer_reg <= transfer;

			if (state == SETUP) begin
				if (read && !write) begin
					paddr_reg <= apb_read_paddr;
					psel1_reg <= (apb_read_paddr[8] == 0);
					psel2_reg <= (apb_read_paddr[8] == 1);
					pwrite_reg <= 0;
					read_reg <= 1;
					pwdata_reg <= 8'b0;
				end else if (write && !read) begin
					paddr_reg <= apb_write_paddr;
					psel1_reg <= (apb_write_paddr[8] == 0);
					psel2_reg <= (apb_write_paddr[8] == 1);
					pwrite_reg <= 1;
					pwdata_reg <= apb_write_data;
					read_reg <= 0;
				end else begin
					psel1_reg <= 0;
					psel2_reg <= 0;
					pwrite_reg <= 0;
					paddr_reg <= 9'b0;
					pwdata_reg <= 8'b0;
					read_reg <= 0;
				end
			end

			if ((state == ENABLE) && pready) begin
				if (!transfer) begin
					psel1_reg <= 0;
					psel2_reg <= 0;
				end
			end

			if (state == ENABLE && pready && read_reg) begin
				apb_read_data_out <= prdata;
			end
		end
	end

	always @(*) begin
		case (state)
			IDLE: begin
				if (transfer)
					next_state = SETUP;
				else
					next_state = IDLE;
			end

			SETUP: begin
				next_state = ENABLE;
			end

			ENABLE: begin
				if (pready)
					next_state = (transfer) ? SETUP : IDLE;
				else
					next_state = ENABLE;
			end

			default: next_state = IDLE;
		endcase
	end

	always @(*) begin
		psel1 = 0;
		psel2 = 0;
		penable = 0;
		pwrite = 0;
		paddr = 9'b0;
		pwdata = 8'b0;

		case (state)
			IDLE: begin
			end

			SETUP: begin
				penable = 0;

				if (read && !write) begin
					paddr = apb_read_paddr;
					psel1 = (apb_read_paddr[8] == 0);
					psel2 = (apb_read_paddr[8] == 1);
					pwrite = 0;
					pwdata = 8'b0;
				end else if (write && !read) begin
					paddr = apb_write_paddr;
					psel1 = (apb_write_paddr[8] == 0);
					psel2 = (apb_write_paddr[8] == 1);
					pwrite = 1;
					pwdata = apb_write_data;
				end else begin
					psel1 = 0;
					psel2 = 0;
					pwrite = 0;
					paddr = 9'b0;
					pwdata = 8'b0;
				end
			end

			ENABLE: begin
				penable = 1;
				psel1 = psel1_reg;
				psel2 = psel2_reg;
				pwrite = pwrite_reg;
				paddr = paddr_reg;
				pwdata = pwdata_reg;
			end
		endcase
	end

endmodule
