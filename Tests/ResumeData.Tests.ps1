BeforeDiscovery {
    $moduleRoot = Split-Path -Parent $PSScriptRoot
    $modulePath = Join-Path -Path $moduleRoot -ChildPath 'Denzel.Resume.psd1'
    Remove-Module -Name 'Denzel.Resume' -Force -ErrorAction SilentlyContinue
    Import-Module $modulePath -Force
}

BeforeAll {
    $script:ModuleRoot = Split-Path -Parent $PSScriptRoot
    $script:ModulePath = Join-Path -Path $script:ModuleRoot -ChildPath 'Denzel.Resume.psd1'
    $script:DependencyPath = Join-Path -Path $script:ModuleRoot -ChildPath 'Dependencies/powershell-yaml'
    $script:DefaultDataPath = Join-Path -Path $script:ModuleRoot -ChildPath 'Data/resume.yaml'
    Remove-Module -Name 'Denzel.Resume' -Force -ErrorAction SilentlyContinue
    Import-Module $script:ModulePath -Force
}

AfterAll { Remove-Module -Name 'Denzel.Resume' -Force -ErrorAction SilentlyContinue }

Describe 'Resume data layout' {
    It 'has Data/resume.yaml' { Test-Path -LiteralPath $script:DefaultDataPath -PathType Leaf | Should -BeTrue }
    It 'has bundled dependency folder' { Test-Path -LiteralPath $script:DependencyPath -PathType Container | Should -BeTrue }
}

Describe 'Private shape validation' {
    InModuleScope 'Denzel.Resume' {
        It 'passes for a minimal valid object' {
            $data = [pscustomobject]@{
                metadata = [pscustomobject]@{ schemaVersion = '1.0.0' }
                profile = [pscustomobject]@{ name = 'Jordan Mercer'; headline = 'Engineer'; summary = 'Summary.' }
                experience = @([pscustomobject]@{ company = 'Example'; title = 'Engineer' })
                skills = @([pscustomobject]@{ category = 'Automation'; items = @('PowerShell') })
                projects = @([pscustomobject]@{ name = 'Example Project' })
            }
            (Test-ResumeDataShape -Data $data).IsValid | Should -BeTrue
        }
    }
}
