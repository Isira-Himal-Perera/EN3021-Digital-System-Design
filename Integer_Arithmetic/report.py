from results import rows,Path,widths
fits=[r for r in rows if r['status']=='fit']
assert 'ALL PASS' in Path('sim/verification.log').read_text()
assert all(r['mult9']==0 for r in fits)
def group(a,w):
 return [r for r in fits if r['unit'][0]==a and r['width']==w]
def winner(a,w,k):
 r=min(group(a,w),key=lambda x:x[k])
 return f"{r['unit']} · {r[k]:,}"
def table(head,body):
 return '<table><thead><tr>'+''.join('<th>'+h+'</th>' for h in head.split('|'))+'</tr></thead><tbody>'+''.join('<tr>'+''.join(f'<td>{v}</td>' for v in line)+'</tr>' for line in body)+'</tbody></table>'
s="""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width, initial-scale=1">
<title>Signed integer arithmetic | Cyclone IV E</title>
<style>
body{font:16px/1.5 Segoe UI,Arial,sans-serif;color:#17304a;max-width:1050px;margin:auto;padding:4%}
h1{font-size:2.4em;line-height:1.1}h2{border-top:2px solid #17887c;padding-top:12px;margin-top:32px}
small,b,a{color:#08685e}table{border-collapse:collapse;width:100%;font-size:85%;font-variant-numeric:tabular-nums}
td,th{text-align:right;padding:6px;border-bottom:1px solid #dae3ec}th{background:#19354c;color:white}
td:first-child,th:first-child{text-align:left}tr:nth-child(even){background:#f2f6f9}
section{overflow:auto}em{color:#a53616;font-style:normal}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:20px}
.bar{display:grid;grid-template-columns:32px 1fr 84px;align-items:center;font-size:13px;text-align:right;gap:8px}
i{height:10px;display:block}article{break-inside:avoid}
@media print{body{font-size:12px;padding:0}section{break-before:page;overflow:visible}*{print-color-adjust:exact}h2{margin-top:10px}}
@media screen and (max-width:700px){.grid{display:block}body{font-size:14px}}
</style>
<small>DIGITAL SYSTEM DESIGN &nbsp; / &nbsp; CYCLONE IV E &nbsp; / &nbsp; EP4CE22F17C8</small>
<h1>Signed integer multiplication and division</h1>
<p>Six SystemVerilog implementations were compared at five operand widths. The two objectives are minimum elapsed time for one operation and minimum fitted logic elements (LEs). Each comparison uses only implementations that fit the target device.</p>
<h2>Best implementation at each width</h2>"""
s+=table('Bits|Multiply · ns|Multiply · LEs|Divide · ns|Divide · LEs',[[w]+[winner(a,w,k) for a in 'AB' for k in ('latency_ns','LE')] for w in widths])
s+=f"""<p>{len(fits)} of 30 configurations fit. {sum(r['slack_ns']>=0 for r in fits)} met the 10 ns internal setup constraint. All fitted designs had nonnegative hold slack and used zero embedded multiplier elements.</p>
<p>A1 and B1 minimize area across the sweep. A3 trades a large compressor network for a single cycle. B3 processes two bits per cycle, enough to offset its slower clock. At 32 bits B3 needs 501 LEs against B1’s 299, while latency falls from 312.439 to 246.116 ns. B2 takes as many cycles as B1 and its final correction adds logic. It wins neither objective here.</p>
<h2>Implementation and timing method</h2>
<p>Quartus Prime Lite 25.1std build 1129 ran Analysis &amp; Synthesis, Fitter and Timing Analyzer with seed 1, two processors per project, default optimization, a 100 MHz target and derived clock uncertainty. All data ports use virtual pins. The five control pins have no board locations or external delays. Pin warnings and unconstrained I/O paths therefore remain. These are internal register timing comparisons for one seed, without board or hardware validation.</p>
<p>Latency counts rising-edge intervals from acceptance to registered completion. The next request can start one edge later. Estimated latency in ns equals cycles × 1000 / Fmax in MHz. Fmax is the lowest reported slow-corner clock maximum. The minimum period includes clock and setup effects. Data delay is the Timing Analyzer Data Delay field for the path with the least setup slack across corners. Negative slack means the design requires a slower clock than 100 MHz. Times use each implementation’s own Fmax and exclude external transfers.</p>"""
for a,title,notes in [('A','Multipliers','''<p><b>A1 · Shift and add.</b> Convert both inputs to unsigned magnitudes, retaining the sign XOR. Each cycle conditionally adds the shifted multiplicand to a double-width accumulator and consumes the multiplier’s low bit. Apply the sign to the last sum. W magnitude bits accommodate the most negative operand.</p>
<p><b>A2 · Iterative radix-4 Booth.</b> Append a zero below the multiplier and examine overlapping triples. Codes 000 and 111 select zero, 001 and 010 select +x, 011 selects +2x, 100 selects −2x, and 101 and 110 select −x. Shift the signed recoder right by two and the extended multiplicand left by two after each sum.</p>
<p><b>A3 · Parallel Booth and Wallace tree.</b> Form all W/2 digits simultaneously and shift each partial product by twice its digit index. Each layer replaces every three rows with their XOR sum and a left-shifted majority carry. Remaining rows pass through. A final adder combines two rows. Arithmetic wraps at 2W bits, sufficient for the exact signed product. Index arithmetic is constant at elaboration.</p>'''),
('B','Dividers','''<p><b>B1 · Restoring.</b> Shift one dividend bit into the remainder. Trial subtraction produces a quotient bit of one on success. On borrow, select the pre-subtraction value to restore the remainder.</p>
<p><b>B2 · Non-restoring.</b> Shift the signed partial remainder and add the divisor when the previous remainder was negative, otherwise subtract it. The new sign determines the quotient bit. Add the divisor once to a negative final remainder.</p>
<p><b>B3 · Radix-4.</b> Bring down two bits. Select the largest multiple of the divisor no greater than the shifted remainder from zero, D, 2D and 3D. Shifts and addition form the multiples. Subtraction leaves a remainder below D, so the next shifted value is below 4D. Two guard bits suffice.</p>
<p>All three divide magnitudes and restore signs. The low W bits of y contain the quotient truncated toward zero. The upper W bits contain the remainder with the dividend’s sign when nonzero. Minimum integer divided by −1 wraps to the minimum integer with zero remainder. A zero divisor immediately returns quotient −1 and remainder equal to the dividend. Tables use nonzero divisors.</p>''')]:
 s+='<section><h2>'+title+'</h2>'+notes
 body=[]
 for r in rows:
  if r['unit'][0]!=a:continue
  line=[r['unit'],r['width'],r['cycles']]
  if r['status']=='fit':
   line+=[r[k] for k in 'LE comb regs mult9 MHz data_ns period_ns latency_ns'.split()]
   v=r['slack_ns']
   line.append(f'<em>{v}</em>' if v<0 else v)
  else:line+=['No fit']+['—']*8
  body.append(line)
 s+=table('Unit|Bits|Cycles|LEs|Comb.|Regs|9-bit|MHz|Data|Period|Latency|Slack',body)
 s+='<p>Data, period, latency and setup slack are in ns. Comb. counts combinational functions, Regs counts dedicated logic registers and 9-bit counts embedded multiplier elements. Logic functions and registers can share an LE.</p></section>'
s+='<section><h2>Area and latency by operand width</h2><p>Each group starts at zero and scales to its largest value. Compare bar lengths within a group and use the printed values across widths. Missing bars indicate a failed fit.</p>'
for a,title in [('A','Multiplication'),('B','Division')]:
 s+='<h3>'+title+'</h3><div class=grid>'
 for k,label in [('LE','Logic elements'),('latency_ns','Latency (ns)')]:
  s+='<div><b>'+label+'</b>'
  for w in widths:
   best=max(r[k] for r in group(a,w))
   s+=f'<article>{w} bits'
   for r in group(a,w):
    color=['#284e78','#008476','#b95b25'][int(r['unit'][1])-1]
    s+=f"""<div class=bar>{r['unit']}<span><i style="width:{100*r[k]/best}%;background:{color}"></i></span>{r[k]:,}</div>"""
   s+='</article>'
  s+='</div>'
 s+='</div>'
s+='</section><section><h2>Verification and evidence</h2>'
s+='''<p>Questa Altera Starter FPGA Edition 2025.2 executed tb.sv with random seed 173. A synchronous reset interrupts a request, then the bench checks all 65,536 ordered 8-bit pairs. Each larger width uses 100 ordered boundary and alternating-pattern cases, 1,000 full-width random pairs and 1,000 additional pairs with a shifted second operand to exercise larger quotients.</p>
<p>All 443,616 unit transactions passed. The bench checks busy and done every cycle, invalidates inputs after acceptance, and compares completed and held outputs against signed SystemVerilog reference arithmetic. Multiplication, division and remainder operators on data are confined to verification. The tests cover RTL simulation. Wider operands are sampled, and no gate-level simulation or physical-board tests were performed.</p>'''
if len(fits)<30:
 log=Path('runs/A3_128/build.log').read_text()
 assert '45042 blocks of type combinational node' in log and len(fits)==29
 s+="""<h2>Why the 128-bit parallel multiplier failed</h2>
 <p>Quartus synthesized A3 at 128 bits and estimated 44,785 LEs. During placement preparation the fitter required 45,042 combinational nodes against 22,320 available (<a href="runs/A3_128/build.log">error 170011</a>). These figures describe different compilation stages. Neither is a post-fit LE count. A3 passed RTL simulation in one cycle, but has no fitted timing or physical latency on this device.</p>
 <p>At 64 bits A3 used 11,448 LEs for 23.381 ns, compared with A2’s 1,229 LEs and 517.967 ns. Doubling width doubles both the partial-product count and the row width. The resulting growth makes sharing the Booth datapath across cycles practical at 128 bits. A2 is the fastest fitting multiplier there at 1,669.710 ns, while A1 saves 1,137 LEs.</p>"""
s+='''<p>Consult <a href="results.csv">the CSV</a> for critical path endpoints, operating corners and hold slack. The <a href="sim/verification.log">simulation log</a> records the pass counts. Each project under runs contains a build log and its Quartus reports. Use <a href="README.md">the reproduction instructions</a> to repeat the experiment.</p></section></html>'''
Path('Report.html').write_text(s,encoding='utf-8')
