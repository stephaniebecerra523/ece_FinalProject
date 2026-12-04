
module top 
(
    input clk,           // 100 MHz
    input btnC,          // reset
    input [15:0] sw,     // switches
    output [15:0] led,    //LEDs
    output [3:0] an,     //Outputs for 7-segment display
    output [6:0] seg     //Outputs for 7-segment display
);

// Declare signals before they are used
wire mode = sw[0];
wire run = sw[1];
wire load = sw[2];
wire [5:0] load_value = sw[15:10];

wire [5:0] stopwatch_cnt;
wire [5:0] timer_cnt;
wire [5:0] count;

/******** DO NOT MODIFY ********/
wire clk_1Hz;
wire btnC_1Hz;

//If running simulation, output clock frequency is 100MHz, else 1Hz
`ifndef SYNTHESIS
    assign clk_1Hz = clk;
`else
    clk_div #(.INPUT_FREQ(100_000_000), .OUTPUT_FREQ(1)) clk_div_1Hz 
    (.iclk(clk) , .rst(btnC) , .oclk(clk_1Hz));
`endif

// Check stopwatch/timer frequency
initial begin
`ifndef SYNTHESIS
    $display("Stopwatch/Timer Frequency set to 100MHz");
`else
    $display("Stopwatch/Timer Frequency set to 1Hz");
`endif
end

//Seven Segment Display Interface
seven_segment_inf seven_segment_inf_inst (.clk(clk), .rst(btnC), .count(count) , .anode(an), .segs(seg));
/********************************/

/******** UNCOMMENT & UPDATE THIS SECTION ********/
//wire "count" feeds in count value to seven segment display. This should be a 6-bit value
//This will decide if seven segment display shows stopwatch count or timer count
assign count = mode ? timer_cnt : stopwatch_cnt;

/******** UPDATE THIS SECTION ********/
/******* INITIALIZE STOPWATCH AND TIMER MODULE ***********/

//Stopwatch Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules

stopwatch stopwatch_inst (
    .clk(clk_1Hz),
    .rst(btnC),
    .en(run && !mode),
    .state(stopwatch_cnt)
);

//Timer Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules

timer timer_inst (
    .clk(clk_1Hz),
    .rst(btnC),
    .en(run && mode),
    .load(load),
    .load_value(load_value),
    .state(timer_cnt)
);

// LED outputs
assign led[15:10] = timer_cnt;
assign led[9] = 1'b0;
assign led[8:3] = stopwatch_cnt;
assign led[2:0] = 3'b000;

endmodule
