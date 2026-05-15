function Import-ResumeYamlParser {
    [CmdletBinding()]
    param([switch]$PassThru)

    Set-StrictMode -Version Latest

    $yamlModuleRoot = Join-Path -Path $script:ResumeModuleRoot -ChildPath 'Dependencies/powershell-yaml'
    if (-not (Test-Path -LiteralPath $yamlModuleRoot -PathType Container)) {
        throw "The bundled YAML parser dependency was not found. Expected path: $yamlModuleRoot"
    }

    $manifestPath = Join-Path -Path $yamlModuleRoot -ChildPath 'powershell-yaml.psd1'
    $modulePath = Join-Path -Path $yamlModuleRoot -ChildPath 'powershell-yaml.psm1'

    $importPath = if (Test-Path -LiteralPath $manifestPath -PathType Leaf) { $manifestPath }
        elseif (Test-Path -LiteralPath $modulePath -PathType Leaf) { $modulePath }
        else { throw "The bundled YAML parser module file was not found. Expected one of: '$manifestPath' or '$modulePath'." }

    Import-Module -Name $importPath -Force -ErrorAction Stop

    $yamlCommand = Get-Command -Name 'ConvertFrom-Yaml' -ErrorAction SilentlyContinue |
        Where-Object { $_.Module -and $_.Module.Path -and $_.Module.Path.StartsWith($yamlModuleRoot, [System.StringComparison]::OrdinalIgnoreCase) } |
        Select-Object -First 1

    if (-not $yamlCommand) {
        throw "ConvertFrom-Yaml was not found from bundled parser path: $yamlModuleRoot"
    }

    if ($PassThru) { return $yamlCommand }
}
