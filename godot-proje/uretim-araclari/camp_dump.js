const sp=baseSpec(CUR_KEY);
console.log('CAMPSPEC',JSON.stringify(sp.camp),'START_KEY',START_KEY,'CUR',CUR_KEY);
console.log('CAPT',JSON.stringify(CAPT.map(q=>({id:q.id,nm:q.nm,x:+q.x.toFixed(2),z:+q.z.toFixed(2),fx:q.fx,fz:q.fz,tool:q.tool,g:q.look&&q.look.g,sk:q.look&&q.look.skin,hr:q.look&&q.look.hair,hi:q.look&&q.look.hi}))));
console.log('PLAYER',JSON.stringify([player.x,player.z]),'CRATE',JSON.stringify(START_CRATE),'PATH0',JSON.stringify(PATH&&PATH[0]),'PC',JSON.stringify(sp.pc));
