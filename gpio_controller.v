//module gpio_controller
//(
//    input  wire        PCLK,
//    input  wire        PRESETn,

//    input  wire [7:0]  PADDR,
//    input  wire        PSEL,
//    input  wire        PENABLE,
//    input  wire        PWRITE,
//    input  wire [31:0] PWDATA,

//    output reg  [31:0] PRDATA,
//    output wire        PREADY,

//    input  wire [31:0] gpio_datain,
//    input  wire [31:0] int_status_in,

//    output reg  [31:0] gpio_dir,
//    output reg  [31:0] gpio_dataout,
//    output reg  [31:0] gpio_int_en
//);

//assign PREADY = 1'b1;

//localparam ADDR_DATAOUT   = 8'h00;
//localparam ADDR_DIR       = 8'h04;
//localparam ADDR_DATAIN    = 8'h08;
//localparam ADDR_INT_EN    = 8'h0C;
//localparam ADDR_INT_STAT  = 8'h10;

//parameter IDLE=2'b00;
//parameter  SETUP = 2'b01;
//parameter ACCESS = 2'b10;


//reg[1:0] state,next;

//always @(posedge PCLK or negedge PRESETn)
//if(!PRESETn)
//    state <= IDLE;
//else
//    state <= next;

//always @(*)
//begin
//    case(state)

//    IDLE:
//        if(PSEL) next = SETUP;
//        else     next = IDLE;

//    SETUP:
//        if(PENABLE) next = ACCESS;
//        else        next = SETUP;

//    ACCESS:
//        next = IDLE;

//    default:
//        next = IDLE;

//    endcase
//end

//always @(posedge PCLK or negedge PRESETn)
//begin
//    if(!PRESETn)
//    begin
//        gpio_dir     <= 0;
//        gpio_dataout <= 0;
//        gpio_int_en  <= 0;
//    end
//    else if(state==ACCESS && PWRITE)
//    begin
//        case(PADDR)

//        ADDR_DATAOUT:
//            gpio_dataout <= PWDATA;

//        ADDR_DIR:
//            gpio_dir <= PWDATA;

//        ADDR_INT_EN:
//            gpio_int_en <= PWDATA;

//        endcase
//    end
//end

//always @(*)
//begin
//    case(PADDR)

//    ADDR_DATAOUT:
//        PRDATA = gpio_dataout;

//    ADDR_DIR:
//        PRDATA = gpio_dir;

//    ADDR_DATAIN:
//        PRDATA = gpio_datain;

//    ADDR_INT_EN:
//        PRDATA = gpio_int_en;

//    ADDR_INT_STAT:
//        PRDATA = int_status_in;

//    default:
//        PRDATA = 32'h0;

//    endcase
//end

//endmodule



module gpio_controller
(
    input  wire        PCLK,
    input  wire        PRESETn,

    input  wire [7:0]  PADDR,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [31:0] PWDATA,

    output reg  [31:0] PRDATA,
    output        PREADY,

    input  wire [31:0] gpio_datain,
    input  wire [31:0] int_status_in,

    output wire [31:0] gpio_dir,
    output wire [31:0] gpio_dataout,
    output wire [31:0] gpio_int_en
);

// Internal registers
reg [31:0] gpio_dir_reg;
reg [31:0] gpio_dataout_reg;
reg [31:0] gpio_int_en_reg;

// Output assignments
assign gpio_dir     = gpio_dir_reg;
assign gpio_dataout = gpio_dataout_reg;
assign gpio_int_en  = gpio_int_en_reg;

assign PREADY = 1'b1;

localparam ADDR_DATAOUT   = 8'h00; //this address for driving gpio pins
localparam ADDR_DIR       = 8'h04; // this for deciding the direction 
localparam ADDR_DATAIN    = 8'h08; //reading from gpio pins
localparam ADDR_INT_EN    = 8'h0C;
localparam ADDR_INT_STAT  = 8'h10;

parameter IDLE=2'b00;
parameter SETUP=2'b01;
parameter ACCESS=2'b10;

reg [1:0] state, next;

// FSM - State Update
always @(posedge PCLK or negedge PRESETn)
if(!PRESETn)
    state <= IDLE;
else
    state <= next;

// FSM - Next State Logic
always @(*)
begin
    case(state)

    IDLE:
        if(PSEL) next = SETUP;
        else     next = IDLE;

    SETUP:
        if(PENABLE) next = ACCESS;
        else        next = SETUP;

    ACCESS:
        next = IDLE;

    default:
        next = IDLE;

    endcase
end

// Write Logic
always @(posedge PCLK or negedge PRESETn)
begin
    if(!PRESETn)
    begin
        gpio_dir_reg     <= 0;
        gpio_dataout_reg <= 0;
        gpio_int_en_reg  <= 0;
    end
    else if(state==ACCESS && PWRITE)
    begin
        case(PADDR)

        ADDR_DATAOUT:
            gpio_dataout_reg <= PWDATA;

        ADDR_DIR:
            gpio_dir_reg <= PWDATA;

        ADDR_INT_EN:
            gpio_int_en_reg <= PWDATA;

        endcase
    end
end

// Read Logic
always @(*)
begin
    case(PADDR)

    ADDR_DATAOUT:
        PRDATA = gpio_dataout_reg;// if i want to know the content of the register

    ADDR_DIR:
        PRDATA = gpio_dir_reg;//to know the content of my direction register

    ADDR_DATAIN:
        PRDATA = gpio_datain;

    ADDR_INT_EN:
        PRDATA = gpio_int_en_reg;

    ADDR_INT_STAT:
        PRDATA = int_status_in;

    default:
        PRDATA = 32'h0;

    endcase
end

endmodule