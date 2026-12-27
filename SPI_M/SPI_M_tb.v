`timescale 1ns/1ps

module spi_master_tb;
  
  reg clk = 0;
  reg rst = 1;
  reg start = 0;
  reg [7:0] tx_data = 0;
  wire [7:0] rx_data;
  wire busy, done, sclk, cs_n, mosi;
  
  integer errors = 0;
  integer pulses = 0; 
  
  always #10 clk = ~clk; // every 10 time units, flip clock; this is for 50 mhz clock
  always @(posedge sclk) pulses = pulses + 1; // counts SPI clock pulses
  
  spi_master #(.CLK_DIV(4)) inst1(
    .clk(clk),
    .rst(rst),
    .start(start),
    .tx_data(tx_data),
    .rx_data(rx_data),
    .busy(busy),
    .done(done),
    .sclk(sclk),
    .cs_n(cs_n),
    .mosi(mosi),
    .miso(mosi)
  );
  
  // This sends one byte and checks what comes back adn not the full test
  task send(input [7:0] value);
    begin
      pulses = 0;
      @(negedge clk) tx_data = value; start = 1;
      @(negedge clk) start = 0; //start lasts one cycle
      @(posedge done); //waits until finish
      @(negedge clk);
      
      if (rx_data === value && pulses == 8 && cs_n === 1)
        
        $display("PASS: sent %h, got %h, %0d clock pulses", value, rx_data, pulses);
      
      else begin
        
        $display("FAIL: sent %h, got %h, %0d pulses, cs_n=%b", value, rx_data, pulses, cs_n);
        errors = errors + 1;
        
      end
    end
  endtask
  
  // Now this actual test runs
  
  initial begin
    
    $dumpfile("spi_master.vcd"); //saves waveforms for simulator
    $dumpvars(0, spi_master_tb);
    
    repeat (3) @(negedge clk); //holds reset briefly
    rst = 0;
    
    send(8'hA5); //these are the values being tested
    send(8'h3C);
    send(8'h00);
    send(8'hFF);
    send(8'h81);

    repeat (50) @(negedge clk); //This waits for 1000ns so that 81 isnt cut off in EPWave
    
    $display("Finished with %0d errors", errors);
    $finish;
    
  end
  
  initial begin
    
    #100000 $display("FAIL: timeout");
    $finish;
    
  end
  
endmodule
    
  
  
