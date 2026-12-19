const out=__out+'/icons';__fs.mkdirSync(out,{recursive:true});
const ids=Object.keys(ITEMS).concat(Object.keys(TOOLS||{}));
let n=0,bad=[];
for(const id of ids){let s='';try{s=icon(id)}catch(e){bad.push(id+':'+e.message);continue}
 if(!s){bad.push(id);continue}
 if(!/<svg/.test(s))s='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'+s+'</svg>';
 s=s.replace(/<svg(?![^>]*xmlns)/,'<svg xmlns="http://www.w3.org/2000/svg"');
 __fs.writeFileSync(out+'/'+id+'.svg',s);n++}
console.log('ICONS',n,'bad',bad.join(','));
