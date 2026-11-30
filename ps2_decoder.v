module ps2_decoder (
    input  wire       clk,
    input  wire       rst,
    input  wire       frame_valid,
    input  wire [7:0] scan_code,

    output reg  [7:0] key_code,
    output reg        key_press,
    output reg        key_release,
    output reg        extended
);

    reg break_pending;
    reg extended_pending;

    always @(posedge clk) begin
        if (rst) begin
            key_code        <= 8'b0;
            key_press       <= 1'b0;
            key_release     <= 1'b0;
            extended        <= 1'b0;
            break_pending   <= 1'b0;
            extended_pending <= 1'b0;
        end else begin
            // Event outputs are one-clock-cycle pulses.
            key_press   <= 1'b0;
            key_release <= 1'b0;
            extended    <= 1'b0;

            if (frame_valid) begin
                // F0 means the next scan code is a key release.
                if (scan_code == 8'hF0) begin
                    break_pending <= 1'b1;
                end
                // E0 marks the next key code as an extended key.
                else if (scan_code == 8'hE0) begin
                    extended_pending <= 1'b1;
                end
                // This is an actual key scan code.
                else begin
                    key_code <= scan_code;
                    extended <= extended_pending;

                    if (break_pending)
                        key_release <= 1'b1;
                    else
                        key_press <= 1'b1;

                    // Prefixes apply to one following key code.
                    break_pending    <= 1'b0;
                    extended_pending <= 1'b0;
                end
            end
        end
    end

endmodule
