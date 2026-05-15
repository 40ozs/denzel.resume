function Resolve-ResumeDataPath {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path)

    Set-StrictMode -Version Latest

    $candidatePath = if ($PSBoundParameters.ContainsKey('Path')) { $Path } else { Join-Path -Path $script:ResumeModuleRoot -ChildPath 'Data/resume.yaml' }
    $extension = [System.IO.Path]::GetExtension($candidatePath)

    if ($extension -notin @('.yaml', '.yml')) {
        throw "Resume data path must point to a YAML file with a .yaml or .yml extension. Received: $candidatePath"
    }
    if (-not (Test-Path -LiteralPath $candidatePath -PathType Leaf)) {
        throw "Resume YAML data file was not found at path: $candidatePath"
    }

    (Resolve-Path -LiteralPath $candidatePath -ErrorAction Stop).Path
}
