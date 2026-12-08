from pathlib import Path
import subprocess,os,concurrent.futures,argparse
parser=argparse.ArgumentParser();parser.add_argument("--label",default="stage-rivals-final-100");args=parser.parse_args()
root=Path(__file__).resolve().parents[1]
exe='C:/Users/pvand/Documents/ChatGPT/DoomStratGame/.tools/Godot_v4.5.2-stable_win64_console.exe'
def shard(start):
    env=os.environ.copy();profile=root/f'builds/{args.label}-profile-{start}';profile.mkdir(exist_ok=True);env['APPDATA']=str(profile)
    log=root/f'builds/{args.label}-{start}.log'
    with log.open('w',encoding='utf-8') as f:
        result=subprocess.run([exe,'--headless','--path',str(root),'--script',str(root/'tools/poker_stage_rivals_100.gd'),'--','--start',str(start),'--games','25','--label',args.label],env=env,stdout=f,stderr=subprocess.STDOUT,timeout=1800)
    print(start,result.returncode,flush=True)
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:list(pool.map(shard,[0,25,50,75]))
