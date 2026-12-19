import asyncio,sys,json
from playwright.async_api import async_playwright
d=json.load(open('/home/claude/exp/out/sessiz_vadi.json'))
x,z=72.771,131.789
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--allow-file-access-from-files'])
        pg=await b.new_page(viewport={'width':390,'height':844},device_scale_factor=1)
        msgs=[]
        pg.on('console',lambda m:msgs.append(m.text))
        pg.on('pageerror',lambda e:msgs.append('ERR '+str(e)))
        await pg.goto(f'file:///mnt/user-data/uploads/Mahalle%20Z/oyun/index.html?gez={d["key"]},{x},{z}')
        await pg.wait_for_timeout(9000);await pg.evaluate('document.querySelectorAll(".bub,#banner,#tip").forEach(e=>e.remove())')
        await pg.screenshot(path='/tmp/w_ring.png')
        info=await pg.evaluate('''()=>{const r=[];document.querySelectorAll('body *').forEach(e=>{if(e.children.length===0&&/^(Dal|Taş)$/.test((e.textContent||'').trim()))r.push(e.outerHTML.slice(0,300)+' PARENT '+e.parentNode.outerHTML.slice(0,200)+' GP '+(e.parentNode.parentNode&&e.parentNode.parentNode.tagName))});return r.slice(0,5).join(' | ')}''')
        print('LAB',info)
        print('\n'.join(msgs[-15:]))
        await b.close()
asyncio.run(main())
