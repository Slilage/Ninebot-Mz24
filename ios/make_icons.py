from PIL import Image
import os
# Public icon: teal gradient full-bleed + white N, composite from public APK layers
base='/tmp/setota_apk/res'
bg=Image.open(base+'/drawable-xxxhdpi-v4/ic_launcher_background.png').convert('RGB')
fg=Image.open(base+'/drawable-xxxhdpi-v4/ic_launcher_foreground.png').convert('RGBA')
print('bg',bg.size,'fg',fg.size)
S=1024
img=bg.resize((S,S),Image.LANCZOS).convert('RGBA')
# foreground layer is 432 canvas with safe-zone inset; scale to full canvas
img.alpha_composite(fg.resize((S,S),Image.LANCZOS))
img=img.convert('RGB')
out=os.path.join(os.path.dirname(os.path.abspath(__file__)),'icons')
os.makedirs(out,exist_ok=True)
img.save(os.path.join(out,'AppIcon1024.png'))
sizes={'AppIcon20x20@2x':40,'AppIcon20x20@3x':60,'AppIcon29x29@2x':58,'AppIcon29x29@3x':87,
 'AppIcon40x40@2x':80,'AppIcon40x40@3x':120,'AppIcon60x60@2x':120,'AppIcon60x60@3x':180,
 'AppIcon76x76':76,'AppIcon76x76@2x':152,'AppIcon83.5x83.5@2x':167}
for name,s in sizes.items():
    img.resize((s,s),Image.LANCZOS).save(os.path.join(out,name+'.png'))
print('icons done')
