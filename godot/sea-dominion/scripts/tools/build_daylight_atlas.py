from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
import json,numpy as np
p=Path(__file__).resolve().parents[2]
n=2048
w,h=n,n//2
source=json.loads((p/'data/world_land.json').read_text())
mask=Image.new('L',(w,h));d=ImageDraw.Draw(mask)
for ring in source:
 d.polygon([(x/360*w,y/180*h) for x,y in ring],fill=255)
for loc in [(104,35),(78,23),(115,58),(-95,45),(18,52),(133,-24),(0,-30)]:
 x,y=loc
 is_land=mask.getpixel((round((x+180)/360*w),round((90-y)/180*h)))>0
 assert is_land==(loc!=(0,-30)),loc
rng=np.random.default_rng(941)
def noise(res):
 a=Image.fromarray(rng.integers(0,255,(res//2,res),np.uint8))
 return np.asarray(a.resize((w,h),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5
land=np.asarray(mask,dtype=np.float32)/255.
shore=np.asarray(mask.filter(ImageFilter.GaussianBlur(9)),dtype=np.float32)/255.
coast=np.asarray(mask.filter(ImageFilter.GaussianBlur(2)),dtype=np.float32)/255.
lon,lat=np.meshgrid(np.linspace(-180,180,w),np.linspace(90,-90,h))
paper=(noise(40)*11+noise(146)*7+noise(420)*4+noise(1450)*2.4)
ocean=np.stack([21+35*shore+13*coast,64+74*shore+23*coast,94+67*shore+17*coast],-1)
polar=np.clip((abs(lat)-54)/30,0,1)
ocean+=polar[...,None]*np.array([13,13,11])
# Smooth tinted shading for readability, not a topographic or political data layer.
legacy=Image.open(p/'assets/chart/legacy-relief.png').convert('L').resize((w,h))
rel=(np.asarray(legacy,dtype=np.float32)-130)/8
arid=np.clip(np.exp(-((lat-29)/12)**2)*(.7+noise(25)*.31),0,1)
terrain=np.stack([127+51*arid+37*polar,151+16*arid+33*polar,102+24*arid+44*polar],-1)
terrain+=((paper+rel*1.7)+8*(1-coast))[...,None]
rgb=ocean*(1-land[...,None])+terrain*land[...,None]
rgb+=(paper*.75 + np.sin(np.indices((h,w))[0]*.30+noise(70)*1.1)*.65)[...,None]
img=Image.fromarray(np.uint8(np.clip(rgb,0,255)),'RGB')
img.save(p/'assets/chart/daylight-atlas.webp',format='webp',quality=87,method=6)
