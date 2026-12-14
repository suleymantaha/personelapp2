$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

try {
    # Stdin tuket (hook sozlesmesi JSON payload gonderir)
    $null = [Console]::In.ReadToEnd()

    $memoryDir = Join-Path $PSScriptRoot '..\memory'
    $indexPath = Join-Path $memoryDir 'INDEX.md'
    $actionsPath = Join-Path $memoryDir 'actions.md'

    if (-not (Test-Path -LiteralPath $indexPath)) {
        Write-Output '{}'
        exit 0
    }

    $indexContent = [System.IO.File]::ReadAllText($indexPath, [System.Text.Encoding]::UTF8).Trim()
    $openActions = @()

    if (Test-Path -LiteralPath $actionsPath) {
        $lines = [System.IO.File]::ReadAllLines($actionsPath, [System.Text.Encoding]::UTF8)
        foreach ($line in $lines) {
            if ($line -match '\|\s*(OPEN|IN_PROGRESS)\s*\|') {
                $openActions += $line.Trim()
            }
        }
    }

    $builder = New-Object System.Text.StringBuilder
    [void]$builder.AppendLine('[Proje Hafizasi — SessionStart Referansi]')
    [void]$builder.AppendLine($indexContent)

    if ($openActions.Count -gt 0) {
        [void]$builder.AppendLine('')
        [void]$builder.AppendLine('## Acik Takip Aksiyonlari (actions.md)')
        foreach ($act in $openActions) {
            [void]$builder.AppendLine($act)
        }
    }

    $message = $builder.ToString().Trim()
    if ($message.Length -gt 4500) {
        $message = $message.Substring(0, 4500) + "`n... (kisaltildi; tamami icin .agents/memory/INDEX.md dosyasini oku)"
    }

    $result = @{
        injectSteps = @(
            @{
                systemMessage = @{
                    systemMessage = $message
                }
            }
        )
    }

    $json = $result | ConvertTo-Json -Depth 5 -Compress
    Write-Output $json
}
catch {
    Write-Output '{}'
}
