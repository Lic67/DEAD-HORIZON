<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>DEAD HORIZON</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#101318;color:#e5e7eb;font-family:Arial,sans-serif}
header{background:#1b2028;padding:22px;text-align:center;border-bottom:2px solid #8b2525}
h1{margin:0;color:#d64545;letter-spacing:3px}
header p{color:#9ca3af}
main{max-width:750px;margin:auto;padding:15px}
.panel{background:#1b2028;border:1px solid #303742;border-radius:12px;padding:16px;margin:12px 0}
h2{margin-top:0;color:#e5e7eb}
.stats{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.stat{background:#252c35;padding:12px;border-radius:8px}
.bar{height:9px;background:#353b45;border-radius:8px;margin-top:8px;overflow:hidden}
.fill{height:100%;background:#56a56c}
button{width:100%;padding:14px;margin:5px 0;background:#343d48;color:white;border:0;border-radius:8px;font-size:16px}
button:active{background:#526170}
.actions{display:grid;grid-template-columns:1fr 1fr;gap:8px}
#log{height:230px;overflow:auto;background:#101318;padding:12px;border-radius:8px;color:#b8c1cb;line-height:1.5}
.item{padding:8px;border-bottom:1px solid #353b45}
.small{color:#9ca3af;font-size:13px}
</style>
</head>

<body>
<header>
<h1>DEAD HORIZON</h1>
<p>GREYHAVEN · 6 МЕСЯЦЕВ ПОСЛЕ КАТАСТРОФЫ</p>
</header>

<main>
<div class="panel">
<h2>Выживший</h2>
<input id="name" placeholder="Имя персонажа"
style="width:100%;padding:12px;background:#252c35;color:white;border:0;border-radius:8px"
onchange="save()">
<p id="day">День 1</p>
<div class="stats">
<div class="stat">❤️ Здоровье <span id="hp"></span><div class="bar"><div class="fill" id="hpbar"></div></div></div>
<div class="stat">🍖 Голод <span id="food"></span><div class="bar"><div class="fill" id="foodbar"></div></div></div>
<div class="stat">💧 Жажда <span id="water"></span><div class="bar"><div class="fill" id="waterbar"></div></div></div>
<div class="stat">⚡ Выносливость <span id="energy"></span><div class="bar"><div class="fill" id="energybar"></div></div></div>
</div>
</div>

<div class="panel">
<h2>📍 Greyhaven</h2>
<p id="location">Заброшенный район</p>
<p class="small">Исследуй улицы, ищи ресурсы и старайся выжить.</p>
<div class="actions">
<button onclick="explore()">🔎 Исследовать</button>
<button onclick="rest()">🛏 Отдыхать</button>
<button onclick="eat()">🍖 Поесть</button>
<button onclick="drink()">💧 Выпить</button>
</div>
</div>

<div class="panel">
<h2>🎒 Инвентарь</h2>
<div id="inventory"></div>
</div>

<div class="panel">
<h2>📜 Журнал событий</h2>
<div id="log"></div>
</div>

<div class="panel">
<button onclick="resetGame()" style="background:#702b2b">Начать заново</button>
</div>
</main>

<script>
let s=JSON.parse(localStorage.getItem("deadHorizon"))||{
name:"",day:1,hp:100,food:80,water:80,energy:100,
items:{"Вода":2,"Консервы":3,"Аптечка":1,"Патроны":30,"Фонарик":1}
};

function save(){
localStorage.setItem("deadHorizon",JSON.stringify(s));
render();
}

function log(t){
let l=document.getElementById("log");
l.innerHTML="<div>"+t+"</div>"+l.innerHTML;
}

function clamp(v){return Math.max(0,Math.min(100,v))}

function render(){
document.getElementById("name").value=s.name;
document.getElementById("day").innerText="День "+s.day;
document.getElementById("hp").innerText=s.hp+"/100";
document.getElementById("food").innerText=s.food+"/100";
document.getElementById("water").innerText=s.water+"/100";
document.getElementById("energy").innerText=s.energy+"/100";
["hp","food","water","energy"].forEach(k=>{
document.getElementById(k+"bar").style.width=s[k]+"%";
});
document.getElementById("inventory").innerHTML=
Object.entries(s.items).map(([k,v])=>
`<div class="item">${k} — ${v}</div>`).join("");
}

function addItem(n,q=1){
s.items[n]=(s.items[n]||0)+q;
}

function removeItem(n,q=1){
if((s.items[n]||0)<q)return false;
s.items[n]-=q;
if(s.items[n]<=0)delete s.items[n];
return true;
}

function explore(){
if(s.energy<15){log("Ты слишком устал, чтобы исследовать.");return;}
s.energy-=15;
s.food-=5;
s.water-=7;
let r=Math.random();

if(r<0.35){
let loot=["Вода","Консервы","Бинты","Патроны","Батарейки","Спирт","Древесина"];
let x=loot[Math.floor(Math.random()*loot.length)];
addItem(x,x==="Патроны"?10:1);
log("Ты обыскал заброшенное здание. Найдено: "+x+"!");
}
else if(r<0.65){
s.hp-=15;
log("⚠️ На улице появился заражённый! Ты получил 15 урона.");
}
else if(r<0.85){
addItem("Консервы",1);
addItem("Вода",1);
log("Ты нашёл небольшой запас припасов.");
}
else{
s.energy-=10;
log("Пустые здания. Ничего полезного не найдено.");
}
check();
save();
}

function rest(){
s.day++;
s.energy=clamp(s.energy+50);
s.food=clamp(s.food-15);
s.water=clamp(s.water-20);
log("Наступил новый день. Ты немного отдохнул.");
check();
save();
}

function eat(){
if(removeItem("Консервы")){
s.food=clamp(s.food+30);
log("Ты съел консервы.");
}else log("У тебя нет еды.");
save();
}

function drink(){
if(removeItem("Вода")){
s.water=clamp(s.water+35);
log("Ты выпил воду.");
}else log("У тебя нет воды.");
save();
}

function check(){
if(s.food<=0)s.hp-=5;
if(s.water<=0)s.hp-=10;
s.hp=clamp(s.hp);
if(s.hp<=0){
log("☠️ Ты погиб. Greyhaven поглотил тебя.");
}
}

function resetGame(){
if(confirm("Начать новую игру? Весь прогресс будет удалён.")){
localStorage.removeItem("deadHorizon");
location.reload();
}
}

document.getElementById("name").addEventListener("input",e=>{
s.name=e.target.value;
save();
});

render();
log("Ты просыпаешься в заброшенном убежище. Шесть месяцев назад мир рухнул. Твоя история начинается.");
</script>
</body>
</html>