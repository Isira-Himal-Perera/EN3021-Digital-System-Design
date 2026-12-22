from build import arch,widths,Path
import csv,re
def parse(a,w):
 d=Path('runs')/f'{a}_{w}'
 log=(d/'build.log').read_text(errors='replace')
 cyc=1 if a=='A3' else w//2 if a in ('A2','B3') else w
 row=dict(unit=a,width=w,cycles=cyc)
 if 'Timing Analyzer was successful' not in log:
  print(d,[s[:170] for s in log.splitlines() if s.startswith('Error')][:3])
  if 'Error (170011)' in log and 'combinational node' in log:
   return dict(row,status='capacity')
  raise RuntimeError(f'Incomplete or unexpected failure in {d}')
 fit=(d/'core.fit.summary').read_text()
 assert 'Fitter Status : Successful' in fit
 def resource(label):
  return int(re.search(label+r' : ([0-9,]+)',fit)[1].replace(',',''))
 assert resource('Total virtual pins')==4*w
 sta=(d/'core.sta.rpt').read_text(errors='replace')
 mhz=min(map(float,re.findall(r';\s*([\d.]+) MHz\s*;\s*[\d.]+ MHz\s*; clk',sta)))
 paths=[]
 for m in re.finditer(r"; ([^;\n]+) Model Setup: 'clk'[^\n]*\n[^\n]*\n; Slack [^\n]*\n[^\n]*\n([^\n]+)",sta):
  p=[s.strip() for s in m[2].split(';')]
  paths.append((float(p[1]),m[1],p[2],p[3],float(p[8])))
 slack,corner,src,dst,delay=min(paths)
 period=1000/mhz
 assert abs(period-(10-slack))<.02,(a,w,period,slack)
 hold=min(map(float,re.findall(r"Model Hold 'clk'\s+Slack : ([-.\d]+)",(d/'core.sta.summary').read_text())))
 assert hold>=0
 return dict(row,status='fit',LE=resource('Total logic elements'),comb=resource('Total combinational functions'),regs=resource('Dedicated logic registers'),mult9=resource('Embedded Multiplier 9-bit elements'),MHz=mhz,data_ns=delay,period_ns=round(period,3),latency_ns=round(period*cyc,3),slack_ns=slack,hold_ns=hold,corner=corner,source=src,destination=dst)
rows=[parse(a,w) for w in widths for a in arch]
with open('results.csv','w',newline='') as f:
 out=csv.DictWriter(f,fieldnames=rows[0].keys())
 out.writeheader()
 out.writerows(rows)
