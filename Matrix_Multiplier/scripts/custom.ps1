param([ValidateRange(1,16)][int]$DataWidth)
$ErrorActionPreference = 'Stop'
Push-Location (New-Item -ItemType Directory -Force "$PSScriptRoot/../build/custom")
try {
    if (!(Test-Path work)) { vlib work }
    vlog -sv ../../rtl/*.sv ../../tb/tb_custom.sv
    if ($LASTEXITCODE) { throw 'Compilation failed' }
    $options = @()
    if ($PSBoundParameters.ContainsKey('DataWidth')) { $options += "-gDATA_WIDTH=$DataWidth" }
    $log = vsim -c @options tb_custom -do 'run -all; quit -f'
    if ($LASTEXITCODE -or !($log -match '^# PASS ')) {
        $log
        throw 'Custom test failed'
    }
    $log -match '^# (C =| +[-0-9]|PASS )'
} finally { Pop-Location }
