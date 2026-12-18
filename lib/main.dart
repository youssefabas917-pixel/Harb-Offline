<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<title>Harb Offline</title>
<style>
*{margin:0;padding:0;box-sizing:border-box;touch-action:none}
body{background:#0f1f0f;color:#fff;font-family:Arial;overflow:hidden}
#menu{position:fixed;inset:0;background:#142a14;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:12px;z-index:10;padding:20px;text-align:center}
#menu h1{font-size:38px;color:#ffcc00}
.mapBtn{width:92%;max-width:320px;padding:13px;background:#222;border:2px solid #555;border-radius:12px;color:#fff;font-size:17px}
.mapBtn.active{border-color:#ffcc00;background:#3a3400}
#start{padding:15px 50px;background:#ffcc00;color:#000;border:none;border-radius:12px;font-size:22px;font-weight:bold}
#hud{position:fixed;top:0;left:0;right:0;padding:8px;display:none;justify-content:space-between;z-index:5;font-weight:bold;background:rgba(0,0,0,.6);font-size:14px}
#game{width:100vw;height:100vh;display:none;background:#3a7a3a}
#joy{position:fixed;bottom:20px;right:20px;width:110px;height:110px;background:rgba(255,255,255,.2);border-radius:50%;border:2px solid #fff;display:none;z-index:6}
#knob{position:absolute;width:50px;height:50px;background:#fff;border-radius:50%;left:30px;top:30px}
#fire{position:fixed;bottom:35px;left:20px;width:85px;height:85px;background:#e53935;border-radius:50%;border:none;color:#fff;font-size:18px;font-weight:bold;display:none;z-index:6}
#pick{position:fixed;bottom:135px;left:20px;padding:11px 16px;background:#ffcc00;color:#000;border:none;border-radius:10px;font-weight:bold;display:none;z-index:6}
#msg{position:fixed;top:40%;left:50%;transform:translate(-50%,-50%);font-size:26px;font-weight:bold;text-shadow:0 2px 5px #000;display:none;z-index:7;text-align:center}
</style>
</head>
<body>
<div id="menu">
<h1>🔥 HARB OFFLINE 🔥</h1>
<p>اختار الخريطة</p>
<button class="mapBtn active" onclick="selectMap(100,this)">🗺️ إرانغل - 100 لاعب</button>
<button class="mapBtn" onclick="selectMap(50,this)">🌲 ليفيك - 50 لاعب</button>
<button class="mapBtn" onclick="selectMap(50,this)">🏝️ سانهوك - 50 لاعب</button>
<p>M416 - AKM - Kar98 - AWM - UMP - UZI - S12K - DP28 - P92</p>
<button id="start" onclick="startGame()">ابدأ الحرب ▶</button>
</div>
<div id="hud"><span id="hp">❤️ 100</span><span id="alive">👥 100</span><span id="weapon">🔫 P92</span><span id="kills">💀 0</span></div>
<canvas id="game"></canvas>
<div id="joy"><div id="knob"></div></div>
<button id="fire">🔥 ضرب</button>
<button id="pick" onclick="pickup()">خد السلاح</button>
<div id="msg"></div>
<script>
let total=100, playing=false;
let canvas=document.getElementById('game'), ctx=canvas.getContext('2d');
let player={x:600,y:600,hp:100,weapon:'P92',kills:0};
let bots=[], loots=[], bullets=[];
let zone={x:600,y:600,r:900};
let joyX=0, joyY=0;
const weapons={'P92':20,'M416':32,'AKM':38,'Kar98':75,'AWM':100,'UMP45':28,'UZI':25,'S12K':18,'DP-28':45,'M24':80};
function selectMap(n,btn){ total=n; document.querySelectorAll('.mapBtn').forEach(b=>b.classList.remove('active')); btn.classList.add('active'); }
function startGame(){
 document.getElementById('menu').style.display='none';
 document.getElementById('hud').style.display='flex';
 document.getElementById('joy').style.display='block';
 document.getElementById('fire').style.display='block';
 canvas.style.display='block'; canvas.width=innerWidth; canvas.height=innerHeight;
 player={x:600,y:600,hp:100,weapon:'P92',kills:0};
 bots=[]; loots=[]; bullets=[]; zone={x:600,y:600,r:900};
 let names=Object.keys(weapons);
 for(let i=0;i<total-1;i++) bots.push({x:Math.random()*1400,y:Math.random()*1400,hp:100,alive:true});
 for(let i=0;i<50;i++) loots.push({x:Math.random()*1400,y:Math.random()*1400,weapon:names[Math.floor(Math.random()*names.length)],taken:false});
 playing=true; loop();
}
function loop(){
 if(!playing) return;
 // حركة بالجويستيك
 player.x+=joyX*4; player.y+=joyY*4;
 player.x=Math.max(0,Math.min(1400,player.x)); player.y=Math.max(0,Math.min(1400,player.y));
 // زون
 zone.r=Math.max(130,zone.r-0.12);
 if(Math.hypot(player.x-zone.x,player.y-zone.y)>zone.r) player.hp-=0.12;
 // بوتات
 bots.forEach(b=>{
  if(!b.alive) return;
  b.x+=(Math.random()-0.5)*3; b.y+=(Math.random()-0.5)*3;
  let d=Math.hypot(b.x-player.x,b.y-player.y);
  if(d<260 && Math.random()<0.015) player.hp-=6;
 });
 // طلقات
 bullets.forEach(b=>{ b.x+=b.vx; b.y+=b.vy; b.life--; });
 bullets=bullets.filter(b=>b.life>0);
 bullets.forEach(b=>{
  bots.forEach(bot=>{
   if(bot.alive && Math.hypot(bot.x-b.x,bot.y-b.y)<24){
    bot.hp-=weapons[player.weapon]; b.life=0;
    if(bot.hp<=0){ bot.alive=false; player.kills++; showMsg('قتلت واحد! 💀'); }
   }
  });
 });
 if(player.hp<=0){ endGame(false); return; }
 if(bots.filter(b=>b.alive).length==0){ endGame(true); return; }
 draw(); updateHUD();
 let near=loots.find(l=>!l.taken && Math.hypot(l.x-player.x,l.y-player.y)<40);
 let pb=document.getElementById('pick');
 pb.style.display=near?'block':'none';
 if(near) pb.textContent='خد '+near.weapon;
 requestAnimationFrame(loop);
}
function draw(){
 ctx.fillStyle='#3f7a3a'; ctx.fillRect(0,0,canvas.width,canvas.height);
 let ox=canvas.width/2-player.x, oy=canvas.height/2-player.y;
 // حدود الخريطة
 ctx.strokeStyle='#ffcc00'; ctx.lineWidth=4; ctx.strokeRect(ox,oy,1400,1400);
 // زون
 ctx.beginPath(); ctx.arc(zone.x+ox,zone.y+oy,zone.r,0,Math.PI*2); ctx.strokeStyle='#fff'; ctx.lineWidth=3; ctx.stroke();
 // لوت
 loots.forEach(l=>{ if(l.taken) return; ctx.fillStyle='#ffcc00'; ctx.fillRect(l.x+ox-13,l.y+oy-13,26,26); ctx.fillStyle='#000'; ctx.font='bold 10px Arial'; ctx.fillText(l.weapon,l.x+ox-16,l.y+oy+3); });
 // بوتات
 bots.forEach(b=>{ if(!b.alive) return; ctx.fillStyle='#e53935'; ctx.beginPath(); ctx.arc(b.x+ox,b.y+oy,14,0,Math.PI*2); ctx.fill(); });
 // طلقات - دي اللي كانت ناقصة
 bullets.forEach(b=>{ ctx.fillStyle='#ffff00'; ctx.beginPath(); ctx.arc(b.x+ox,b.y+oy,5,0,Math.PI*2); ctx.fill(); });
 // اللاعب
 ctx.fillStyle='#2196f3'; ctx.beginPath(); ctx.arc(canvas.width/2,canvas.height/2,17,0,Math.PI*2); ctx.fill();
 ctx.fillStyle='#fff'; ctx.font='bold 12px Arial'; ctx.fillText('انت',canvas.width/2-11,canvas.height/2-24);
}
function updateHUD(){
 document.getElementById('hp').textContent='❤️ '+Math.max(0,Math.floor(player.hp));
 document.getElementById('alive').textContent='👥 '+(bots.filter(b=>b.alive).length+1);
 document.getElementById('weapon').textContent='🔫 '+player.weapon;
 document.getElementById('kills').textContent='💀 '+player.kills;
}
function showMsg(t){ let m=document.getElementById('msg'); m.textContent=t; m.style.display='block'; setTimeout(()=>m.style.display='none',1000); }
function shoot(){
 let target=null, best=999;
 bots.forEach(b=>{ if(!b.alive) return; let d=Math.hypot(b.x-player.x,b.y-player.y); if(d<450 && d<best){best=d; target=b;} });
 if(!target){ showMsg('مفيش حد قريب!'); return; }
 let dx=(target.x-player.x)/best, dy=(target.y-player.y)/best;
 bullets.push({x:player.x,y:player.y,vx:dx*20,vy:dy*20,life:30});
}
document.getElementById('fire').addEventListener('click',shoot);
function pickup(){
 let near=loots.find(l=>!l.taken && Math.hypot(l.x-player.x,l.y-player.y)<40);
 if(near){ near.taken=true; player.weapon=near.weapon; showMsg('اخدت '+near.weapon+' ✅'); }
}
function endGame(win){
 playing=false; showMsg(win?'🏆 كسبت الحرب!':'💀 مت.. حاول تاني');
 setTimeout(()=>{ document.getElementById('menu').style.display='flex'; document.getElementById('hud').style.display='none'; document.getElementById('joy').style.display='none'; document.getElementById('fire').style.display='none'; canvas.style.display='none'; },2200);
}
// جويستيك شغال لمس وماوس
let joy=document.getElementById('joy'), knob=document.getElementById('knob'), drag=false;
function moveJoy(e){
 if(!drag) return; let p=e.touches?e.touches[0]:e; let r=joy.getBoundingClientRect();
 let dx=p.clientX-(r.left+55), dy=p.clientY-(r.top+55);
 dx=Math.max(-30,Math.min(30,dx)); dy=Math.max(-30,Math.min(30,dy));
 knob.style.left=(30+dx)+'px'; knob.style.top=(30+dy)+'px';
 joyX=dx/30; joyY=dy/30;
}
joy.addEventListener('touchstart',e=>{drag=true; moveJoy(e);});
joy.addEventListener('touchmove',e=>{e.preventDefault(); moveJoy(e);},{passive:false});
joy.addEventListener('touchend',()=>{drag=false; joyX=0; joyY=0; knob.style.left='30px'; knob.style.top='30px';});
joy.addEventListener('mousedown',e=>{drag=true; moveJoy(e);});
addEventListener('mousemove',moveJoy);
addEventListener('mouseup',()=>{drag=false; joyX=0; joyY=0; knob.style.left='30px'; knob.style.top='30px';});
addEventListener('keydown',e=>{
 if(e.key=='w') player.y-=15; if(e.key=='s') player.y+=15; if(e.key=='a') player.x-=15; if(e.key=='d') player.x+=15; if(e.key==' ') shoot();
});
</script>
</body>
</html>