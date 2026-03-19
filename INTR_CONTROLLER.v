module gpio_interrupt
(
    input  wire        PCLK,
    input  wire        PRESETn,

    input  wire [31:0] gpio_datain,
    input  wire [31:0] gpio_int_en,

    output reg  [31:0] int_status,
    output wire        irq
);

reg [31:0] datain_d;

always @(posedge PCLK or negedge PRESETn)
if(!PRESETn)
    datain_d <= 0;
else
    datain_d <= gpio_datain;

always @(posedge PCLK or negedge PRESETn)
begin
    if(!PRESETn)
        int_status <= 0;
    else
        int_status <= gpio_int_en & (~datain_d & gpio_datain);
end

assign irq = |int_status;

endmodule