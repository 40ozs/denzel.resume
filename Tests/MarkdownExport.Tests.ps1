BeforeDiscovery {
    $moduleRoot = Split-Path -Parent $PSScriptRoot
    $modulePath = Join-Path -Path $moduleRoot -ChildPath 'Denzel.Resume.psd1'
    Remove-Module -Name 'Denzel.Resume' -Force -ErrorAction SilentlyContinue
    Import-Module $modulePath -Force
}

BeforeAll {
    $script:ModuleRoot = Split-Path -Parent $PSScriptRoot
    $script:ModulePath = Join-Path -Path $script:ModuleRoot -ChildPath 'Denzel.Resume.psd1'
    Remove-Module -Name 'Denzel.Resume' -Force -ErrorAction SilentlyContinue
    Import-Module $script:ModulePath -Force
}

AfterAll { Remove-Module -Name 'Denzel.Resume' -Force -ErrorAction SilentlyContinue }

Describe 'Markdown export alias' {
    It 'resolves Export-DenzelResumeMarkdown' { (Get-Alias -Name 'Export-DenzelResumeMarkdown').Definition | Should -Be 'Export-ResumeMarkdown' }
}
