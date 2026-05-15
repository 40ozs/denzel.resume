@{
    RootModule        = 'Denzel.Resume.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = 'b9e2df0d-61a4-4205-9f9c-a1a322e3f2a8'
    Author            = 'Replace With Your Name'
    CompanyName       = 'Denzel.Resume'
    Copyright         = '(c) Replace With Your Name. All rights reserved.'
    Description       = 'A command-line resume engine backed by YAML resume data.'
    PowerShellVersion = '7.0'

    FunctionsToExport = @(
        'Get-Resume',
        'Get-ResumeProfile',
        'Get-ResumeExperience',
        'Get-ResumeSkill',
        'Get-ResumeProject',
        'Find-ResumeItem',
        'Export-ResumeMarkdown',
        'Test-ResumeData'
    )

    CmdletsToExport   = @()
    VariablesToExport = @()

    AliasesToExport = @(
        'Get-DenzelResume',
        'Get-DenzelResumeProfile',
        'Get-DenzelResumeExperience',
        'Get-DenzelResumeSkill',
        'Get-DenzelResumeProject',
        'Find-DenzelResumeItem',
        'Export-DenzelResumeMarkdown',
        'Test-DenzelResumeData'
    )

    PrivateData = @{
        PSData = @{
            Tags         = @('Resume', 'YAML', 'PowerShell', 'Markdown')
            ProjectUri   = ''
            LicenseUri   = ''
            ReleaseNotes = 'GitHub-ready placeholder MVP package.'
        }
    }
}
