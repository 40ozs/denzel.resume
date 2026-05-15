function Import-ResumeData {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path)

    Set-StrictMode -Version Latest

    $resolveParameters = @{}
    if ($PSBoundParameters.ContainsKey('Path')) { $resolveParameters.Path = $Path }
    $resolvedPath = Resolve-ResumeDataPath @resolveParameters
    $convertFromYaml = Import-ResumeYamlParser -PassThru

    $yamlContent = Get-Content -LiteralPath $resolvedPath -Raw -ErrorAction Stop
    if ([string]::IsNullOrWhiteSpace($yamlContent)) { throw "Resume YAML data file is empty: $resolvedPath" }

    $parsedData = & $convertFromYaml -Yaml $yamlContent
    $shapeResult = Test-ResumeDataShape -Data $parsedData -Path $resolvedPath
    if (-not $shapeResult.IsValid) { throw ('Resume YAML data shape validation failed: ' + ($shapeResult.Errors -join '; ')) }
    return $parsedData
}
