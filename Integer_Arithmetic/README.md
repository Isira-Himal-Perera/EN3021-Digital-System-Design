# Signed integer arithmetic on Cyclone IV E

Open Report.html in a browser. The report, results.csv and sim/verification.log are generated evidence. Each runs/<unit>_<width>/core.qpf opens independently in Quartus. Keep the rtl directory at its current relative location. Use W = 8, 16, 32, 64 or 128. The individual projects are arithmetic benchmarks with virtual buses, not board images.

## Reproduce in Windows PowerShell

Run from this directory with Python 3, the Cyclone IV E device package and a licensed Questa Starter installation. The scripts use the installed E drive tool paths. No pip packages are required. Copy the directory first if retaining the current reports, as reruns replace them.

    python verify.py
    python build.py
    python results.py
    python report.py

For a subset, use e.g. python build.py A1_8 B3_64 or python build.py A3. The full build uses four concurrent projects with two processors each. A failed fit has no timing stage. Inspect build.log and core.map.rpt, core.fit.rpt and core.sta.rpt in each run. Quartus map, fit and sta cover synthesis, placement, routing and timing. No programming file is generated.

## Interface

Drive rst high on a rising clock edge before use. With busy low, pulse start for one edge with signed W-bit a and b. Inputs may change after acceptance. Wait for done. Sample y at completion. It remains stable until another result or reset. Start during busy is ignored, including the completion edge. The earliest next acceptance is the following edge. Division by zero completes on the acceptance edge. See the report for arithmetic conventions.
