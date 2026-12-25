extends RefCounted
## Web'de döngülü sesler (müzik, ortam) tarayıcının kendi çözücüsüyle çalınır: çözme ana işi durdurmaz,
## yalnız duyulan ses bellekte tutulur, döngü dikişsizdir. (Godot'nun örnek kipi her sesi açılışta belleğe açıyordu: 157 MB.)
const JS := """
(function(){
if(window.mzDongu)return;
var A=window.AudioContext||window.webkitAudioContext;if(!A)return;
var c=new A(),K={},O=window.OfflineAudioContext||window.webkitOfflineAudioContext;
function ac(){if(c.state!=='running'&&!document.hidden)c.resume()}
['pointerdown','pointerup','touchend','keydown','click'].forEach(function(e){document.addEventListener(e,ac,{capture:true,passive:true})});
document.addEventListener('visibilitychange',function(){if(document.hidden)c.suspend();else c.resume()});
window.mzDongu={
ver:function(ad,b64,bas,son){
 if(K[ad])return;
 var k=K[ad]={g:c.createGain(),v:0,b:0};k.g.gain.value=0;k.g.connect(c.destination);
 var s=atob(b64),n=s.length,u=new Uint8Array(n);for(var i=0;i<n;i++)u[i]=s.charCodeAt(i);
 var o=c;try{o=new O(2,1,32000)}catch(e){}
 var p=o.decodeAudioData(u.buffer,function(b){
  if(K[ad]!==k)return;
  k.b=b.length*b.numberOfChannels*4;k.s=c.createBufferSource();k.s.buffer=b;k.s.loop=true;
  if(son>0){k.s.loopStart=bas;k.s.loopEnd=bas+son}
  k.s.connect(k.g);k.s.start(0,bas)
 },function(){k.hata=1});
 if(p&&p.catch)p.catch(function(){})
},
ses:function(ad,v){var k=K[ad];if(k){k.v=v;k.g.gain.setTargetAtTime(v,c.currentTime,0.05)}},
at:function(ad){var k=K[ad];if(k){try{if(k.s){k.s.stop();k.s.disconnect()}}catch(e){}k.g.disconnect();delete K[ad]}},
durum:function(){var r={};for(var a in K)r[a]=[K[a].v,K[a].b,!!K[a].s,!!K[a].hata];return JSON.stringify([c.state,r])}
}})()
"""
var j   # tarayıcıdaki mzDongu


func kur() -> bool:
	JavaScriptBridge.eval(JS, true)
	j = JavaScriptBridge.get_interface("mzDongu")
	return j != null


func ver(ad: String, s: AudioStreamMP3, bas: float, son: float) -> void:
	j.ver(ad, Marshalls.raw_to_base64(s.data), bas, son)


func ses(ad: String, v: float) -> void:
	j.ses(ad, v)


func at(ad: String) -> void:
	j.at(ad)
