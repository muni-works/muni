const catalog={"fet":{"url":"https://www.digikey.com/en/products/detail/onsemi/FDMT80080DC/5413995","tiers":[[1,3.93],[10,3.284],[100,2.8764],[500,2.8504],[3000,2.32875]]},"driver":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/DRV8353SRTAR/10448389","tiers":[[1,5.28],[10,4.03],[25,3.7168],[100,3.3717],[250,3.22372],[2000,2.95956]]},"mcu":{"url":"https://www.digikey.com/en/products/detail/stmicroelectronics/STM32G474CEU6/10326774","tiers":[[1,10.03],[10,7.774],[50,6.8692],[100,6.5889],[500,6.1146]]},"amp":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/INA241A2IDDFR/16982037","tiers":[[1,3.76],[10,2.833],[25,2.6016],[100,2.347],[250,2.22552],[500,2.20626],[3000,2.01763]]},"enc":{"url":"https://www.digikey.com/en/products/detail/monolithic-power-systems-inc/MA732GQ-Z/15196210","tiers":[[1,4.32],[100,3.2477],[500,2.99704],[1000,2.9835]]},"ti":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/LMG2100R044RARR/22531578","tiers":[[1,8.87],[10,6.882],[25,6.3864],[100,5.8414],[250,5.71912],[2500,5.16001]]},"epc":{"url":"https://www.digikey.com/en/products/detail/epc/EPC23102/21529594","tiers":[[1,8.57],[10,6.644],[25,6.1632],[100,5.6342],[250,5.508],[3000,4.95047]]},"ampB":{"url":"https://www.digikey.com/en/products/detail/texas-instruments/INA241B2IDDFR/16982028","tiers":[[1,3.06],[10,2.29],[25,2.0976],[100,1.8854],[250,1.78428],[500,1.75338],[3000,1.61123]]},"si":{"url":"https://www.digikey.com/en/products/detail/infineon-technologies/BSC035N10NS5ATMA1/5413653","tiers":[[1,1.93],[10,1.52],[100,1.377],[500,1.33692],[5000,1.09225]]}};
const names={si:'BSC035N10NS5',driver:'DRV8353SRTAR',ti:'LMG2100R044',epc:'EPC23102',amp:'INA241A2',ampB:'INA241B2',mcu:'STM32G474CEU6',enc:'MA732GQ-Z'};
function line(key,n,qty){
 let count=n*qty;const {tiers,url}=catalog[key],purchases=[];
 const reel={ti:2500,si:5000,amp:3000,ampB:3000,epc:3000}[key];
 if(reel&&count>=reel){purchases.push([count-count%reel,tiers.at(-1)[1]]);count%=reel}
 if(count)purchases.push([count,tiers.filter(([min])=>min<=count).at(-1)[1]]);
 const cost=purchases.reduce((s,[q,p])=>s+q*p,0)/qty;
 return {name:n+' × '+names[key],url,cost,buy:purchases.map(([q,p])=>q.toLocaleString('en-US')+' @ $'+p.toFixed(5)).join(' + ')};
}
const $=s=>document.getElementById(s),list=s=>[...document.querySelectorAll(s)],txt=(s,v)=>$(s).textContent=v,attr=(el,k,v)=>el.setAttribute(k,v),set=(s,v)=>attr($(s),'transform',v),use=(s,v)=>attr($(s),'href','#'+v),press=(s,i)=>list('#'+s+' button').forEach((b,j)=>attr(b,'aria-pressed',i===j)),wire=(s,f)=>list('#'+s+' button').forEach((b,j)=>b.onclick=()=>f(j)),rep=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('');
const reduce=matchMedia('(prefers-reduced-motion: reduce)');
document.body.dataset.theme=matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light';
$('theme').onclick=()=>document.body.dataset.theme=document.body.dataset.theme==='dark'?'light':'dark';
const port=['Power + CAN',55,104,35,'Two 2+2 ports for a short branch or a chain. Rate the harness for total downstream DC current, not phase current. No connector rating is assumed here.'];
const spine=['Signal spine',119,44,12,'The removable side connection carries logic and data. A distributed build swaps the short spine for a harness. Keep motor current on its own conductors.'];
const imu=['Inertial sensor',-1,51,5,'Place the IMU close to the center. Measure the noise spectrum with the inverter and motor running before choosing the final mount.'];
const usb=['USB-C service',-47,139,15,'Direct USB for configuration and logs. Provide an isolated host connection on a powered bench. USB must never energize the actuator rail.'];
const mcu=['Control MCU',-6,30,5,'Proposed STM32G474. Run the current loop locally, with timer-triggered conversion. USB can bridge to CAN for commissioning other joints.'];
const boards={
nerv:['nerv','Real-time control','$69–79','Coordinate motors and sensors on one clock. Keep the control loop and recorder independent of the host computer.','IMU · CAN-FD · USB-C',[
['Controller',-9,-6,4,'Schedule time-tagged commands, monitor command age and supervise distributed drives. No Linux host is required for the local runtime.'],imu,['Recorder',-14,-78,8,'Keep a rolling log of commands, measurements and power events. Storage throughput and timing jitter need bench validation.'],spine,usb]],
np:['nerv pro','Pack-ready control','$119–149','Reserve the back for an 18650 pack. Cell count, mounting, power budget and protection are open. The pack is not shown.','Wireless · 18650 pack TBD',[
['Wireless module',63,51,9,'A service radio for setup and log transfer. Keep time-critical motor commands on the wired network. The antenna needs a clear edge.'],imu,['Pack interface',-55,67,4,'Reserved for a future 18650 pack. The interface, including charging and power distribution, has not been designed.'],spine,usb]],
veyn:['veyn','Power distribution','$59–99','Split the source into a motor branch, a servo rail and a quiet logic supply. Keep the recorder alive when actuator power is cut.','Monitoring · branch protection',[
['Source + drive ports',-56,105,35,'Separate input and output power connections. Connector sizing and protection coordination depend on measured current and cable length.'],['Voltage + current',0,31,4,'Measure supply voltage and current together, then send time-stamped power events to nerv. Verify the shunt range and thermal drift.'],['Logic converter',0,-40,21,'Power nerv from a dedicated regulated branch upstream of the bench actuator disconnect. Keep the high-current servo regulator external for the first build.'],['Servo distribution',19,-106,12,'Four parallel power feeds and a common serial bus. Use a separate regulated servo supply; the illustrated headers have no validated current rating.'],spine]],
si:['torc','Silicon drive / Rev A proposal','$99 target','Plug a laptop directly into one motor drive. Calibrate the encoder, run a current loop and save a trace. Add a second joint over the same 2+2 power and CAN harness.','Ø60 mm · 48 V nominal goal',[
['Six MOSFETs',-52,-62,4,'Six BSC035N10NS5 devices are the costing baseline. Compare switching losses and temperature on the target motor before assigning any continuous current rating.'],['Driver + sensing',0,-17,4,'The proposed DRV8353S drives all six gates and amplifies three low-side shunts. Reject ADC samples outside the settled window.'],mcu,port,usb,['Motor phases',65,-98,2,'U, V and W lead to the motor. Verify the phase order against the encoder direction during current-limited commissioning.']]],
pro:['torc pro','GaN drive','$149–179','Three GaN half-bridges and dedicated phase sensing for low-inductance motors. A metal ring explores heat transfer to the chassis.','48 V nominal goal · GaN',[
['GaN stages',0,-62,5,'Three integrated power stages replace six discrete switches and a central driver. Compare 40 and 80 kHz at the same voltage, load and cooling.'],['Phase sensing',65,-23,4,'Three in-line shunts and amplifiers. Characterize offset, common-mode recovery and sample timing under real switching conditions.'],['Thermal ring',120,123,-12,'The visible spreader is a concept envelope, not a current rating. Verify heat flow, insulation and fastener pressure. The ring extends beyond the 60 mm PCB.'],port,usb]],
back:['Shaft encoder','Drive underside','On both','The center sensor faces a diametric magnet on the shaft. The drive sits at the motor end of the stack.','MA732 concept · axial',[
['Encoder',0,0,4,'Check angle error over a complete turn with the power stage off and switching. Verify the magnet gap against the selected pair.'],['Filter network',2,27,3,'Keep the sensor return out of the motor current loop. Validate noise against a separate angle reference.'],['Test pads',0,-118,1,'Proposed production fixture access for programming and storing a serial-numbered calibration record.']]]
};
let brain=0,drive=0,view='stack',previous='si',active=-1,z=1,focusX=360,focusY=302,now=[360,302,1,.84],raf,drag;
const keys=['stack','nerv','np','veyn','si','pro'],B=()=>brain?'np':'nerv',D=()=>drive?'pro':'si';
const path=(d,s,w)=>'<path d="'+d+'" fill="none" stroke="'+s+'" stroke-linecap="round" stroke-linejoin="round" stroke-width="'+w+'"/>';
const post=[[-214,40],[95,90],[-95,-90],[214,-40]];
for(const n of [0,1])$('legs'+n).innerHTML=post.map(([x,y])=>'<g transform="translate('+(360+x)+' '+(268+y-6)+')"><path stroke="var(--muted)" opacity=".58" stroke-dasharray="4 6" d="M0 0V-230"/><rect x="-8" y="-72" width="16" height="72" rx="1" fill="url(#post)" stroke="#70787c"/><ellipse cy="-72" rx="8.3" ry="4" fill="#dce0df" stroke="#777e83"/><ellipse cy="-72" rx="4.5" ry="2.3" fill="#394551"/><path d="M-8 -7H8M-8 -65H8" stroke="#73787b" fill="none"/></g>').join('');
$('dc').innerHTML=['#282c30','#fa6c20'].map(c=>path('M0 0','#382c2566',15)+path('M0 0',c,11)+path('M0 0','#ffffff47',2)).join('');
$('flexc').innerHTML=path('M0 0','#963d13',26)+path('M0 0','url(#flex)',23)+path('M0 0','#ffc679',2)+rep(3,i=>'<g class="lug"><rect x="-11" y="-7" width="22" height="14" rx="2" fill="#423829" stroke="#f7bf7f"/><path d="M-6 -3H6M-6 2H6" stroke="#c4b698"/></g>');
const pins=()=>list('#pins button'),pt=([t,x,y,h])=>{
 const a=69*Math.PI/180,e=48*Math.PI/180,k=1.32*Math.sqrt(1.6);
 return [360+k*(x*Math.sin(a)-y*Math.cos(a)),302+k*((x*Math.cos(a)+y*Math.sin(a))*Math.sin(e)-h*Math.cos(e))]
};
function draw(){
 let [x,y,zoom,q]=now;set('camera','translate(360 302) scale('+zoom+') translate('+(-x)+' '+(-y)+')');
 const assembly=view==='stack';let points;
 if(assembly){
 const dy=99+154*q,k=245/(dy+134);
 set('pile','translate(360 302) scale('+k+') translate(-360 -268)');
 const at=(id,d)=>set(id,'translate(0 '+d+')');
 at('baseLayer',dy);at('middleLayer',0);at('topLayer',-dy);at('legs0',dy);at('legs1',0);
 attr($('shade'),'cy',304+dy);
 for(const l of list('#legs0 g>path:first-child,#legs1 g>path:first-child'))attr(l,'d','M0 -72V-'+(dy-15));
 const anchor=()=>[519,299];
 const [u,v]=anchor();
 const flex='M'+u+' '+(v-dy)+'Q656 '+(v-dy+4)+' 665 '+(v-dy+34)+'V'+(299+dy-30)+'Q665 '+(299+dy)+' 519 '+(299+dy);
 list('#flexc>path').forEach(p=>attr(p,'d',flex+'M665 299H519'));
 list('.lug').forEach((p,i)=>attr(p,'transform','translate('+(i?519:u)+' '+(i?299+(i-1)*dy:v-dy)+')'));
 list('#dc path').forEach((p,i)=>{const j=i>2?1:0,t=202+j*39,w=56-j*23,Y=271+j*3;attr(p,'d','M'+t+' '+Y+'C'+(t-41)+' '+(Y-7-j*21)+' '+w+' '+(Y-12-j*20)+' '+w+' '+(Y+24)+'V'+(Y+dy-26)+'Q'+w+' '+(Y+dy+6+j*18)+' '+t+' '+(Y+dy))});
 points=[-1,0,1].map(n=>[360-187*k,302+(n*dy-27)*k]);
 }else points=boards[view][5].map(pt);
 pins().forEach((b,i)=>{b.style.left=(360+(points[i][0]-x)*zoom)/7.2+'%';b.style.top=(302+(points[i][1]-y)*zoom)/6.04+'%';b.hidden=zoom>1.08});
}
function go(immediate=false){
 cancelAnimationFrame(raf);let last=performance.now(),goal=[focusX,focusY,z,+$('spread').value/100];
 function frame(t){let f=immediate||reduce.matches?1:1-Math.exp(-Math.max(1,t-last)/86);last=t;
 now=now.map((v,i)=>Math.abs(v-goal[i])<.001?goal[i]:v+f*(goal[i]-v));draw();
 if(now.some((v,i)=>v!==goal[i]))raf=requestAnimationFrame(frame)}
 frame(last);txt('reset',+z.toFixed(1)+'×');$('plus').disabled=z>=4;$('minus').disabled=z<=1;$('stage').classList.toggle('zoomed',z>1);txt('cue',z>1?'Drag to pan':view==='stack'?'Select a layer':'Inspect a number');
}
function focus(i,instant=false){
 active=i;z=i<0?1:2.25;[focusX,focusY]=i<0?[360,302]:pt(boards[view][5][i]);
 list('#partsList button').forEach((b,j)=>{attr(b,'aria-expanded',j===i);b.lastChild.textContent=i===j?'−':'+';b.nextElementSibling.hidden=j!==i});go(instant)
}
function config(){
 press('brains',brain);press('motors',drive);
 use('computer','flat'+B());use('driver','flat'+D());
 txt('total','$'+((brain?119:69)+59+(drive?149:99))+'–'+((brain?149:79)+99+(drive?179:99)));
 $('dc').style.display=$('pair').checked?'':'none';$('flexc').style.display=$('ribbon').checked?'':'none';
 txt('gap',$('spread').value+'%');txt('readout','Ø60 mm · 3 boards');
 pins().forEach((p,i)=>{const t=i===0?boards[B()][0]:i===1?'veyn':boards[D()][0];p.title='Inspect '+t;p.textContent=t});go()
}
function select(key){
 view=key;let assembly=key==='stack';if(key==='si'||key==='pro'){previous=key;drive=+(key==='pro')}if(key==='np'||key==='nerv')brain=+(key==='np');
 let main=key==='back'?previous:key;
 press('picker',keys.indexOf(main));$('cfg').hidden=!assembly;$('partsPane').hidden=assembly;
 $('single').style.display=assembly?'none':'';$('pile').style.display=assembly?'':'none';
 $('partsList').replaceChildren();$('pins').replaceChildren();$('pins').classList.toggle('layers',assembly);
 txt('fig','FIG. 0'+($('picker').classList.contains('focused')?(main==='si'?1:2):keys.indexOf(main)+1));txt('cue',assembly?'Select a layer':'Inspect a number');
 if(assembly){
 txt('kind','Modular assembly');txt('title','The stack');txt('viewName','MUNI / Ø60');txt('blurb','One computer, one power board, one motor drive. Swap the outer boards or slide the stack apart to inspect each layer.');
 for(let i=0;i<3;i++){let p=document.createElement('button');p.onclick=()=>select([B(),'veyn',D()][i]);$('pins').append(p)}
 config()
 }else{
 const [title,type,cost,deck,features,spots]=boards[key];use('individual','render'+key);
 txt('title',title);txt('kind',type);txt('viewName',title);txt('blurb',deck);txt('specs',features+'  /  '+cost);txt('readout','Ø60 mm · concept');
 $('flip').hidden=!['back','si','pro'].includes(key);
 txt('flip',key==='back'?'Component side ↻':'Encoder side ↻');
 spots.forEach(([label,x,y,h,desc],i)=>{let b=document.createElement('button'),p=document.createElement('p'),pin=document.createElement('button');pin.textContent=i+1;pin.title='Inspect '+label;
 attr(pin,'aria-label','Inspect '+label);b.innerHTML='<small>0'+(i+1)+'</small>'+label+'<span>+</span>';p.textContent=desc;b.onclick=pin.onclick=()=>focus(active===i?-1:i);$('pins').append(pin);$('partsList').append(b,p)})
 }
 attr($('art'),'aria-label',$('title').textContent);focus(-1,true);
}
wire('picker',i=>select(keys[i]));wire('brains',i=>{brain=i;config()});wire('motors',i=>{drive=i;config()});
function family(all){
 $('picker').classList.toggle('focused',!all);txt('family',all?'torc only':'All boards +');attr($('family'),'aria-expanded',all);
}
$('family').onclick=()=>{const all=$('picker').classList.contains('focused');family(all);select(all?'stack':'si')};
$('return').onclick=()=>{family(true);select('stack')};$('flip').onclick=()=>select(view==='back'?previous:'back');
$('ribbon').onchange=$('pair').onchange=$('spread').oninput=config;
$('open').onclick=()=>{$('spread').value=100;config()};$('close').onclick=()=>{$('spread').value=0;config()};
$('plus').onclick=()=>{z=Math.min(4,z*1.55);go()};$('minus').onclick=()=>{z=Math.max(1,z/1.55);if(z===1)focus(-1);else go()};$('reset').onclick=()=>focus(-1);
$('art').onpointerdown=e=>{if(z===1)return;drag=[focusX,focusY,e.clientX,e.clientY];$('art').setPointerCapture(e.pointerId)};
$('art').onpointermove=e=>{if(!drag)return;let k=720/$('art').clientWidth/z;focusX=Math.min(720,Math.max(0,drag[0]+(drag[2]-e.clientX)*k));focusY=Math.min(604,Math.max(0,drag[1]+(drag[3]-e.clientY)*k));go(true)};
$('art').onlostpointercapture=()=>drag=null;
document.addEventListener('keydown',e=>{if(e.key==='Escape')focus(-1)});
family(false);select('si');
// The cable from the middle board sits behind the computer.
$('pile').insertBefore($('dc'),$('topLayer'));
const group=(x,y,art)=>'<g transform="translate('+x+' '+y+')">'+art+'</g>';
const disk=(r,c,s='none',w=1)=>'<circle r="'+r+'" fill="'+c+'" stroke="'+s+'" stroke-width="'+w+'"/>';
const box=(x,y,w,h,c,r=4,s='none')=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" fill="'+c+'" rx="'+r+'" stroke="'+s+'"/>';
const label=(x,y,t,c='var(--fg)')=>'<text x="'+x+'" y="'+y+'" fill="'+c+'">'+t+'</text>';
const rot=(n,art)=>rep(n,i=>'<g transform="rotate('+(360*i/n)+')">'+art+'</g>');
const ink='#22262b',metal='#b3bcc0',accent='#ff7727',paper='#f7f7ee';
const guid=(d,name='power')=>path(d,'var(--'+name+')',name==='data'?3:4.5).replace('<path ',name==='data'?'<path stroke-dasharray="7 7" ':'<path ');
const board=(x,y,k,size=1)=>group(x,y,'<use href="#render'+k+'" transform="scale('+(.22*size)+') translate(-360 -268)"/>'+label(0,Math.round(48*size)+12,boards[k][0]));
const supply=(x,y,v,pack)=>group(x,y,box(-50,-30,100,61,ink,6,'#757c80')+(pack?rep(6,i=>box(-46+i*15.5,-25,13,50,'#464b50',3))+box(-50,-10,100,20,accent,0)+box(-11,-33,22,6,metal):
box(-42,-21,56,31,'#343e40')+'<text x="-14" y="0" style="stroke:none;fill:#aff1d4">DC</text>'+group(31,-7,disk(12,metal)+disk(9,'#555b61'))+group(29,19,disk(5,accent))+group(-29,19,disk(5,metal)))+label(0,56,v));
const motor=(x,y,fan=false)=>group(x,y,disk(48,ink,metal,3)+disk(40,'#454c51','#777e81',2)+(fan?rot(9,'<path d="M0 0Q-5 -28 9 -40L23 -33Q4 -24 0 0" fill="#b9c2c4"/>'):rot(12,box(-6,-36,12,21,'#c46932',3,'#f4a462')+path('M-4 -31H4M-4 -26H4M-4 -21H4','#8d4724',2)))+disk(17,ink,metal,2)+disk(10,metal)+disk(5,ink)+label(0,74,fan?'EDF':'Test motor'));
const phases=(x,y,w)=>rep(3,i=>path('M'+x+' '+(y+8*i-8)+'h'+w,['#b99843','#88939b','#596573'][i],4));
const host=group(94,78,box(-44,-30,88,53,ink,3)+box(-39,-25,78,44,'#485257',2)+path('M-50 26H50',metal,8)+path('M-30 -5h12l8 -12 6 23 8 -10H31','#7feac6',2)+label(0,57,'Isolated USB'));
const stop=group(415,314,box(-36,-28,72,56,'#eebc40',5,'#ba8d38')+disk(22,'#962a1f')+disk(17,'#de4028','#f57b4a',1)+label(0,52,'Hard stop'));
const common=guid('M144 239H282')+guid('M277 212V112','logic')+guid('M311 79H508V227','data')+guid('M285 111V215','data');
const blocks=[
 ['01 / Bench demo','One motor, no blades','Run the control loop on nerv and log position, current and bus voltage together. Use isolated USB for the host, or plug directly into torc for setup.','Start with a current-limited source and an unloaded motor. A hardwired stop drops the actuator branch while logic stays up. Validate the disconnect and <a href="https://docs.odriverobotics.com/v/latest/manual/hardware-config.html">regenerative energy path</a> before applying load.',
 ()=>common+guid('M318 239H358V314H469V239H505')+guid('M135 77H253','data')+phases(530,239,82)+host+stop+supply(94,239,'DC supply',false)+board(282,79,'nerv')+board(282,239,'veyn')+board(508,239,'si')+motor(643,239)],
 ['02 / moth','Power the vanes separately','A 6S flight pack feeds veyn. A dedicated regulator supplies four <a href="https://www.hiwonder.com/products/lx-225">LX-225 servos</a> on a shared serial bus. The proposed 18650 pack for nerv pro is not included in this diagram.','This is a packaging study, not flight hardware. Check 6S input range, fan startup, electrical RPM, servo transients and cooling. A nominal 48 V design does not establish 6S operation.',
 ()=>guid('M129 264H230M256 264H474M331 264V67H428')+guid('M238 244V113','logic')+guid('M275 93H374V240H465M246 115V228M267 86H318V25H662V74H535','data')+guid('M459 85H662','servo')+phases(499,264,106)+supply(85,264,'6S pack',true)+board(243,89,'np')+board(243,264,'veyn')+board(483,264,'pro')+motor(637,264,true)
 +group(439,76,box(-41,-25,82,50,ink,4)+rep(8,i=>box(-35+i*9,-19,5,38,'#6a737c',1))+label(0,52,'Servo BEC'))
 +rep(4,i=>group(533+43*i,80,box(-16,-21,32,43,ink,3,'#8c9597')+disk(11,metal)+disk(5,'#585f64')+box(-12,14,24,3,accent)))+label(596,132,'4 × LX-225')],
 ['03 / Distributed','One drive per joint','Put nerv and veyn in the body. Move each torc to its motor and run a 2+2 harness carrying DC and CAN along the limb. Each joint still has local sensing and USB service.','The proposed 36–60 V operating range is unverified. Terminate CAN at both physical ends. Split the DC feed into separately protected branches if the combined load exceeds a connector or cable rating.',
 ()=>guid('M127 256H262V190H594')+guid('M251 228V116','logic')+guid('M265 116V225M282 80H385V178H594','data')+supply(82,256,'Main pack',true)+board(255,81,'nerv')+board(255,256,'veyn')+rep(2,i=>{const x=412+i*182;return guid('M'+x+' 190v42')+guid('M'+(x-9)+' 178v54','data')+phases(x+21,245,40)+group(x+71,245,disk(24,ink,metal,2)+rot(8,box(-3,-18,6,9,'#c97743',1))+disk(6,metal))+board(x-15,245,'si',.89)+label(x+10,352,'Joint 0'+(i+1))})+label(493,151,'2+2 harness')]
];
blocks.push(['00 / Standalone','USB straight into torc','Start with USB power only. Read the board ID, turn the shaft by hand and plot the angle. The motor rail stays off. A successful read needs no adapter board, nerv or veyn.','For a powered test, isolate the host and use a protected, current-limited DC source with a hardwired disconnect. Verify fault shutdown and provide a path for regenerated energy before loading the motor.',
 ()=>guid('M135 78H360V169','data')+label(257,63,'USB-C')+guid('M126 305H360V211')+phases(418,191,161)+host+supply(94,305,'DC supply',false)+group(-158,-9,stop)+board(360,191,'si',1.6)+motor(623,191)+label(510,161,'U / V / W')]);
let layoutIndex=3;
function layout(i){
 layoutIndex=i;press('modes',[3,0,1,2].indexOf(i));$('logicKey').hidden=i===3;txt('systemsTitle',['Bench with nerv','moth flight layout','A chain of joints','One drive on the bench'][i]);const [tag,head,copy,extra,sketch]=blocks[i];txt('mLabel',tag);txt('mTitle',head);$('mText').innerHTML=copy;$('mExtra').innerHTML=extra;$('layout').innerHTML=sketch();$('aux').hidden=i!==1;attr($('layout'),'aria-label',tag+' / '+head);$('layout').parentNode.scrollLeft=0;
 txt('load',i===3?'Inspect torc ↑':i===2?'Inspect one joint ↑':'Load this stack ↑');
}
wire('modes',i=>layout([3,0,1,2][i]));layout(3);
$('load').onclick=()=>{brain=drive=+(layoutIndex===1);family(layoutIndex!==3);$('pair').checked=$('ribbon').checked=true;select(layoutIndex>=2?'si':'stack');$('picker').scrollIntoView({behavior:reduce.matches?'instant':'smooth'})};
$('bolts').innerHTML=rot(4,group(78.2,0,disk(9.2,'#4b4538','#efac53',1.2)+disk(4,'#101315',metal,1)));
$('detail').innerHTML=path('M68 58H252','#a5541e',28)+rep(8,i=>path('M70 '+(47+i*3.15)+'H250',i%2?'#fda949':'#f57b21',3))
 +path('M68 151C139 116 179 167 252 137','#373d43',10)+path('M68 166C139 131 179 182 252 152',accent,10)
 +rep(2,i=>group(i?252:29,0,box(0,36,39,44,'#ccd0c9',3,'#9c9e95')+box(5,41,29,34,ink,1)+rep(8,j=>box(11,44+j*3.8,17,2,'#eeb771',0))+box(0,124,39,50,'#e68d24',4,'#ba6712')+group(19.5,138,disk(8,ink)+disk(4,metal))+group(19.5,159,disk(8,ink)+disk(4,metal))))
 +label(160,24,'Signal spine')+label(160,196,'Motor DC pair');
function previewCost(i){
 press('lots',i);const qty=i?1000:100,other=i?25.5:36;
 const core=[['driver',1],['enc',1],['mcu',1],['si',6]].reduce((sum,[key,count])=>sum+line(key,count,qty).cost,0);
 const total=(core+other)/.96+2.5,delta=99*.6-total;
 txt('torcCost','$'+total.toFixed(2));txt('torcGM',(100*(1-total/99)).toFixed(1)+'%');
 $('gapLabel').firstChild.nodeValue=delta<0?'Over 40% cost ceiling':'Room to 40% margin';txt('room','$'+Math.abs(delta).toFixed(2));
 txt('modelAssumptions','At $99 direct, 40% gross margin allows $59.40 per good board. This estimate uses $'+core.toFixed(2)+' in catalog parts, $'+other.toFixed(2)+' for other parts, assembly and test, 96% yield and $2.50 for packing and inbound freight. It excludes fulfillment, fees, warranty and development. These are study prices, not current quotes.');
}
wire('lots',previewCost);previewCost(1);
