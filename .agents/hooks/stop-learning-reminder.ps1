$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

try {
    $rawInput = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        Write-Output '{}'
        exit 0
    }

    $payload = $rawInput | ConvertFrom-Json

    # Sadece normal tur bitisinde ve daha once continue tetiklenmediyse calis
    if ($payload.terminationReason -ne 'NO_TOOL_CALL' -or $payload.continuationActive -eq $true) {
        Write-Output '{}'
        exit 0
    }

    # Konusma basina en fazla 1 kez tetikle (debounce)
    $markerPath = $null
    if (-not [string]::IsNullOrWhiteSpace($payload.artifactDirectoryPath)) {
        $scratchDir = Join-Path $payload.artifactDirectoryPath 'scratch'
        $markerPath = Join-Path $scratchDir '.learning_stop_checked'
        if (Test-Path -LiteralPath $markerPath) {
            Write-Output '{}'
            exit 0
        }
    }

    $transcriptPath = $payload.transcriptPath
    if ([string]::IsNullOrWhiteSpace($transcriptPath) -or -not (Test-Path -LiteralPath $transcriptPath)) {
        Write-Output '{}'
        exit 0
    }

    $transcript = [System.IO.File]::ReadAllText($transcriptPath, [System.Text.Encoding]::UTF8)

    # Yalnizca gercek dosya degisikligi yapilan oturumlarda kontrol et
    $hadFileMutation = ($transcript -match '"write_file"' -or $transcript -match '"edit_file"')
    if (-not $hadFileMutation) {
        Write-Output '{}'
        exit 0
    }

    # Bu konusmada .agents/memory/ zaten guncellendiyse tekrar sorma
    $memoryTouched = ($transcript -match '\.agents[/\\]+memory[/\\]+')
    if ($memoryTouched) {
        Write-Output '{}'
        exit 0
    }

    if ($null -ne $markerPath) {
        $scratchDir = Split-Path -Parent $markerPath
        if (-not (Test-Path -LiteralPath $scratchDir)) {
            New-Item -ItemType Directory -Path $scratchDir -Force | Out-Null
        }
        [System.IO.File]::WriteAllText($markerPath, (Get-Date).ToString('o'), [System.Text.Encoding]::UTF8)
    }

    $result = @{
        decision = 'continue'
        reason = 'Ogrenme kapanis kontrolu: Bu oturumda dosya degisikligi yapildi ancak .agents/memory/ guncellenmedi. Kalici bir ders, karar, kullanici tercihi veya takip aksiyonu ciktiysa project-learning-loop skill kurallarina gore ilgili .agents/memory/ dosyasini guncelle; kalici yeni bir ogrenme yoksa bunu degistirmeden yanitini tamamla.'
    }

    $json = $result | ConvertTo-Json -Depth 3 -Compress
    Write-Output $json
}
catch {
    Write-Output '{}'
}
