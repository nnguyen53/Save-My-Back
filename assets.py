from PIL import Image, ImageDraw
import math,wave,struct
im=Image.new('RGBA',(256,256))
d=ImageDraw.Draw(im)
d.rounded_rectangle((0,0,255,255),60,'#24371d')
for i in range(10):
 x=81+16*math.sin(i*.68)
 y=39+i*20
 d.ellipse((x-8,y-8,x+8,y+8),'#f7fee4')
for i in range(91):
 a=math.sin(i*math.pi/90)**.7*25
 d.line((120+i-a,145-i-a,120+i+a,145-i+a),'#c1ee78',3)
d.line((111,155,188,78),'#24371d',5)
im.save('icon.ico')
with wave.open('chime.wav','wb') as w:
 w.setparams((1,2,44100,0,'NONE',''))
 def note(t,f):
  return 0 if t<0 else (1-math.exp(-t*75))*math.exp(-1.75*t)*math.sin(2*math.pi*f*t)
 w.writeframes(b''.join(struct.pack('<h',int(9400*min(1,(4-i/44100)*4)*sum(note(i/44100-j*.28,f) for j,f in enumerate([523.25,659.25,784,1046.5])))) for i in range(44100*4)))
