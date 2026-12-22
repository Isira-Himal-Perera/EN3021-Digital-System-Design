from pathlib import Path
import subprocess as sp,sys,concurrent.futures as cf
Q=Path(r'E:\altera_lite\25.1std\quartus\bin64')
arch='A1 A2 A3 B1 B2 B3'.split()
widths=[8,16,32,64,128]
def build(job):
 a,w=job
 d=Path('runs')/f'{a}_{w}'
 d.mkdir(parents=True,exist_ok=True)
 (d/'core.qpf').write_text('PROJECT_REVISION = "core"\n')
 (d/'core.qsf').write_text(f'''set_global_assignment -name FAMILY "Cyclone IV E"
set_global_assignment -name DEVICE EP4CE22F17C8
set_global_assignment -name TOP_LEVEL_ENTITY {a}
set_global_assignment -name SYSTEMVERILOG_FILE ../../rtl/{a}.sv
set_global_assignment -name SDC_FILE core.sdc
set_global_assignment -name SEED 1
set_global_assignment -name NUM_PARALLEL_PROCESSORS 2
set_parameter -name W {w}
'''+''.join(f'set_instance_assignment -name VIRTUAL_PIN ON -to {p}[*]\n' for p in ['a','b','y']))
 (d/'core.sdc').write_text('create_clock -name clk -period 10.000 [get_ports clk]\nderive_clock_uncertainty\n')
 with (d/'build.log').open('w') as f:
  for stage in ['map','fit','sta']:
   if sp.call([Q/f'quartus_{stage}.exe','core'],cwd=d,stdout=f,stderr=sp.STDOUT):
    print(job,stage,'failed',flush=True);return
 print(job,'OK',flush=True)
if __name__=='__main__':
 jobs=[(a,w) for w in widths for a in arch if not sys.argv[1:] or a in sys.argv[1:] or f'{a}_{w}' in sys.argv[1:]]
 with cf.ThreadPoolExecutor(4) as pool:list(pool.map(build,jobs))
