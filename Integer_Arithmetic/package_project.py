from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
from csv import DictReader
rows=list(DictReader(open('results.csv')))
assert len(rows)==30
assert all(r['status'] in ('fit','capacity') for r in rows)
html=Path('Report.html').read_text(encoding='utf8')
assert html.count('<div class=bar>')==2*sum(r['status']=='fit' for r in rows)
assert html.count('<tr>')==38
files=[Path(n) for n in ['README.md','Report.html','results.csv','tb/tb.sv','sim/verification.log']]
files+=list(Path('rtl').glob('*.sv'))+list(Path('.').glob('*.py'))
files.extend(Path('custom')/name for name in ('custom.qpf','custom.qsf','custom.sdc','custom_tb.sv'))
for r in rows:
 d=Path('runs')/(r['unit']+'_'+r['width'])
 for name in ['core.qpf','core.qsf','core.sdc','build.log','core.map.summary','core.map.rpt']:
  assert (d/name).exists()
 if r['status']=='fit':
  for name in ['core.fit.summary','core.fit.rpt','core.sta.rpt','core.sta.summary']:
   assert (d/name).exists()
 files.extend(d/name for name in ('core.qpf','core.qsf','core.sdc','build.log'))
 for stage in ('map','fit','sta','flow'):
  for ext in ('rpt','summary'):
   p=d/f'core.{stage}.{ext}'
   if p.is_file():files.append(p)
with ZipFile('Arithmetic.zip','w',ZIP_DEFLATED) as z:
 for p in files:z.write(p)
with ZipFile('Arithmetic.zip') as z:
 assert z.testzip() is None
 print(len(z.namelist()),'files verified')
