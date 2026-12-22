param(
    [string]$Quartus = 'quartus_sh',
    [ValidateRange(1,16)][int]$DataWidth = 16
)
$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot/.."
try {
    foreach ($n in 7,3,5) {
        $dir = New-Item -ItemType Directory -Force "build/w${DataWidth}_n$n/quartus"
        Copy-Item rtl,tb "$dir/.." -Recurse -Force
        Copy-Item quartus/*.qpf,quartus/*.qsf,quartus/*.sdc $dir -Force
        Push-Location $dir
        try {
            Add-Content matrix_multiplier.qsf "set_parameter -name ARRAY_SIZE $n"
            Add-Content matrix_multiplier.qsf "set_parameter -name DATA_WIDTH $DataWidth"
            & $Quartus --flow compile matrix_multiplier *> compile.log
            if ($LASTEXITCODE) { throw "Quartus failed in $dir, see compile.log" }
            Get-Content output_files/*.fit.summary
            Select-String ' MHz ; .* MHz ' output_files/*.sta.rpt | Select-Object -First 1
            Get-Content output_files/*.sta.summary
        } finally { Pop-Location }
    }
} finally { Pop-Location }
