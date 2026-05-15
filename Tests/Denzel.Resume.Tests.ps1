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

Describe 'Denzel.Resume module scaffold' {
    It 'imports successfully' { Get-Module -Name 'Denzel.Resume' | Should -Not -BeNullOrEmpty }
    It 'exports expected public commands' {
        $names = (Get-Command -Module 'Denzel.Resume').Name
        $names | Should -Contain 'Get-Resume'
        $names | Should -Contain 'Export-ResumeMarkdown'
        $names | Should -Contain 'Test-ResumeData'
    }
    It 'exports branded aliases' {
        (Get-Alias -Name 'Get-DenzelResume').Definition | Should -Be 'Get-Resume'
        (Get-Alias -Name 'Test-DenzelResumeData').Definition | Should -Be 'Test-ResumeData'
    }
    It 'does not require powershell-yaml globally' {
        $manifest = Import-PowerShellDataFile -Path $script:ModulePath
        if ($manifest.ContainsKey('RequiredModules')) { $manifest.RequiredModules | Should -Not -Contain 'powershell-yaml' }
    }
}
