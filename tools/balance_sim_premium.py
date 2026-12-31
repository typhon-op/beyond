# TTK sim: hit=(wpn+(9+lv)*0.6)*50/(50+def); effDPS=hit/0.6*0.92*0.30*1.30 weakness
bosses=[("haris",1100,80,7,11,8),("nassaj",1600,100,15,16,10),("ghawwas",2400,120,24,22,12),("marid",3800,150,34,30,30),("banna",4800,200,44,38,38),("katib",4200,160,50,44,30),("seventh",6500,240,60,50,34),("rootheart",4200,200,55,46,32)]
wardens=[("nebula",2600,180,50,44,26),("salt",3400,200,52,44,30),("reed",3000,190,51,44,28),("anvil",4200,220,55,46,34),("canyon",3800,210,54,46,32),("balcony",4600,240,58,48,36),("drowned",4400,230,57,48,34),("waste_deep",5200,260,60,50,38)]
for group,rows in [("KINGS",bosses),("WARDENS",wardens)]:
 print(group)
 for n,hp,sh,lv,wpn,df in rows:
  hit=(wpn+(9+lv)*0.6)*50/(50+df); dps=hit/0.6*0.92*0.30*1.30
  print(f"{n}: hit={hit:.1f} effDPS={dps:.1f} TTK={(hp+sh)/dps/60:.2f}m")
