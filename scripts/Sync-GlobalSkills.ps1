<#
.SYNOPSIS
    Links repository skills into global Antigravity and/or GitHub Copilot skill directories using NTFS junctions.

.DESCRIPTION
    Scans the repository's skills directory for skill folders containing a SKILL.md file and
    creates per-skill NTFS directory junctions in the selected global skill directories:
      - Antigravity:    ~/.gemini/config/skills
      - GitHub Copilot: ~/.copilot/skills
    Directory junctions work on Windows 11 without Administrator privileges or Developer Mode
    and are compatible with PowerShell 5.1 and 7+.

.PARAMETER SourceDir
    Path to the repository skills directory. Defaults to '../skills' relative to this script.

.PARAMETER Target
    Target tool(s) to link skills into: 'Antigravity', 'Copilot', or 'All' (default).
    Ignored when -TargetDir is explicitly provided.

.PARAMETER TargetDir
    Optional explicit destination directory (for example a repository's '.agents/skills' or
    '.github/skills' folder). Overrides -Target when specified.

.PARAMETER Force
    Replaces existing copied (non-junction) skill directories in the target folder with junctions.
    Existing junctions pointing elsewhere are always updated safely without touching their targets.

.EXAMPLE
    .\scripts\Sync-GlobalSkills.ps1 -Force -WhatIf
    Previews linking all skills into both Antigravity and GitHub Copilot without making changes.

.EXAMPLE
    .\scripts\Sync-GlobalSkills.ps1 -Target All -Force
    Links all repository skills into both ~/.gemini/config/skills and ~/.copilot/skills.

.EXAMPLE
    .\scripts\Sync-GlobalSkills.ps1 -Target Copilot
    Links all repository skills into ~/.copilot/skills only.
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param (
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$SourceDir = (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'skills'),

    [Parameter()]
    [ValidateSet('Antigravity', 'Copilot', 'All')]
    [string]$Target = 'All',

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$TargetDir,

    [Parameter()]
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Test-ReparsePoint {
    <#
    .SYNOPSIS
        Returns $true if the given literal path is a symlink or directory junction.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$LiteralPath
    )

    if (-not (Test-Path -LiteralPath $LiteralPath)) {
        return $false
    }

    $item = Get-Item -LiteralPath $LiteralPath -Force
    return (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)
}

function Get-NormalizedPath {
    <#
    .SYNOPSIS
        Normalizes a filesystem path for case-insensitive comparison on Windows.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $cleaned = $Path -replace '^\\\\\?\\', ''
    return [System.IO.Path]::GetFullPath($cleaned).TrimEnd('\')
}

function Remove-JunctionSafely {
    <#
    .SYNOPSIS
        Removes a directory junction or symlink without recursing into its target.
    #>
    [CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $true)]
        [string]$LiteralPath
    )

    if (-not (Test-ReparsePoint -LiteralPath $LiteralPath)) {
        throw ("Refusing junction-only removal on non-reparse path: {0}" -f $LiteralPath)
    }

    if ($PSCmdlet.ShouldProcess($LiteralPath, 'Remove existing junction')) {
        [System.IO.Directory]::Delete($LiteralPath, $false)
    }
}

function Resolve-TargetDestinations {
    <#
    .SYNOPSIS
        Resolves the destination skill directories from -Target or -TargetDir.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [string]$SelectedTarget,

        [Parameter()]
        [string]$CustomTargetDir
    )

    if (-not [string]::IsNullOrWhiteSpace($CustomTargetDir)) {
        return @(
            [PSCustomObject]@{
                Name = 'Custom'
                Path = $CustomTargetDir
            }
        )
    }

    $destinations = @()
    if ($SelectedTarget -eq 'Antigravity' -or $SelectedTarget -eq 'All') {
        $destinations += [PSCustomObject]@{
            Name = 'Antigravity'
            Path = (Join-Path -Path $HOME -ChildPath '.gemini\config\skills')
        }
    }
    if ($SelectedTarget -eq 'Copilot' -or $SelectedTarget -eq 'All') {
        $destinations += [PSCustomObject]@{
            Name = 'Copilot'
            Path = (Join-Path -Path $HOME -ChildPath '.copilot\skills')
        }
    }

    return $destinations
}

try {
    if (-not (Test-Path -LiteralPath $SourceDir -PathType Container)) {
        throw ("Source skills directory not found: {0}" -f $SourceDir)
    }

    $resolvedSourceDir = Get-NormalizedPath -Path $SourceDir

    $skillDirs = Get-ChildItem -LiteralPath $resolvedSourceDir -Directory | Where-Object {
        Test-Path -LiteralPath (Join-Path -Path $_.FullName -ChildPath 'SKILL.md') -PathType Leaf
    }

    if (-not $skillDirs) {
        Write-Warning ("No skill directories containing SKILL.md found in '{0}'." -f $resolvedSourceDir)
        return
    }

    $destinations = Resolve-TargetDestinations -SelectedTarget $Target -CustomTargetDir $TargetDir

    foreach ($destination in $destinations) {
        $destRoot = $destination.Path
        if (-not (Test-Path -LiteralPath $destRoot -PathType Container)) {
            if ($PSCmdlet.ShouldProcess($destRoot, ("Create {0} skills directory" -f $destination.Name))) {
                $null = New-Item -Path $destRoot -ItemType Directory -Force
            }
        }

        foreach ($skill in $skillDirs) {
            $sourceSkillPath = Get-NormalizedPath -Path $skill.FullName
            $destSkillPath = Join-Path -Path $destRoot -ChildPath $skill.Name
            $status = 'Skipped'

            if (Test-Path -LiteralPath $destSkillPath) {
                if (Test-ReparsePoint -LiteralPath $destSkillPath) {
                    $existingItem = Get-Item -LiteralPath $destSkillPath -Force
                    $rawTarget = @($existingItem.Target)[0]
                    $existingTarget = if ($rawTarget) { Get-NormalizedPath -Path ([string]$rawTarget) } else { '' }

                    if ($existingTarget -ieq $sourceSkillPath) {
                        Write-Verbose ("[{0}] Skill '{1}' is already linked to '{2}'." -f $destination.Name, $skill.Name, $sourceSkillPath)
                        $status = 'AlreadyLinked'
                    }
                    else {
                        Remove-JunctionSafely -LiteralPath $destSkillPath
                        if ($PSCmdlet.ShouldProcess($destSkillPath, ("Create junction -> {0}" -f $sourceSkillPath))) {
                            $null = New-Item -ItemType Junction -Path $destSkillPath -Target $sourceSkillPath
                            $status = 'Relinked'
                        }
                        else {
                            $status = 'WhatIf'
                        }
                    }
                }
                elseif ($Force) {
                    if ($PSCmdlet.ShouldProcess($destSkillPath, 'Remove existing copied skill directory and replace with junction')) {
                        Remove-Item -LiteralPath $destSkillPath -Recurse -Force
                        $null = New-Item -ItemType Junction -Path $destSkillPath -Target $sourceSkillPath
                        $status = 'ReplacedWithJunction'
                    }
                    else {
                        $status = 'WhatIf'
                    }
                }
                else {
                    Write-Warning ("[{0}] Target '{1}' already exists as a regular directory. Re-run with -Force to replace it with a junction." -f $destination.Name, $destSkillPath)
                    $status = 'SkippedExistingDirectory'
                }
            }
            else {
                if ($PSCmdlet.ShouldProcess($destSkillPath, ("Create junction -> {0}" -f $sourceSkillPath))) {
                    $null = New-Item -ItemType Junction -Path $destSkillPath -Target $sourceSkillPath
                    $status = 'Linked'
                }
                else {
                    $status = 'WhatIf'
                }
            }

            [PSCustomObject]@{
                Target     = $destination.Name
                Skill      = $skill.Name
                Status     = $status
                LinkPath   = $destSkillPath
                TargetPath = $sourceSkillPath
            }
        }
    }
}
catch {
    Write-Error ("Failed to sync global skills: {0}" -f $_.Exception.Message) -ErrorAction Continue
    throw
}
