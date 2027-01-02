`timescale 1ns/1ps

module spi_system_tb;
  reg clk = 0;
  reg rst = 1;
  reg start = 0;
  reg [7:0] master_tx = 0;
  reg [7:0] slave_tx = 0;
  wire [7:0] master_rx, slave_rx;
  wire busy, master_done, slave_done;
  wire sclk, cs_n, mosi, miso;
  
  integer errors = 0;
  
  always #10 clk = ~clk; //50 mhz clock
  
  spi_master #(.CLK_DIV(4)) master (
    .clk(clk), .rst(rst), .start(start), .tx_data(master_tx), .rx_data(master_rx), .busy(busy), .done(master_done), .sclk(sclk), .cs_n(cs_n), .mosi(mosi), .miso(miso)
                                                                                                                          );
    
    spi_slave inst1 (
      .clk(clk), .rst(rst), .tx_data(slave_tx), .rx_data(slave_rx), .done(slave_done), .sclk(sclk), .cs_n(cs_n), .mosi(mosi), .miso(miso)
    );
    
    task swap(input [7:0] from_master, input [7:0] from_slave);
      begin
        @(negedge clk) master_tx = from_master; slave_tx = from_slave;
        repeat (5) @(negedge clk); //this gives the slave mod time to load
        start = 1;
        @(negedge clk) start = 0;
        @(posedge master_done);
        repeat (5) @(negedge clk);
        
        if (slave_rx === from_master && master_rx === from_slave)
          $display("PASS: slave got %h, master got %h", slave_rx, master_rx);
        else begin 
          $display("FAIL: sent %h/%h, slave got %h, master got %h", from_master, from_slave, slave_rx, master_rx);
          errors = errors + 1;
        end
      end
    endtask
    
    initial begin
      $dumpfile("dump.vcd");
      $dumpvars(0, spi_system_tb);

      repeat (5) @(negedge clk);
      rst = 0;
      repeat (5) @(negedge clk);

      swap(8'hA5, 8'h3C);
      swap(8'h00, 8'hFF);
      swap(8'hFF, 8'h00);
      swap(8'h81, 8'h7E);

      repeat (50) @(negedge clk);        // room at the end of the waveform
      $display("Finished with %0d error(s)", errors);
      $finish;
    end

    initial begin
      #100000 $display("FAIL: timeout");
      $finish;
    end
endmodule

    
