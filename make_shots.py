import os, re, subprocess, sys

CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
src = open('index.html', encoding='utf-8').read()
os.makedirs('.prev', exist_ok=True)

def shoot(name, setup, frames=20, extra=''):
    js = src
    js = js.replace('function loop(now) {', 'let __fr = 0;\nfunction loop(now) {\n  if (__fr++ > %d) return 0;' % frames, 1)
    js = js.replace('requestAnimationFrame(loop);\n</script>', setup + '\nrequestAnimationFrame(loop);\n</script>', 1)
    js = js.replace('</script>', extra + '\n</script>', 1)
    path = os.path.join('.prev', 'x.html')
    open(path, 'w', encoding='utf-8').write(js)
    url = 'file:///' + os.path.abspath(path).replace('\\', '/')
    out = os.path.abspath('.prev/%s.png' % name)
    udd = 'C:/tmp/cp_' + name
    cmd = [CHROME, '--headless=new', '--no-sandbox', '--disable-gpu', '--disable-dev-shm-usage',
           '--user-data-dir=' + udd, '--window-size=1280,720',
           '--screenshot=' + out, '--virtual-time-budget=3500', url]
    subprocess.run(cmd, capture_output=True)
    print(name, os.path.getsize(out))

shoot('menu', "game.screen='menu';")
shoot('levelselect', "game.screen='levelselect'; game.levelSel=2;")
shoot('howto', "game.overlay={type:'howto'};")
shoot('belajar', "game.overlay={type:'belajar'};")
shoot('settings', "game.overlay={type:'settings'};")
shoot('lvl1portal', "game.screen='menu'; startLevel(1,true); game.narration=null; game.player.x=4060; game.camX=3120; game.portalActive=true;", frames=30)
shoot('lvl2portal', "game.screen='menu'; startLevel(2,true); game.narration=null; game.player.x=4500; game.camX=3560; game.portalActive=true;", frames=30)
shoot('lvl3arena', "game.screen='menu'; startLevel(3,true); game.narration=null; game.player.x=4420; game.camX=3760; game.boss.arena=true; game.orbs=[]; spawnQuestionOrbs();", frames=30)
shoot('lvl3far', "game.screen='menu'; startLevel(3,true); game.narration=null; game.player.x=3600; game.camX=2960;", frames=30)
shoot('bossdamage', "game.screen='menu'; startLevel(3,true); game.narration=null; game.player.x=4050; game.camX=3400; game.boss.arena=true; addCorrect();", frames=30)
shoot('run', "game.screen='menu'; startLevel(1,true); game.narration=null; game.player.x=600; game.camX=100; keys['ArrowRight']=true;", frames=45)
shoot('run2', "game.screen='menu'; startLevel(1,true); game.narration=null; game.player.x=600; game.camX=100; keys['ArrowRight']=true;", frames=50)
