module APB_controller(hclk_i,hreset_ni,hwrite_i,hwrite_reg_i,valid_o,haddr_i,haddr_1_i,haddr_2_i,hwdata_i,hwdata_1_i,
hwdata_2_i,prdata_i,temp_selx_o,penable_o,pwrite_o,hr_readyout_o,psel_temp,paddr_o,pwdata_o,psel_o);
       
		 
input hclk_i,hreset_ni,hwrite_i,hwrite_reg_i,valid_o;
input [31:0]haddr_i,haddr_1_i,haddr_2_i,hwdata_i,hwdata_1_i,hwdata_2_i,prdata_i;
input [2:0] temp_selx_o;
output reg penable_o,pwrite_o,hr_readyout_o;
reg pwrite_temp,penable_temp,hr_readyout_temp;
reg [31:0] paddr_temp,pwdata_temp;
//reg[2:0]pwrite_temp
output reg [31:0] paddr_o,pwdata_o;
output reg[2:0] psel_o,psel_temp;

parameter ST_IDLE=3'b000,
          ST_WWAIT=3'b001,
			 ST_WRITEP=3'b010,
			 ST_WRITE=3'b011,
			 ST_WENABLE=3'b100,
			 ST_WENABLEP=3'b101,
			 ST_READ=3'b110,
			 ST_RENABLE=3'b111;
			 
		reg [2:0]present,next;
		
//present state
always@(posedge hclk_i)
   begin
	  if(!hreset_ni)
	     begin
		    present<=ST_IDLE;
		  end
		  
		else
		   begin 
			  present<=next;
			end
	end
	
	//next state
	always@(*)
	    begin
		   next=ST_IDLE;
			case(present)
			 ST_IDLE:begin
			        if(valid_o==1 && hwrite_i==1)
					     next=ST_WWAIT;
						else if(valid_o==1 && hwrite_i==0)
						        next=ST_READ;
						else 
						    next=ST_IDLE;
						end
				ST_WWAIT:begin
				         if(valid_o)
							  next=ST_WRITEP;
							else
							  next=ST_WRITE;
							end
				ST_WRITEP:begin
				            next=ST_WENABLEP;
							end
				ST_WRITE: begin
				         if(valid_o)
						next= ST_WENABLEP;
						else
						next=ST_WENABLE;
					      end
				ST_WENABLE:begin
				           if(valid_o &&hwrite_i)
							       next=ST_WWAIT;
							  else if(valid_o && !hwrite_i)
							    next=ST_READ;
							  else
							  next=ST_IDLE;
							  end
							  
				ST_WENABLEP:begin
				            if(valid_o && hwrite_reg_i)
								   next=ST_WRITEP;
									 else if(!valid_o)
									next=ST_WRITE;
									  else
									    next=ST_READ;
								end
								
				ST_READ:next=ST_RENABLE;
				ST_RENABLE:begin
				             if(valid_o && !hwrite_i)
								   next=ST_READ;
								 else if(valid_o && hwrite_i)
								 next=ST_WWAIT;
								 else if(!valid_o)
								 next=ST_IDLE;
								 end
								 
		  endcase
	  end
	  
	  always@(*)
	     begin
		    case(present)
			 ST_IDLE:if (valid_o==1 && hwrite_i==0)
			           begin
						    paddr_temp=haddr_i;
							 pwrite_temp=hwrite_i;
							 psel_temp=temp_selx_o;
							 penable_temp=0;
							 hr_readyout_temp=0;
						  end
					   else if(valid_o==1 && hwrite_i==1)
					     begin
						   psel_temp=0;
							penable_temp=0;
						 	hr_readyout_temp=1;
						  end
					 else
					     begin
						    psel_temp=0;
							 penable_temp=0;
							 hr_readyout_temp=1;
							end
				ST_READ:begin
				          penable_temp=1;
							 hr_readyout_temp=1;
							end
				ST_RENABLE:begin if(valid_o==1 && hwrite_i==0)
				            begin
							   paddr_temp = haddr_i;
								 pwrite_temp = hwrite_i;
								 psel_temp = temp_selx_o;
								 penable_temp=0;
								 hr_readyout_temp=0;
							   end
							   else if(valid_o==1 && hwrite_i==1); 
								 begin
							  psel_temp=0;
							  penable_temp=0;
							  hr_readyout_temp=1;
							    end
								 end
				ST_WWAIT: if(valid_o)
				          begin
							    paddr_temp=haddr_i;
								 pwdata_temp=hwdata_i;
								 pwrite_temp=hwrite_i;
								 hr_readyout_temp=1'b0;
							 end
							 
				ST_WENABLE:if(valid_o==1 && hwrite_i==0)
				           begin
							     hr_readyout_temp=1;
								  psel_temp=0;
								  penable_temp=0;
								end
								else if(valid_o==1 && hwrite_i==1)
								begin
								   paddr_temp = haddr_1_i;
									pwrite_temp=hwrite_i;
									psel_temp = temp_selx_o;
									penable_temp=0;
									hr_readyout_temp=0;
								end
								else
								begin 
								   hr_readyout_temp=1;
									psel_temp = 0;
									penable_temp=0;
								end
					ST_WRITE: begin
					            penable_temp=1;
									hr_readyout_temp=1;
								end
					ST_WRITEP:begin
					            hr_readyout_temp=1;
									penable_temp=1;
									end
					ST_WENABLEP:begin
					paddr_temp= haddr_1_i;
					pwdata_temp = hwdata_i;
					pwrite_temp = hwrite_i;
					psel_temp=temp_selx_o;
					penable_temp=0;
					hr_readyout_temp=0;
					end
   endcase
end
//output
always@(posedge hclk_i)
begin 
   if(!hreset_ni)
	     begin
		    paddr_o<=0;
			 pwdata_o<=0;
			 pwrite_o<=0;
			 psel_o<=0;
			 penable_o<=1;
			 hr_readyout_o<=1;
			 end
	 else
	      begin
			 paddr_o<=paddr_temp;
			 pwdata_o<=pwdata_temp;
			 pwrite_o<=pwrite_temp;
			 psel_o<=psel_temp;
			 penable_o<=penable_temp;
			 hr_readyout_o<=hr_readyout_temp;
			 end
end
endmodule
					
								 
							
					 
				
				
				
							  
							
		
					 
			 
		 