{const fs=__fs;const gs=fs.readFileSync(process.argv[2]+'/game.js','utf8');const m=gs.match(/^const REC=(\{[\s\S]*?\});\s*$/m);
fs.writeFileSync(__out+'/rec.json',JSON.stringify((new Function('return '+m[1]))()));console.log('rec ok',!!m)}
