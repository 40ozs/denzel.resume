Set-StrictMode -Version Latest

$script:ResumeModuleRoot = $PSScriptRoot

$privatePath = Join-Path -Path $script:ResumeModuleRoot -ChildPath 'Private'
$publicPath = Join-Path -Path $script:ResumeModuleRoot -ChildPath 'Public'

$privateFiles = @(
    'Import-ResumeYamlParser.ps1'
    'Resolve-ResumeDataPath.ps1'
    'Test-ResumeDataShape.ps1'
    'Import-ResumeData.ps1'
    'ConvertTo-ResumeMarkdown.ps1'
)

foreach ($file in $privateFiles) {
    $path = Join-Path -Path $privatePath -ChildPath $file

    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required private module file was not found: $path"
    }

    . $path
}

$publicFiles = @(
    'Get-Resume.ps1'
    'Get-ResumeProfile.ps1'
    'Get-ResumeExperience.ps1'
    'Get-ResumeSkill.ps1'
    'Get-ResumeProject.ps1'
    'Find-ResumeItem.ps1'
    'Export-ResumeMarkdown.ps1'
    'Test-ResumeData.ps1'
)

foreach ($file in $publicFiles) {
    $path = Join-Path -Path $publicPath -ChildPath $file

    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required public module file was not found: $path"
    }

    . $path
}

Set-Alias -Name 'Get-DenzelResume' -Value 'Get-Resume' -Scope Script
Set-Alias -Name 'Get-DenzelResumeProfile' -Value 'Get-ResumeProfile' -Scope Script
Set-Alias -Name 'Get-DenzelResumeExperience' -Value 'Get-ResumeExperience' -Scope Script
Set-Alias -Name 'Get-DenzelResumeSkill' -Value 'Get-ResumeSkill' -Scope Script
Set-Alias -Name 'Get-DenzelResumeProject' -Value 'Get-ResumeProject' -Scope Script
Set-Alias -Name 'Find-DenzelResumeItem' -Value 'Find-ResumeItem' -Scope Script
Set-Alias -Name 'Export-DenzelResumeMarkdown' -Value 'Export-ResumeMarkdown' -Scope Script
Set-Alias -Name 'Test-DenzelResumeData' -Value 'Test-ResumeData' -Scope Script

Export-ModuleMember -Function @(
    'Get-Resume',
    'Get-ResumeProfile',
    'Get-ResumeExperience',
    'Get-ResumeSkill',
    'Get-ResumeProject',
    'Find-ResumeItem',
    'Export-ResumeMarkdown',
    'Test-ResumeData'
) -Alias @(
    'Get-DenzelResume',
    'Get-DenzelResumeProfile',
    'Get-DenzelResumeExperience',
    'Get-DenzelResumeSkill',
    'Get-DenzelResumeProject',
    'Find-DenzelResumeItem',
    'Export-DenzelResumeMarkdown',
    'Test-DenzelResumeData'
)
