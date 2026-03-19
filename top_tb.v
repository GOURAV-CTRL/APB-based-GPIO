module tb_apb_gpio;

reg PCLK;
reg PRESETn;

reg [7:0] PADDR;
reg PSEL;
reg PENABLE;
reg PWRITE;
reg [31:0] PWDATA;

wire [31:0] PRDATA;
wire PREADY;

wire [31:0] xpins;
wire irq;

reg [31:0] ext_drive = 8'hAA;

assign xpins = (PADDR == 32'h0) ? ext_drive : 32'bz;

apb_gpio_top dut
(
.PCLK(PCLK),
.PRESETn(PRESETn),
.PADDR(PADDR),
.PSEL(PSEL),
.PENABLE(PENABLE),
.PWRITE(PWRITE),
.PWDATA(PWDATA),
.PRDATA(PRDATA),
.PREADY(PREADY),
.xpins(xpins),
.irq(irq)
);

initial
begin
PCLK = 0;
forever #5 PCLK = ~PCLK;
end

task apb_write(input [7:0] addr, input [31:0] data);
begin
@(posedge PCLK);
PADDR = addr;
PWDATA = data;
PWRITE = 1;
PSEL = 1;
PENABLE = 0;

@(posedge PCLK);
PENABLE = 1;

@(posedge PCLK);
PSEL = 0;
PENABLE = 0;
end
endtask

initial
begin

PRESETn = 0;
#20 PRESETn = 1;

apb_write(8'h04,32'h000000FF); // DIR
#20;
apb_write(8'h00,32'h0000000A); // DATAOUT
#20;
apb_write(8'h04,32'h00000000); // DIR
#20;
apb_write(8'h00,32'h000000AA); // DATAOUT

#100 $finish;

end

endmodule