`timescale 1us/1ns

module PWM(
    input           i_CLK,
    input           i_RESETB,
    input   [7:0]   i_T0HR,
    input   [7:0]   i_T0LR,

    output          o_PWM
);

wire        PRE_CLK;  
reg [8:0]   CNT8;
reg         PWM;
reg         IRQH;
reg         IRQL;
assign      o_PWM = PWM;

wire        PWM_SET;
wire        PWM_CLEAR;

assign PWM_SET      = i_RESETB & IRQH;
assign PWM_CLEAR    = ~i_RESETB | IRQL;

// CNT8에 대한 정보
//always @ (negedge i_RESETB or posedge PRE_CLK)
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        CNT8 <= 0;  // 0으로 클리어
    else if(i_T0HR == CNT8)
        CNT8 <= 0;
    else if(i_T0LR == CNT8)
        CNT8 <= CNT8+1;
    else
        CNT8 <= CNT8 + 1;
    
// IRQH에 대한 정보
//always @ (negedge i_RESETB or posedge PRE_CLK)
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        IRQH <= 0;
    else if(i_T0HR == CNT8)
        IRQH <= 1;
    else 
        IRQH <= 0;

// IRQL에 대한 정보
//always @ (negedge i_RESETB or posedge PRE_CLK)
always @ (negedge i_RESETB or posedge i_CLK)
    if(~i_RESETB)
        IRQL <= 0;
    else if(i_T0LR == CNT8)
        IRQL <= 1;
    else
        IRQL <= 0;

always @ (posedge PWM_SET or posedge PWM_CLEAR)
    if(PWM_SET)
        PWM <= 1;
    else if(PWM_CLEAR)
        PWM <= 0;

endmodule

 
