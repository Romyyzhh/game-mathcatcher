import os, subprocess

CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
src = open('index.html', encoding='utf-8').read()


def shoot(name, setup, frames=10):
    js = src
    js = js.replace('function loop(now) {', 'let __fr = 0;\nfunction loop(now) {\n  if (__fr++ > %d) return 0;' % frames, 1)
    js = js.replace('requestAnimationFrame(loop);\n</script>', setup + '\nrequestAnimationFrame(loop);\n</script>', 1)
    path = os.path.join('.prev', 'x.html')
    open(path, 'w', encoding='utf-8').write(js)
    url = 'file:///' + os.path.abspath(path).replace('\\', '/')
    out = os.path.abspath('.prev/%s.png' % name)
    cmd = [CHROME, '--headless=new', '--no-sandbox', '--disable-gpu', '--disable-dev-shm-usage',
           '--user-data-dir=C:/tmp/cp_' + name, '--window-size=1280,720',
           '--screenshot=' + out, '--virtual-time-budget=3000', url]
    subprocess.run(cmd, capture_output=True)
    print(name, os.path.getsize(out))


base = ("game.screen='menu'; game.boss={x:300,y:600,hp:8,max:8,flash:0,dying:0,cast:0,arena:true}; "
        "render=function(){ctx.clearRect(0,0,1280,720);ctx.fillStyle='#000';ctx.fillRect(0,0,1280,720);"
        "drawKing(ctx,300,600,5,false,1.15);};")
shoot('boss_idle', base)
shoot('boss_cast', "game.screen='menu'; game.boss={x:300,y:600,hp:8,max:8,flash:0,dying:0,cast:0.3,arena:true}; "
        "render=function(){ctx.clearRect(0,0,1280,720);ctx.fillStyle='#000';ctx.fillRect(0,0,1280,720);"
        "drawKing(ctx,300,600,5,false,1.15);};")
shoot('boss_hurt', "game.screen='menu'; game.boss={x:300,y:600,hp:8,max:8,flash:0.3,dying:0,cast:0,arena:true}; "
        "render=function(){ctx.clearRect(0,0,1280,720);ctx.fillStyle='#000';ctx.fillRect(0,0,1280,720);"
        "drawKing(ctx,300,600,5,true,1.15);};")
shoot('boss_dying', "game.screen='menu'; game.boss={x:300,y:600,hp:0,max:8,flash:0,dying:0.6,cast:0,arena:true}; "
        "render=function(){ctx.clearRect(0,0,1280,720);ctx.fillStyle='#000';ctx.fillRect(0,0,1280,720);"
        "drawKing(ctx,300,600,5,false,1.15);};")
