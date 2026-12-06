<#
.SYNOPSIS
    Starter template for Windows 11 PowerShell automation scripts (PS 5.1 and 7+ compatible).

.DESCRIPTION
    Demonstrates strict mode, fail-fast error handling, ShouldProcess (-WhatIf/-Confirm),
    native command exit-code checking, ReparsePoint-safe deletion, and structured pipeline output.

.PARAMETER TargetPath
    Directory or file path to process.

.PARAMETER CleanOutput
    When set, removes the target path safely before continuing.
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$TargetPath,

    [Parameter()]
    [switch]$CleanOutput
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-NativeCommand {
    <#
    .SYNOPSIS
        Executes a native executable and throws if its exit code is non-zero.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$FilePath,

        [Parameter()]
        [string[]]$ArgumentList = @()
    )

    Write-Verbose ("Running native command: {0} {1}" -f $FilePath, ($ArgumentList -join ' '))
    $global:LASTEXITCODE = 0
    & $FilePath @ArgumentList
    if ($LASTEXITCODE -ne 0) {
        throw ("Native command '{0}' failed with exit code {1}." -f $FilePath, $LASTEXITCODE)
    }
}

function Test-ReparsePoint {
    <#
    .SYNOPSIS
        Returns $true if the given literal path is a symlink or directory junction.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$LiteralPath
    )

    if (-not (Test-Path -LiteralPath $LiteralPath)) {
        return $false
    }

    $item = Get-Item -LiteralPath $LiteralPath -Force
    # Only flag actual symlinks/junctions (not cloud-sync placeholders like SynologyDrive/OneDrive)
    $linkTypeProp = $item.PSObject.Properties['LinkType']
    return ($null -ne $linkTypeProp -and $linkTypeProp.Value -in @('SymbolicLink', 'Junction'))
}

function Remove-PathSafely {
    <#
    .SYNOPSIS
        Removes a file or directory while preventing recursive deletion through junctions or symlinks.
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory = $true)]
        [string]$LiteralPath
    )

    if (-not (Test-Path -LiteralPath $LiteralPath)) {
        Write-Verbose ("Path does not exist, skipping removal: {0}" -f $LiteralPath)
        return
    }

    if (Test-ReparsePoint -LiteralPath $LiteralPath) {
        throw ("Refusing recursive removal on reparse point (junction/symlink): {0}" -f $LiteralPath)
    }

    if ($PSCmdlet.ShouldProcess($LiteralPath, 'Remove item recursively')) {
        Remove-Item -LiteralPath $LiteralPath -Recurse -Force
    }
}

try {
    $resolvedOutput = Join-Path -Path $TargetPath -ChildPath 'output'
    Write-Information ("Preparing target path: {0}" -f $resolvedOutput) -InformationAction Continue

    if ($CleanOutput) {
        Remove-PathSafely -LiteralPath $resolvedOutput
    }

    if (-not (Test-Path -LiteralPath $resolvedOutput)) {
        if ($PSCmdlet.ShouldProcess($resolvedOutput, 'Create output directory')) {
            $null = New-Item -ItemType Directory -Path $resolvedOutput -Force
        }
    }

    [PSCustomObject]@{
        TargetPath = $resolvedOutput
        Cleaned    = [bool]$CleanOutput
        Timestamp  = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    }
}
catch {
    Write-Error ("Script failed: {0}" -f $_.Exception.Message) -ErrorAction Continue
    throw
}
