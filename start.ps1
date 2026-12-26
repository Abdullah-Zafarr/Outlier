<#
.SYNOPSIS
  Starts XAMPP MySQL (if stopped), initializes/seeds outlier_db, and runs Outlier on http://127.0.0.1:8080.
#>
$ErrorActionPreference = 'Stop'

$projectRoot = $PSScriptRoot
$xamppPhp = 'C:\xampp\php\php.exe'
$xamppMysqld = 'C:\xampp\mysql\bin\mysqld.exe'
$xamppMyIni = 'C:\xampp\mysql\bin\my.ini'

if (-not (Test-Path $xamppPhp)) {
    throw "XAMPP PHP not found at $xamppPhp. Install XAMPP or edit start.ps1 with your PHP path (pdo_mysql required)."
}

function Test-TcpPort {
    param([string]$HostName = '127.0.0.1', [int]$Port = 3306)
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $async = $client.BeginConnect($HostName, $Port, $null, $null)
        $connected = $async.AsyncWaitHandle.WaitOne(500)
        if ($connected -and $client.Connected) {
            $client.EndConnect($async)
            $client.Close()
            return $true
        }
        $client.Close()
    } catch {
        return $false
    }
    return $false
}

if (-not (Test-TcpPort -Port 3306)) {
    if (-not (Test-Path $xamppMysqld)) {
        throw "MySQL is not running on port 3306 and $xamppMysqld was not found."
    }
    Write-Host 'Starting XAMPP MySQL...'
    Start-Process -FilePath $xamppMysqld -ArgumentList "--defaults-file=$xamppMyIni" -WindowStyle Hidden
    $attempts = 0
    while (-not (Test-TcpPort -Port 3306) -and $attempts -lt 30) {
        Start-Sleep -Milliseconds 500
        $attempts++
    }
    if (-not (Test-TcpPort -Port 3306)) {
        throw 'MySQL did not open port 3306 within 15 seconds.'
    }
    Write-Host 'MySQL is ready on port 3306.'
} else {
    Write-Host 'MySQL is already running on port 3306.'
}

Write-Host 'Checking Outlier database schema and seed data...'
& $xamppPhp "$projectRoot\database\setup.php"
if ($LASTEXITCODE -ne 0) {
    throw 'database/setup.php failed.'
}

Write-Host ''
Write-Host 'Outlier is running at http://127.0.0.1:8080'
Write-Host 'Press Ctrl+C to stop the PHP server.'
Write-Host ''

& $xamppPhp -S 127.0.0.1:8080 -t $projectRoot
