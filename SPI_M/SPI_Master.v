module spi_master #(parameter CLK_DIV = 4) (
  //System
  input wire clk,
  input wire rst,
  
  input wire start,
  input wire [7:0] tx_data,
  output reg [7:0] rx_data,
  output reg busy, 
  output reg done,
  
  //SPI Side
  output reg sclk, // SPI clock
  output reg cs_n, // chip select (0 means selected)
  output wire mosi, // data out
  input wire miso // data in
);
  
  // counter wide enough to hold values up to CLK_DIV
  reg [$clog2(CLK_DIV+1)-1:0] clk_count;
  
  // tick is 1 for one clk cycle, every CLK_DIV cycle
  wire tick = busy && (clk_count == CLK_DIV - 1);
  
  always @(posedge clk) begin
    
    if (rst || !busy || tick)
      
      clk_count <= 0; // starts count back to 0 again
    
    else
      
      clk_count <= clk_count + 1; // keeps counting else
  end
  
  reg [2:0] bit_count; // 0 to 7
  
  always @(posedge clk) begin
    
    if (rst) begin
      
      busy <= 0;
      done <= 0;
      sclk <= 0; // mode 0: clock should rest at low
      cs_n <= 1;
      bit_count <= 0;
      
    end else begin
      
      done <= 0; // normally 0, so it only pulses
      
      if (!busy) begin // IDLE
        
        if (start) begin
          
          busy <= 1;
          cs_n <= 0; // selects cs_n
          bit_count <= 0;
          
        end
        
      end else if (tick) begin // TRANSFER
        
        sclk <= ~sclk; // flip the SPI clock
        
        if (sclk) begin
          
          if (bit_count == 7) begin
            
            busy <= 0;
            done <= 1;
            cs_n <= 1; //releases cs_n
            
          end else begin
            
            bit_count <= bit_count + 1;
            
          end
        end
      end
    end
  end
  
  reg [7:0] tx_shift; //bits to be sent
  reg [7:0] rx_shift; //bits received
  
  // MOSI should always be leftmost bit of the send reg
  assign mosi = tx_shift[7];
  
  always @(posedge clk) begin
    
    if (rst) begin
      
      tx_shift <= 0;
      rx_shift <= 0;
      rx_data <= 0;
      
    end else if (!busy) begin
      
      if (start)
        
        tx_shift <= tx_data; //gram the byte to send
      
    end else if (tick) begin
      
      if (!sclk) begin
        
        // Rising edge - shift in oen bit from MISO
        rx_shift <= {rx_shift[6:0], miso};
        
      end else begin
        
        // Falling edge - move the next bit up to MOSI
        tx_shift <= {tx_shift[6:0], 1'b0};
        
        if (bit_count == 7)
          
          rx_data <= rx_shift; //full byte now received
        
      end
    end
  end
endmodule
