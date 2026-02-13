module top (
    input  wire clk,      // 12 MHz
    input  wire rst_n,    // active-low reset
    output reg  mclk,     // 2 MHz
    output reg  icg,
    output reg  sh
);

    // ---------------- ICG timing ----------------
    // 2 MHz => 0.5us per cycle
    localparam integer ICG_HIGH_CYC = 20;       // 10us
    localparam integer ICG_TOTAL    = 15000;    // 7.5ms total
    localparam integer ICG_LOW_CYC  = ICG_TOTAL - ICG_HIGH_CYC;

    // ---------------- SH timing ----------------
    localparam integer SH_LOW_CYC   = 8;        // 4us
    localparam integer SH_HIGH_CYC  = 32;       // 16us
    localparam integer SH_TOTAL     = SH_LOW_CYC + SH_HIGH_CYC; // 40

    // ---------------- Registers ----------------
    reg [1:0]  div_cnt;      // 12MHz -> 2MHz
    reg [13:0] icg_cnt;      // 0..14999
    reg [5:0]  sh_cnt;       // 0..39

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            div_cnt <= 2'd0;
            mclk    <= 1'b0;

            icg_cnt <= 14'd0;
            icg     <= 1'b0;

            sh_cnt  <= 6'd0;
            sh      <= 1'b0;
        end else begin
            // Divide 12MHz -> 2MHz
            if (div_cnt == 2'd2) begin
                div_cnt <= 2'd0;

                // ******** UPDATE NOW ON MCLK RISING EDGE (0->1) ********
                // If current mclk==0, the next toggle is a RISING edge (0->1)
                if (mclk == 1'b0) begin
                    // ---------------- ICG (on MCLK posedge) ----------------
                    if (icg_cnt < ICG_HIGH_CYC) icg <= 1'b1;
                    else                        icg <= 1'b0;

                    // ---------------- SH (on MCLK posedge) ----------------
                    // 500ns delay rule:
                    // When ICG starts (icg_cnt==0), keep SH HIGH now,
                    // and make SH LOW start at the NEXT MCLK posedge (500ns later).
                    if (icg_cnt == 14'd0) begin
                        sh     <= 1'b1;   // keep HIGH at ICG start edge
                        sh_cnt <= 6'd0;   // next posedge -> LOW begins (since sh_cnt<8)
                    end else begin
                        if (sh_cnt < SH_LOW_CYC) sh <= 1'b0;
                        else                     sh <= 1'b1;

                        if (sh_cnt == SH_TOTAL-1) sh_cnt <= 6'd0;
                        else                      sh_cnt <= sh_cnt + 6'd1;
                    end

                    // ICG counter update
                    if (icg_cnt == ICG_TOTAL-1) icg_cnt <= 14'd0;
                    else                        icg_cnt <= icg_cnt + 14'd1;
                end

                // Toggle MCLK
                mclk <= ~mclk;

            end else begin
                div_cnt <= div_cnt + 2'd1;
            end
        end
    end

endmodule
