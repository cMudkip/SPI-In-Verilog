module spi_slave (
  input wire clk,
  input wire rst,
  input wire [7:0] tx_data,
  output reg [7:0] rx_data,
  output reg done,
  
  //SPI
  input wire sclk,
  input wire cs_n,
  input wire mosi,
  output wire miso
);
  
  //synchronizer
  
  reg [2:0] sclk_sync;
  reg [1:0] cs_sync;
  reg [1:0] mosi_sync;
  
  always @(posedge clk) begin
    sclk_sync <= {sclk_sync[1:0], sclk};
    cs_sync <= {cs_sync[0], cs_n};
    mosi_sync <= {mosi_sync[0], mosi};
  end
  
  // edge detectors
  wire sclk_rise = (sclk_sync[2:1] == 2'b01); // was 0, now 1
  wire sclk_fall = (sclk_sync[2:1] == 2'b10); // was 1, now 0
  
  //shifting
  reg [2:0] bit_count;
  reg [7:0] tx_shift;
  reg [7:0] rx_shift;
  
  //let go of MISO (high) when not selected
  assign miso = cs_n ? 1'bz : tx_shift[7];
  
  always @(posedge clk) begin
    if (rst) begin
      bit_count <= 0;
      tx_shift <= 0;
      rx_shift <= 0;
      rx_data <= 0;
      done <= 0;
    end else begin
      done <= 0;
      
      if (cs_sync[1]) begin // not selected
        bit_count <= 0;
        tx_shift <= tx_data; // this gets the reply ready
      end else if (sclk_rise) begin //reads a bit
        rx_shift <= {rx_shift[6:0], mosi_sync[1]};
        bit_count <= bit_count + 1; // wraps from 7 to 0
        
        if (bit_count == 7) begin
          rx_data <= {rx_shift[6:0], mosi_sync[1]};
          done <= 1;
        end
      end else if (sclk_fall) begin // set up for next bit
        tx_shift <= {tx_shift[6:0], 1'b0};
      end
    end
  end
endmodule
