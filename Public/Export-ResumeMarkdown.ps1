function Export-ResumeMarkdown {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path, [Parameter()][ValidateNotNullOrEmpty()][string]$OutputPath, [Parameter()][switch]$PassThru)
    Set-StrictMode -Version Latest
    $importParameters = @{}; if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $resumeData = Import-ResumeData @importParameters
    $markdown = ConvertTo-ResumeMarkdown -ResumeData $resumeData
    $shouldWriteFile = $PSBoundParameters.ContainsKey('OutputPath') -or (-not $PassThru)
    if ($shouldWriteFile) {
        $targetPath = if ($PSBoundParameters.ContainsKey('OutputPath')) { $OutputPath } else { Join-Path -Path (Get-Location).Path -ChildPath 'Denzel.Resume.md' }
        $resolvedTargetPath = if ([System.IO.Path]::IsPathRooted($targetPath)) { $targetPath } else { Join-Path -Path (Get-Location).Path -ChildPath $targetPath }
        if ([System.IO.Path]::GetExtension($resolvedTargetPath) -ne '.md') { throw "Markdown output path must use a .md extension. Received: $resolvedTargetPath" }
        $parentDirectory = [System.IO.Path]::GetDirectoryName($resolvedTargetPath)
        if ([string]::IsNullOrWhiteSpace($parentDirectory)) { $parentDirectory = (Get-Location).Path }
        if (-not (Test-Path -LiteralPath $parentDirectory -PathType Container)) { throw "Markdown output directory was not found: $parentDirectory" }
        Set-Content -LiteralPath $resolvedTargetPath -Value $markdown -Encoding utf8 -NoNewline -ErrorAction Stop
        if (-not $PassThru) { return Get-Item -LiteralPath $resolvedTargetPath }
    }
    if ($PassThru) { return $markdown }
}
