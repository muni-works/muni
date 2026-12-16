const catalog={"fet":{"url":"https://www.digikey.com/en/products/detail/onsemi/FDMT80080DC/5413995","tiers":[[1,3.93],[10,3.284],[100,2.8764],[500,2.8504],[3000,2.32875]]},"driver":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/DRV8353SRTAR/10448389","tiers":[[1,5.28],[10,4.03],[25,3.7168],[100,3.3717],[250,3.22372],[2000,2.95956]]},"mcu":{"url":"https://www.digikey.com/en/products/detail/stmicroelectronics/STM32G474CEU6/10326774","tiers":[[1,10.03],[10,7.774],[50,6.8692],[100,6.5889],[500,6.1146]]},"amp":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/INA241A2IDDFR/16982037","tiers":[[1,3.76],[10,2.833],[25,2.6016],[100,2.347],[250,2.22552],[500,2.20626],[3000,2.01763]]},"enc":{"url":"https://www.digikey.com/en/products/detail/monolithic-power-systems-inc/MA732GQ-Z/15196210","tiers":[[1,4.32],[100,3.2477],[500,2.99704],[1000,2.9835]]},"ti":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/LMG2100R044RARR/22531578","tiers":[[1,8.87],[10,6.882],[25,6.3864],[100,5.8414],[250,5.71912],[2500,5.16001]]},"epc":{"url":"https://www.digikey.com/en/products/detail/epc/EPC23102/21529594","tiers":[[1,8.57],[10,6.644],[25,6.1632],[100,5.6342],[250,5.508],[3000,4.95047]]},"ampB":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/INA241B2IDDFR/16982028","tiers":[[1,3.06],[10,2.29],[25,2.0976],[100,1.8854],[250,1.78428],[500,1.75338],[3000,1.61123]]},"si":{"url":"https://www.digikey.com/en/products/detail/infineon-technologies/BSC035N10NS5ATMA1/5413653","tiers":[[1,1.93],[10,1.52],[100,1.377],[500,1.33692],[5000,1.09225]]}};
const views=[{"origin":[360,268],"scale":1.32,"azimuth":69,"elevation":48},{"origin":[360,268],"scale":1.32,"azimuth":69,"elevation":48},{"origin":[360,291],"scale":1.29,"azimuth":62,"elevation":43},{"origin":[360,268],"scale":1.32,"azimuth":69,"elevation":48},{"origin":[360,268],"scale":1.32,"azimuth":69,"elevation":48}];
const $=s=>document.querySelector(s),all=s=>[...document.querySelectorAll(s)],id=n=>document.getElementById(n),set=(n,t)=>id(n).textContent=t,usd=x=>'$'+x.toFixed(2),num=n=>+id(n).value;
const press=(s,i)=>all(s+' button').forEach((b,j)=>b.setAttribute('aria-pressed',i===j));
const wire=(s,fn)=>all(s+' button').forEach((b,j)=>b.onclick=()=>fn(j));
const mode=matchMedia('(prefers-color-scheme: dark)');document.body.dataset.theme=mode.matches?'dark':'light';
id('theme').onclick=()=>document.body.dataset.theme=document.body.dataset.theme==='light'?'dark':'light';
const logic=['STM32G474',-6,30,5,'Run the Rust FOC math locally. Trigger the ADC from a timer, log missed samples and keep the inner loop independent of the CAN network.'];
const bus=['Power + CAN',55,104,35,'Two XT30(2+2) ports put DC and CAN in one harness. Verify pinout, connector heating and the sum of downstream bus currents. Phase current is not connector current.'];
const scope=['Phase sensing',65,-26,4,'Use one in-line shunt and INA241A-class amplifier per phase. Characterize transient recovery at the actual edge rate. A hardware overcurrent path must work without firmware.'];
const gan=['GaN half-bridges',0,-62,5,'Three integrated half-bridges, one per motor phase. Start with TI LMG2100R044 at 40 kHz, then compare 80 kHz with the same motor. Local bypassing, ringing and heat extraction are design gates.'];
const boards=[
 ['Drive / validation build','torc GaN','A compact drive for low-inductance robot joints. Measure all three phase currents, then export a calibrated motor model.',[ '48 V nominal','Ø60 mm target','$129 target'],[gan,scope,logic,bus]],
 ['Drive / control build','torc Si','A six-MOSFET baseline with the same interface and encoder. Build it to find out when GaN actually earns its premium.',['48 V nominal','Ø60 mm target','$99 target'],[['Silicon bridge',-53,-62,4,'Six BSC035N10NS5 MOSFETs form a cost benchmark. Compare against GaN at identical PWM and matched cooling, then increase switching speed.'],['Gate driver',0,-17,4,'A DRV8353S combines gate control and three low-side current amplifiers. Sample when the low-side conduction window is valid.'],logic,bus]],
 ['Interface / first release','nerv USB','An isolated USB-C to CAN adapter for a laptop and an externally powered motor chain. Useful before a single torc ships.',['USB-C','CAN / FD','$39 target'],[['Host port',-91,68,12,'USB-C powers the adapter logic, never the motor. Target SocketCAN compatibility and passive, timestamped capture first.'],['Isolation barrier',0,39,4,'Separate host and robot ground with isolated data and power. The drawing marks an intended split, not a validated isolation rating.'],['Motor harness',104,37,35,'Two keyed connectors make an in-line tap possible. The motor supply is external. No branch current rating is implied.'],['Termination',54,-43,10,'Enable an end resistor only at a physical end of the CAN cable. Keep it disabled for a mid-chain tap.']]],
 ['Drive / thermal experiment','torc pro','The same measurement board on a machined spreader. Test what the joint housing can carry away before specifying more current.',['48 V nominal','Chassis cooled','$179 hypothesis'],[['Thermal ring',135,105,-11,'The visible rim is a mounting envelope. Compare a clamped thermal path to the housing against free air. The final path needs an insulated interface, thermal vias and verified contact pressure.'],gan,scope,bus]],
 ['Feedback / underside','Shaft encoder','The sensor faces a diametric magnet on the motor shaft. A second encoder can measure the output side of the gearbox.',['On axis','MA732 concept','Not to scale'],[['Magnetic sensor',0,0,4,'Verify magnet centering and axial spacing using the chosen sensor and magnet. Map angle error over a full turn with the inverter both off and switching.'],['Local filtering',4,27,2,'Keep the measurement return away from bridge current. Validate encoder noise against a separate reference.'],['Test contacts',-2,-118,1,'Fixture access for programming, identity, angle checks and a serial-numbered calibration record.']]]
];
const cards=all('#product .scene'), reduced=matchMedia('(prefers-reduced-motion: reduce)');
let current=0,front=0,selected=-1,zoom=1,cx=360,cy=270,frame,pose=[360,270,1],count=1;
function project(v,p){
 const a=p.azimuth*Math.PI/180,e=p.elevation*Math.PI/180,k=p.scale*Math.sqrt(1.6),[,x,y,z]=v;
 return [p.origin[0]+k*(x*Math.sin(a)-y*Math.cos(a)),p.origin[1]+k*((x*Math.cos(a)+y*Math.sin(a))*Math.sin(e)-z*Math.cos(e))]
}
function move(instant=false){
 id('product').classList.toggle('zoomed',zoom>1);
 cancelAnimationFrame(frame);let last=performance.now();
 const pins=all('#pins button'),pts=boards[current][4].map(v=>project(v,views[current]));
 const camera=cards[current].querySelector('.camera');
 function step(t){
 let f=instant||reduced.matches?1:1-Math.exp(-Math.max(1,t-last)/85);last=t;
 const goal=[cx,cy,zoom];pose=pose.map((n,i)=>Math.abs(n-goal[i])<.001?goal[i]:n+f*(goal[i]-n));
 const [x,y,z]=pose;camera.setAttribute('transform','translate(360 270) scale('+z+') translate('+(-x)+' '+(-y)+')');
 pins.forEach((b,i)=>{b.style.left=((360+(pts[i][0]-x)*z)/7.2)+'%';b.style.top=((270+(pts[i][1]-y)*z)/5.4)+'%';b.hidden=zoom>1&&i!==selected});
 if(pose.some((n,i)=>n!==goal[i]))frame=requestAnimationFrame(step)
 }
 step(performance.now());set('home',+zoom.toFixed(1)+'×');id('minus').disabled=zoom===1;id('plus').disabled=zoom>=4
}
function focus(i,instant=false){
 selected=i;
 zoom=i<0?1:2.15;[cx,cy]=i<0?[360,270]:project(boards[current][4][i],views[current]);
 all('#inspector button').forEach((b,j)=>{b.setAttribute('aria-expanded',i===j);b.querySelector('span').textContent=i===j?'−':'+';b.nextElementSibling.hidden=j!==i});
 move(instant)
}
function choose(i){
 current=i;if(i!==4)front=i;press('#family',front);cards.forEach((el,j)=>el.hidden=j!==i);
 const [sub,title,deck,spec,spots]=boards[i];
 set('sub',sub);set('name',title);set('deck',deck);
 id('spec').innerHTML=spec.map(t=>'<span>'+t+'</span>').join('');
 id('flip').hidden=i===2;set('flip',i===4?'Component side ↻':'Show reverse ↻');
 id('inspector').replaceChildren();id('pins').replaceChildren();
 spots.forEach(([title,x,y,z,desc],j)=>{
 const pin=document.createElement('button'),b=document.createElement('button'),p=document.createElement('p');
 pin.textContent=j+1;pin.setAttribute('aria-label','Inspect '+title);b.innerHTML='<small>0'+(j+1)+'</small>'+title+'<span>+</span>';p.textContent=desc;
 pin.onclick=b.onclick=()=>focus(selected===j?-1:j);
 id('inspector').append(b,p);id('pins').append(pin)
 });
 focus(-1,true);kit()
}
wire('#family',i=>choose(i));id('flip').onclick=()=>choose(current===4?front:4);
id('home').onclick=()=>focus(-1);
id('plus').onclick=()=>{zoom=Math.min(zoom*1.5,4);move()};
id('minus').onclick=()=>{zoom=Math.max(1,zoom/1.5);if(zoom===1)focus(-1);else move()};
let drag;
id('product').onpointerdown=e=>{if(e.target.closest('button')||zoom<=1)return;drag=[cx,cy,e.clientX,e.clientY];id('product').setPointerCapture(e.pointerId)};
id('product').onpointermove=e=>{if(!drag)return;let f=720/id('product').clientWidth/zoom;cx=Math.max(0,Math.min(720,drag[0]+f*(drag[2]-e.clientX)));cy=Math.max(0,Math.min(540,drag[1]+f*(drag[3]-e.clientY)));move(true)};
id('product').onlostpointercapture=()=>drag=null;
function kit(){
 const price=[129,99,129,179][front],label=boards[front===2?0:front][1];
 press('#joints',[1,6,12].indexOf(count));
 let body='<div class="kitpart">'+cards[2].querySelector('svg').outerHTML+'<b>nerv USB</b></div><span class="rail">CAN</span><div class="kitpart">'+cards[front===2?0:front].querySelector('svg').outerHTML+'<b>'+label+' × '+count+'</b></div><span class="rail">U V W</span>';
 id('kitdraw').innerHTML=body+'<div class="kitpart"><svg viewBox="0 0 120 90" aria-label="motor concept"><g transform="translate(60 48) rotate(-21)"><path d="M-40 -15V10A40 19 0 0 0 40 10V-15" fill="#22282b" stroke="#535961"/><ellipse cy="-15" rx="40" ry="19" fill="#3a4144" stroke="#939b9f"/><ellipse cy="-15" rx="31" ry="14" fill="none" stroke="#d78148" stroke-width="5" stroke-dasharray="4 2"/><ellipse cy="-15" rx="23" ry="10" fill="#18191a" stroke="#8c9599"/><path d="M-6 -15v-22h12v22q-6 5-12 0" fill="#a6afb2"/><ellipse cy="-37" rx="6" ry="2.5" fill="#d4dcdf"/><path d="M-40 1A40 19 0 0 0 40 1" stroke="#f60" fill="none" stroke-width="2"/></g></svg><b>Motor × '+count+'</b></div>';
 all('#kitdraw .camera').forEach(c=>c.removeAttribute('transform'));
 set('kitmath','$39 + '+count+' × $'+price+' · concept retail');set('kitprice',usd(39+count*price));
 set('kitnote','Illustrative board subtotal, not a bundle quote. Excludes motors, cables, supply, hubs and tax.'+(count>1?' Multiple branches may require additional interfaces.':''))
}
wire('#joints',i=>{count=[1,6,12][i];kit()});choose(0);
function compare(i){
 press('#compare',i);all('#notes article').forEach((el,j)=>el.hidden=i!==j);
 const [a,b,c,d,description]=[
 ['STM32G474','DRV8353S','6 × FDMT80080DC','Low-side shunts','moteus X1 r1 · sense returns via gate driver'],
 ['STM32F4','DRV8301','6 × IRF7749','AD8418 + shunts','VESC 6 MkV · three phase-current channels'],
 ['USB / CAN','S1 drive','Brushless motor','Two encoders','S1 · external interfaces only, internals not inferred'],
 ['STM32G474','3 × EPC23102','Motor phases','MA732 encoder','ulna · advertised architecture only'],
 ['STM32G474','3 × LMG2100','Motor phases','INA241A × 3','torc · proposed in-line measurement']
 ][i];set('schemaCaption',description);
 const box=(x,y,w,s)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="52" rx="4" fill="var(--bg)" stroke="var(--border)"/><text x="'+(x+w/2)+'" y="'+(y+31)+'" fill="currentColor" font-size="14" font-family="monospace" text-anchor="middle">'+s+'</text>';
 id('schematic').innerHTML='<svg viewBox="0 0 560 220" role="img" aria-label="'+[a,b,c,d].join(', ')+'"><path d="M144 59H200M346 59H389" stroke="currentColor" stroke-width="1.6"/><path d="M194 54l7 5-7 5M382 54l7 5-7 5" stroke="currentColor" fill="none" stroke-width="1.6"/><path d="M464 85V163H82V85m-6 8 6-8 6 8" stroke="#fa671c" fill="none" stroke-width="2"/>'+box(16,33,133,a)+box(201,33,145,b)+box(390,33,154,c)+box(182,137,184,d)+'</svg>'
 if([0,1,4].includes(i)){
 const low=i===0;
 const feedback=(low?'M372 210H287V256H181V176': 'M476 148V256H181V176');
 const leg=(x,y,w,t)=>box(x,y,w,t);
 const annotation=(x,y,t)=>'<text x="'+x+'" y="'+y+'" text-anchor="middle" fill="currentColor" font-size="13" font-family="monospace">'+t+'</text>';
 const wire=(path,c='currentColor')=>'<path d="'+path+'" stroke="'+c+'" stroke-width="1.8" fill="none"/>';
 id('schematic').innerHTML='<svg viewBox="0 0 560 310" role="img" aria-label="Single motor leg: DC rail, half-bridge and '+(low?'low-side':'in-line')+' feedback to ADC">'+
 wire('M372 37V75M372 103V139H535m-8 -6 8 6-8 6M372 139V165M372 192V276m-13 0h26m-22 5h18m-14 5h10M150 114H203m-7 -6 7 6-7 6M311 114H330V88H355M330 114V179H355')+
 wire(feedback+'H82V140m-5 8 5-8 5 8','#ff721d')+
 '<circle cx="372" cy="139" r="3.5" fill="currentColor"/>'+
 '<g fill="var(--bg)" stroke="currentColor" stroke-width="1.5"><rect x="355" y="74" width="34" height="30"/><rect x="355" y="164" width="34" height="30"/></g>'+
 annotation(372,26,'DC bus')+annotation(372,94,'HI')+annotation(372,184,'LO')+annotation(521,124,'U')+annotation(175,101,'PWM')+
 leg(15,88,135,a)+leg(203,88,108,i===4?'LMG2100':b)+
 annotation(107,168,'ADC')+
 (low?'<rect x="363" y="217" width="18" height="32" fill="var(--bg)" stroke="#ff721d" stroke-width="2"/>'+wire('M372 251H308V264H285','#ff721d')+annotation(435,238,'0.5 mΩ'):'<rect x="423" y="130" width="42" height="18" fill="var(--bg)" stroke="#ff721d" stroke-width="2"/>'+wire('M476 148V139M410 139V245H283','#ff721d')+annotation(443,116,'shunt'))+
 leg(100,230,186,low?'DRV8353S amp + RC':i===1?'AD8418':'INA241A')+
 annotation(171,56,i===4?'Integrated driver + switches':c)+'</svg>';
 }
}
wire('#compare',compare);compare(0);
let budget=2;
function windowStudy(){
 const t=[.75,1,1.5,2.5][budget],f=num('freq'),guard=2*t*f/1000;
 const valid=guard<=.2,dp=x=>+(100*x).toFixed(1)+'%';
 press('#budget',budget);id('usable').style.marginInline=dp(Math.min(.5,guard));
 id('budgetNote').innerHTML='<b>'+(guard>=.5?'No usable range':dp(guard)+' to '+dp(1-guard))+' at '+f+' kHz.</b> '+(valid?'The 20% and 80% duty commands fit this simplified window.':'The two markers at 20% and 80% fall outside the window. The ideal ripple trace requires different sampling or less modulation.')+' At '+f+' kHz the budget must be ≤ '+(100/f).toFixed(2)+' µs for both commands.'+(f>60?' This extrapolates beyond moteus’s PWM cap.':'')
}
wire('#budget',i=>{budget=i;windowStudy()});
function wave(){
 windowStudy();
 const L=num('ind'),f=num('freq'),v=num('dc'),pp=hz=>.08*v*1000/(L*hz);
 set('lOut',L+' µH');set('fOut',f+' kHz');set('vOut',v+' V');
 set('baseR',pp(40).toFixed(2)+' A p-p');set('testR',pp(f).toFixed(2)+' A p-p');set('pctR',Math.round((40/f-1)*100)+'%');set('traceLabel',f+' kHz');
 id('cycles').innerHTML='At <a href="https://www.st.com/en/microcontrollers-microprocessors/stm32g474ce.html">170 MHz</a>, '+f+' kHz gives about '+Math.round(170000/f).toLocaleString('en-US')+' core cycles per PWM period, before ADC settling, interrupts and other work.';
 let s='',max=Math.max(pp(f),pp(40))*.63;
 const X=t=>64+11*t,Y=a=>96-77*a/max,txt=(x,y,a)=>'<text x="'+x+'" y="'+y+'" font-family="monospace" font-size="13" text-anchor="middle" fill="currentColor">'+a+'</text>';
 for(let j=-2;j<=2;j++){let a=j*.5*max;s+='<path d="M64 '+Y(a)+'H614" stroke="var(--border)"/>'+txt(30,Y(a)+4,a.toFixed(2))}
 for(let j=0;j<=5;j++)s+=txt(X(j*10),194,j*10);
 for(let hz of [40,f]){
 let d='';for(let k=0;k<=1600;k++){const t=k/32,u=(t*hz/1000)%1;
 // symmetric active-vector segments at the start and end of each half-period
 const a=u<.1?-u/.2:u<.4?-.5+(u-.1)/.3:u<.6?.5-(u-.4)/.2:u<.9?-.5+(u-.6)/.3:.5-(u-.9)/.2;
 d+=(k?'L':'M')+X(t).toFixed(2)+' '+Y(a*pp(hz)).toFixed(2)}
 s+='<path d="'+d+'" fill="none" stroke="'+(hz===f?'#ff6600':'var(--muted)')+'" stroke-width="2.5" stroke-dasharray="'+(hz===f?'none':'5 4')+'"/>'
 }
 id('wave').innerHTML=s+txt(334,217,'Time (µs) · phase U ripple (A)')
}
all('#lab input').forEach(el=>el.oninput=wave);id('resetlab').onclick=()=>{all('#lab input').forEach(e=>e.value=e.defaultValue);budget=2;wave()};wave();
const names={si:'BSC035N10NS5',driver:'DRV8353SRTAR',ti:'LMG2100R044',epc:'EPC23102',amp:'INA241A2',ampB:'INA241B2',mcu:'STM32G474CEU6',enc:'MA732GQ-Z'};
const cases=[
 ['Si · driver sensing',{si:6,driver:1},'The driver integrates three current amplifiers. Use this as the control board.'],
 ['TI GaN · in-line A',{ti:3,amp:3},'The instrumented build keeps all three phase amplifiers. Qualify switching recovery and thermal performance.'],
 ['EPC GaN · in-line A',{epc:3,amp:3},'A distinct layout and thermal design, not a drop-in replacement for TI.'],
 ['EPC GaN · in-line B',{epc:3,ampB:3},'Same three current channels, lower precision grade. Calibrate offsets and test low-speed torque noise over temperature.'],
 ['TI GaN · low-side',{ti:3},'Experimental floor: use internal G4 amplifiers. Prove pin availability, offset, settling, duty limits and protection. Extra analog circuitry may erase the savings.']
];
const initialDrive=new URLSearchParams(location.search).get('drive')==='si'?0:3;let chosen=initialDrive,rows=[];
function line(key,n,qty){
 let count=n*qty;const {tiers,url}=catalog[key],purchases=[];
 const reel={ti:2500,si:5000,amp:3000,ampB:3000,epc:3000}[key];
 if(reel&&count>=reel){purchases.push([count-count%reel,tiers.at(-1)[1]]);count%=reel}
 if(count)purchases.push([count,tiers.filter(([min])=>min<=count).at(-1)[1]]);
 const cost=purchases.reduce((s,[q,p])=>s+q*p,0)/qty;
 return {name:n+' × '+names[key],url,cost,buy:purchases.map(([q,p])=>q.toLocaleString('en-US')+' @ $'+p.toFixed(5)).join(' + ')};
}
function cost(){
 const qty=num('qty'),price=num('price'),gm=num('gm')/100,y=num('yield')/100,o=num('other'),ceiling=price*(1-gm);
 set('pOut','$'+price);set('gOut',num('gm')+'%');set('yOut',num('yield')+'%');set('oOut',usd(o));set('target',usd(ceiling));
 rows=cases.map(([name,parts,note])=>{
 const lines=Object.entries({...parts,mcu:1,enc:1}).map(([key,n])=>line(key,n,qty));
 const sum=ls=>ls.reduce((a,b)=>a+b.cost,0),power=sum(lines.slice(0,-2)),logic=sum(lines.slice(-2)),total=(power+logic+o)/y+2.5;
 return {name,note,lines,power,logic,total,margin:100*(1-total/price),floor:total/(1-gm)}
 });
 const max=Math.max(ceiling,...rows.map(r=>r.total))*1.03;
 if(!id('bars').children.length){
 rows.forEach((r,i)=>{const b=document.createElement('button');b.onclick=()=>{chosen=i;cost()};id('bars').append(b)})
 }
 all('#bars button').forEach((b,i)=>{
 const r=rows[i];b.setAttribute('aria-pressed',i===chosen);
 b.innerHTML='<span>'+r.name+'</span><strong>'+usd(r.total)+' · '+r.margin.toFixed(1)+'%</strong><div class="track">'+[r.power,r.logic,r.total-r.power-r.logic].map(x=>'<i style="width:'+100*x/max+'%"></i>').join('')+'<u style="left:'+100*ceiling/max+'%"></u></div>'
 });
 const r=rows[chosen],room=ceiling-r.total;
 set('actual',usd(r.total));set('actualGM',r.margin.toFixed(1)+'%');
 id('verdict').innerHTML='<b>'+r.name+': '+usd(Math.abs(room))+(room>=0?' under':' over')+' the ceiling.</b> Minimum whole-dollar price for '+num('gm')+'%: $'+Math.ceil(r.floor)+'. '+r.note;
 set('bomhead',r.name+' / priced parts per board · '+usd(r.power+r.logic));
 id('bom').innerHTML='<table><thead><tr><th>Part / board</th><th>Parts purchased for lot</th><th>USD / board</th></tr></thead><tbody>'+r.lines.map(l=>'<tr><td><a href="'+l.url+'" target="_blank" rel="noopener">'+l.name+' ↗</a></td><td>'+l.buy+'</td><td>'+usd(l.cost)+'</td></tr>').join('')+'</tbody></table>';
 set('allowance','Baseline allowance at 1,000: $4.50 supply and protection, $4.75 connectors and I/O, $4.25 capacitors, shunts and passives, $3.25 PCB, $4.00 assembly, $3.25 test and $1.50 thermal interface. At 100, add $10.50 for smaller lots. The slider overrides this entire estimate. No machined pro spreader included.');
}
all('#cost input').forEach(el=>el.oninput=cost);
id('qty').onchange=()=>{id('other').value=num('qty')===100?36:25.5;cost()};
id('resetcost').onclick=()=>{all('#cost input').forEach(e=>e.value=e.defaultValue);id('qty').value=1000;chosen=initialDrive;cost()};
id('csv').onclick=()=>{
 const data=[['Architecture','Lot','Retail USD','Target GM %','Yield %','Other USD','Pack USD','COGS USD','GM %','Part','Tier purchases','Line USD per board','URL']];
 for(const r of rows)for(const l of r.lines)data.push([r.name,num('qty'),num('price'),num('gm'),num('yield'),num('other'),2.50,r.total.toFixed(4),r.margin.toFixed(2),l.name,l.buy,l.cost.toFixed(5),l.url]);
 const blob=new Blob([data.map(row=>row.map(x=>JSON.stringify(x)).join(',')).join('\r\n')],{type:'text/csv;charset=utf-8;'});
 const link=document.createElement('a');link.href=URL.createObjectURL(blob);link.download='muni-torc-'+num('qty')+'-board-costs.csv';link.click();setTimeout(()=>URL.revokeObjectURL(link.href),5000)
};
cost();
document.addEventListener('keydown',e=>{if(e.key==='Escape')focus(-1)});
