module ps2_receiver (
    input  wire       clk,
    input  wire       rst,
    input  wire       ps2_clk,
    input  wire       ps2_data,

    output reg  [7:0] scan_code,
    output reg        frame_valid,
    output reg        frame_error
);

    // Two-stage synchronizers for asynchronous PS/2 signals.
    reg [1:0] clk_sync;
    reg [1:0] data_sync;

    // A falling edge is detected after synchronization.
    wire ps2_falling_edge;
    assign ps2_falling_edge = (clk_sync[1] == 1'b1) &&
                              (clk_sync[0] == 1'b0);

    // Frame bit positions:
    // frame[0]    = start bit
    // frame[8:1]  = 8 data bits, LSB first on the wire
    // frame[9]    = parity bit
    // frame[10]   = stop bit
    reg [10:0] frame;
    reg [3:0] bit_count;

    // Synchronize the asynchronous keyboard signals to clk.
    always @(posedge clk) begin
        if (rst) begin
            clk_sync  <= 2'b11;
            data_sync <= 2'b11;
        end else begin
            clk_sync  <= {clk_sync[0], ps2_clk};
            data_sync <= {data_sync[0], ps2_data};
        end
    end

    // Receive and validate one 11-bit PS/2 frame.
    always @(posedge clk) begin
        if (rst) begin
            frame       <= 11'b0;
            bit_count   <= 4'd0;
            scan_code   <= 8'b0;
            frame_valid <= 1'b0;
            frame_error <= 1'b0;
        end else begin
            // These outputs are pulses, so clear them every cycle.
            frame_valid <= 1'b0;
            frame_error <= 1'b0;

            if (ps2_falling_edge) begin
                frame[bit_count] <= data_sync[1];

                if (bit_count == 4'd10) begin
                    bit_count <= 4'd0;

                    // At this edge, frame[9:0] already contain the
                    // previously received start, data and parity bits.
                    // data_sync[1] is the current stop bit.
                    if ((frame[0] == 1'b0) &&
                        (data_sync[1] == 1'b1) &&
                        ((^frame[9:1]) == 1'b1)) begin
                        scan_code   <= frame[8:1];
                        frame_valid <= 1'b1;
                    end else begin
                        frame_error <= 1'b1;
                    end
                end else begin
                    bit_count <= bit_count + 1'b1;
                end
            end
        end
    end

endmodule
