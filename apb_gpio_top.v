//module apb_gpio_top
//(
//    input  wire        PCLK,
//    input  wire        PRESETn,

//    input  wire [7:0]  PADDR,
//    input  wire        PSEL,
//    input  wire        PENABLE,
//    input  wire        PWRITE,
//    input  wire [31:0] PWDATA,

//    output wire [31:0] PRDATA,
//    output wire        PREADY,

//    inout   [31:0] xpins,

//    output wire        irq
//);

//wire [31:0] gpio_dir;
//wire [31:0] gpio_dataout;
//wire [31:0] gpio_datain;
//wire [31:0] gpio_int_en;
//wire [31:0] int_status;

//gpio_controller ctrl
//(
//.PCLK(PCLK),
//.PRESETn(PRESETn),
//.PADDR(PADDR),
//.PSEL(PSEL),
//.PENABLE(PENABLE),
//.PWRITE(PWRITE),
//.PWDATA(PWDATA),
//.PRDATA(PRDATA),
//.PREADY(PREADY),

//.gpio_datain(gpio_datain),
//.int_status_in(int_status),

//.gpio_dir(gpio_dir),
//.gpio_dataout(gpio_dataout),
//.gpio_int_en(gpio_int_en)
//);

//gpio_port_interface port
//(
//.PCLK(PCLK),
//.PRESETn(PRESETn),
//.gpio_dir(gpio_dir),
//.gpio_dataout(gpio_dataout),
//.xpins(xpins),
//.gpio_datain(gpio_datain)
//);

//gpio_interrupt intr
//(
//.PCLK(PCLK),
//.PRESETn(PRESETn),
//.gpio_datain(gpio_datain),
//.gpio_int_en(gpio_int_en),
//.int_status(int_status),
//.irq(irq)
//);

//endmodule


module apb_gpio_top
(
    input  wire        PCLK,
    input  wire        PRESETn,

    input  wire [7:0]  PADDR,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [31:0] PWDATA,

    output wire [31:0] PRDATA,
    output wire        PREADY,

    inout  wire [31:0] xpins,

    output wire        irq
);

// Internal interconnect wires
wire [31:0] gpio_dir;
wire [31:0] gpio_dataout;
wire [31:0] gpio_datain;
wire [31:0] gpio_int_en;
wire [31:0] int_status;

///////////////////////////////////////////////////////////////
// GPIO Controller (APB Slave)
///////////////////////////////////////////////////////////////
gpio_controller u_gpio_ctrl
(
    .PCLK         (PCLK),
    .PRESETn      (PRESETn),
    .PADDR        (PADDR),
    .PSEL         (PSEL),
    .PENABLE      (PENABLE),
    .PWRITE       (PWRITE),
    .PWDATA       (PWDATA),
    .PRDATA       (PRDATA),
    .PREADY       (PREADY),

    .gpio_datain  (gpio_datain),
    .int_status_in(int_status),

    .gpio_dir     (gpio_dir),
    .gpio_dataout (gpio_dataout),
    .gpio_int_en  (gpio_int_en)
);

///////////////////////////////////////////////////////////////
// GPIO PAD Interface (I/O Handling)
///////////////////////////////////////////////////////////////
gpio_port_interface u_gpio_port
(
    .PCLK        (PCLK),
    .PRESETn     (PRESETn),
    .gpio_dir    (gpio_dir),
    .gpio_dataout(gpio_dataout),
    .xpins       (xpins),
    .gpio_datain (gpio_datain)
);

///////////////////////////////////////////////////////////////
// GPIO Interrupt Block
///////////////////////////////////////////////////////////////
gpio_interrupt u_gpio_intr
(
    .PCLK        (PCLK),
    .PRESETn     (PRESETn),
    .gpio_datain (gpio_datain),
    .gpio_int_en (gpio_int_en),
    .int_status  (int_status),
    .irq         (irq)
);

endmodule
