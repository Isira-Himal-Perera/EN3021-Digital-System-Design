$ErrorActionPreference = 'Stop'
$dir = New-Item -ItemType Directory -Force "$PSScriptRoot/../build/sim"
Push-Location $dir
try {
    if (!(Test-Path work)) { vlib work }
    vlog -sv ../../rtl/*.sv ../../tb/*.sv
    if ($LASTEXITCODE) { throw 'Compilation failed' }

    function Invoke-MatrixTest($top, $options) {
        $log = vsim -c @options $top -do 'run -all; quit -f'
        if ($LASTEXITCODE -or !($log -match '^# PASS ') -or ($log -match '\*\* (Error|Fatal)')) {
            $log
            throw "Failed $top $options"
        }
        $log -match '^# PASS '
    }
    foreach ($top in 'mac_tb','input_skew_buffer_tb','tb_matrix_multiply_top') {
        Invoke-MatrixTest $top @()
    }
    foreach ($n in 3,5,7) {
        foreach ($w in 8,16) {
            Invoke-MatrixTest tb_matrix_multiply_random @("-gARRAY_SIZE=$n","-gDATA_WIDTH=$w")
        }
    }
} finally { Pop-Location }
