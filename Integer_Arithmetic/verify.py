from pathlib import Path
import subprocess as sp
Q=Path(r'E:\altera_lite\25.1std\questa_fse\win64')
d=Path('sim')
d.mkdir(exist_ok=True)
with (d/'verification.log').open('w') as log:
 def run(tool,*args):
  sp.run([Q/(tool+'.exe'),*args],cwd=d,stdout=log,stderr=sp.STDOUT,check=True)
 if not (d/'work').exists():run('vlib','work')
 run('vlog','-sv',*sorted(Path('../rtl').joinpath(p.name) for p in Path('rtl').glob('*.sv')),'../tb/tb.sv')
 run('vsim','-c','-sv_seed','173','work.tb','-do','run -all; quit -f')
if 'ALL PASS' not in (d/'verification.log').read_text():raise RuntimeError('Simulation incomplete')
