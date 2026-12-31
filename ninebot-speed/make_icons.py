"""亮色 Logo 图标：源图 icon_bright_source.png（仪表弧线+三层速度箭头，
白/浅蓝底、青→蓝渐变，2027-01-01 用户要求 Logo 亮色+新开屏）。
出各密度 PNG/圆形 + drawable-nodpi 前景图（自适应图标 inset 14dp，
背景 #EAF5FF）+ 开屏 logo_bright.png（透明底标志 1024px，
源 ~/workspace/ninebot-v293-brightlogo/logo_emblem_transparent_1024.png）。
旧黑底 form-3 源图 icon_source.webp 已弃用，不要再生成黑图标。"""
from PIL import Image, ImageDraw
import os, shutil

DENSITIES={'mdpi':48,'hdpi':72,'xhdpi':96,'xxhdpi':144,'xxxhdpi':192}
if __name__=='__main__':
    here=os.path.dirname(os.path.abspath(__file__))
    icon=Image.open(os.path.join(here,'icon_bright_source.png')).convert('RGB')
    res=os.path.join(here,'app','src','main','res')
    for name,size in DENSITIES.items():
        out=os.path.join(res,'mipmap-'+name); os.makedirs(out,exist_ok=True)
        icon.resize((size,size),Image.LANCZOS).save(os.path.join(out,'ic_launcher.png'))
        ss=4; mask=Image.new('L',(size*ss,size*ss),0)
        ImageDraw.Draw(mask).ellipse([0,0,size*ss,size*ss],fill=255)
        rnd=Image.new('RGBA',(size,size),(0,0,0,0))
        rnd.paste(icon.resize((size,size),Image.LANCZOS),(0,0),mask.resize((size,size),Image.LANCZOS))
        rnd.save(os.path.join(out,'ic_launcher_round.png'))
    nodpi=os.path.join(res,'drawable-nodpi'); os.makedirs(nodpi,exist_ok=True)
    emblem=os.path.expanduser('~/workspace/ninebot-v293-brightlogo/logo_emblem_transparent_1024.png')
    Image.open(emblem).convert('RGBA').resize((432,432),Image.LANCZOS).save(
        os.path.join(nodpi,'ic_launcher_art.png'))
    shutil.copyfile(emblem, os.path.join(nodpi,'logo_bright.png'))
    print('bright icons done')
