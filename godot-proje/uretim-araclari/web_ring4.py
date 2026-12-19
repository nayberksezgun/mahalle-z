import asyncio,sys,json
from playwright.async_api import async_playwright
d=json.load(open('/home/claude/exp/out/sessiz_vadi.json'))
x,z=72.082,131.201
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
        print('\n'.join(msgs[-15:]))
        await b.close()
asyncio.run(main())
