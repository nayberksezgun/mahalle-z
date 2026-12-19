const fs=require('fs'),vm=require('vm'),path=require('path');
const SRC=process.argv[2];
// ---- fake GL that keeps buffer data ----
let bound=null;
const glTarget={
 createBuffer(){return {data:null}},bindBuffer(t,b){bound=b},bufferData(t,a){if(bound)bound.data=a},
 getShaderParameter(){return true},getProgramParameter(){return true},getUniformLocation(p,n){return {n}},getAttribLocation(){return 0},
 createShader(){return {}},createProgram(){return {}},createTexture(){return {}},getExtension(){return null},
 drawingBufferWidth:390,drawingBufferHeight:844,canvas:null};
const gl=new Proxy(glTarget,{get(t,k){if(k in t)return t[k];if(typeof k==='string'&&/^[A-Z_0-9]+$/.test(k))return 0;return ()=>{}}});
const elStub=()=>new Proxy({style:{},dataset:{},classList:{add(){},remove(){},toggle(){},contains(){return false}},
 getContext:(k)=>k==='2d'?ctx2d:gl,getBoundingClientRect:()=>({left:0,top:0,width:390,height:844,right:390,bottom:844}),
 querySelector:()=>elStub(),querySelectorAll:()=>[],appendChild(){},addEventListener(){},setAttribute(){},getAttribute(){return null},hasAttribute(){return false},remove(){},width:390,height:844,offsetHeight:0},{get(t,k){if(k in t)return t[k];return undefined},set(t,k,v){t[k]=v;return true}});
const ctx2d=new Proxy({},{get(t,k){if(k==='getImageData'||k==='createImageData')return (x,y,w,h)=>({data:new Uint8ClampedArray((w||1)*(h||1)*4),width:w,height:h});if(k==='measureText')return ()=>({width:10});return typeof k==='string'?(t[k]??(()=>{})):undefined},set(t,k,v){t[k]=v;return true}});
const els={};
const document={getElementById:(i)=>els[i]||(els[i]=elStub()),createElement:()=>elStub(),querySelector:()=>elStub(),querySelectorAll:()=>[],addEventListener(){},body:elStub(),documentElement:elStub()};
const g=globalThis;
Object.assign(g,{document,devicePixelRatio:1,innerWidth:390,innerHeight:844,addEventListener(){},requestAnimationFrame(){},
 localStorage:{getItem(){return null},setItem(){},removeItem(){}},Image:function(){},location:{search:'',hash:'',href:''},
 matchMedia:()=>({matches:false,addEventListener(){}}),alert(){},setTimeout:()=>0,setInterval:()=>0,clearInterval(){},indexedDB:undefined});
g.window=g;g.__fs=fs;g.__out=process.env.OUT||'out';g.self=g;
const files=['version.js','tex.js','engine.js','mapov.js','kodlar.js','world.js','isle.js','vehicles.js','nature.js','camps.js','river.js','chars.js','base.js','interior.js','prison.js','region.js','main.js'];
let code='';
for(const f of files){let s=fs.readFileSync(path.join(SRC,f),'utf8');if(f==='main.js'){s=s.replace('setWorldSeed((Math.random()*1e9)|0)','setWorldSeed(+(process.env.SEED||20261216))');s=s.replace(/requestAnimationFrame\(frame\);\s*$/,'');}code+='\n;// FILE '+f+'\n'+s}
code+='\n;'+fs.readFileSync(path.join(__dirname,process.argv[3]||'dump.js'),'utf8');
fs.writeFileSync('/tmp/all.js',code);
vm.runInThisContext(code,{filename:'/tmp/all.js'});
