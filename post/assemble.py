"""Assemble 11 Roblox Studio captures into a captioned vertical short."""
import argparse,json,subprocess
from pathlib import Path
def run(args,**kw): subprocess.run([str(x) for x in args],check=True,**kw)
def stamp(s):
    ms=round(max(0,s)*1000); h,ms=divmod(ms,3600000); m,ms=divmod(ms,60000); sec,ms=divmod(ms,1000)
    return f'{h}:{m:02}:{sec:02}.{ms//10:02}'
def main():
    p=argparse.ArgumentParser(); p.add_argument('--capture-dir',type=Path,required=True); p.add_argument('--voice',type=Path,required=True); p.add_argument('--words',type=Path,required=True); p.add_argument('--out',type=Path,required=True); a=p.parse_args()
    caps=sorted(a.capture_dir.glob('*.mp4'),key=lambda x:int(x.stem))
    if len(caps)!=11 or [int(x.stem) for x in caps]!=list(range(1,12)): raise SystemExit('Need 01.mp4 through 11.mp4')
    words=json.loads(a.words.read_text(encoding='utf-8')); assert all({'text','start','end'}<=w.keys() for w in words)
    out=a.out.resolve(); work=out.parent/'edit_work'; work.mkdir(exist_ok=True,parents=True); normalized=[]
    for i,cap in enumerate(caps,1):
        dest=work/f'{i:02}.mp4'; run(['ffmpeg','-y','-v','error','-i',cap,'-vf','scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=30,setsar=1','-an','-c:v','libx264','-preset','medium','-crf','17','-pix_fmt','yuv420p',dest]); normalized.append(dest)
    listing=work/'concat.txt'; listing.write_text(''.join(f"file '{x.as_posix()}'\n" for x in normalized),encoding='utf-8')
    run(['ffmpeg','-y','-v','error','-f','concat','-safe','0','-i',listing,'-c','copy',work/'picture.mp4'])
    header='''[Script Info]\nScriptType: v4.00+\nPlayResX: 1080\nPlayResY: 1920\nWrapStyle: 2\nScaledBorderAndShadow: yes\n[V4+ Styles]\nFormat: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding\nStyle: Main,Arial,82,&H00FFFFFF,&H0099F0BD,&H00120D0A,&H80000000,-1,0,0,0,100,100,0,0,1,6,2,2,90,90,390,1\n[Events]\nFormat: Layer,Start,End,Style,Name,MarginL,MarginR,MarginV,Effect,Text\n'''
    events=[]
    for i in range(0,len(words),4):
        g=words[i:i+4]; text=' '.join('{\\k%d}%s'%(max(1,round((w['end']-w['start'])*100)),w['text'].replace('{','').replace('}','')) for w in g)
        events.append(f'Dialogue: 0,{stamp(g[0]["start"])},{stamp(g[-1]["end"]+.12)},Main,,0,0,0,,{{\\fad(80,80)}}{text}\n')
    (work/'captions.ass').write_text(header+''.join(events),encoding='utf-8')
    run(['ffmpeg','-y','-v','warning','-i',work/'picture.mp4','-i',a.voice,'-vf','ass=captions.ass','-filter_complex','[1:a]loudnorm=I=-16:TP=-1.5:LRA=9[a]','-map','0:v','-map','[a]','-c:v','libx264','-preset','slow','-crf','17','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',out],cwd=work)
    run(['ffmpeg','-v','error','-i',out,'-f','null','-']); print(out)
if __name__=='__main__': main()
