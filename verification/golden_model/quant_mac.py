"""Reference model for quant_mac.sv."""
def signed(x: int, width: int) -> int:
 x &= (1 << width)-1
 return x-(1 << width) if x & (1 << (width-1)) else x
def mac_step(acc: int,a: int,b: int,int4: bool=False,acc_width: int=32) -> int:
 width=4 if int4 else 8
 return signed(acc+signed(a,width)*signed(b,width),acc_width)
if __name__=="__main__":
 assert mac_step(0,-3,7)==-21
 assert mac_step(-21,12,5)==39
 assert mac_step(0,-8,7,True)==-56
 assert mac_step(-56,-1,-2,True)==-54
 assert mac_step(0,7,15,True)==-7
 print("PASS: Python quant_mac reference checks")
