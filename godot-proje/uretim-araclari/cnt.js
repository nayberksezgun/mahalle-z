__fs.writeFileSync('/tmp/web_cnt.json',JSON.stringify({items:Object.keys(ITEMS),rec:RECIPES.map(r=>r.id),tools:Object.keys(typeof TOOLS!=='undefined'?TOOLS:{})}));
