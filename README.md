# Denzel.Resume

`Denzel.Resume` is a small PowerShell 7+ resume engine that keeps resume content in YAML and exposes it through clean command-line commands.

This repository is GitHub-ready placeholder content. The included resume data is fictional. Replace the sample name, contact details, education, experience, projects, links, and summaries before using it as your own.

## What this does

The module reads `Data/resume.yaml`, validates the expected shape, returns resume sections as PowerShell objects, supports simple search/filtering, and exports the resume to Markdown.

It is intentionally simple. There is no web app, PDF generator, DOCX generator, API, remote sync, or AI tailoring in this MVP.

## Project structure

```text
Denzel.Resume/
├─ Denzel.Resume.psd1
├─ Denzel.Resume.psm1
├─ Public/
├─ Private/
├─ Dependencies/
│  └─ powershell-yaml/
├─ Data/
│  └─ resume.yaml
├─ Tests/
└─ README.md
```

## YAML data source

The source of truth is:

```text
Data/resume.yaml
```

The sample file includes fictional data for:

- profile
- experience
- skills
- five projects
- two education entries
- research interests
- metadata

## Bundled YAML parser

This module expects `powershell-yaml` to be bundled under:

```text
Dependencies/powershell-yaml/
```

Users should not need to install `powershell-yaml` globally when the dependency is correctly vendored. This placeholder package includes the expected folder and a README, but not the real parser files.

Before runtime YAML parsing will work, copy the real `powershell-yaml` module files into `Dependencies/powershell-yaml/`.

## Import locally

From the project root:

```powershell
Import-Module .\Denzel.Resume.psd1 -Force
```

## Commands

```powershell
Get-Resume
Get-ResumeProfile
Get-ResumeExperience
Get-ResumeSkill
Get-ResumeProject
Find-ResumeItem
Export-ResumeMarkdown
Test-ResumeData
```

## Optional branded aliases

The canonical command names are preferred in scripts. The branded aliases are included for interactive use.

```text
Get-DenzelResume            -> Get-Resume
Get-DenzelResumeProfile     -> Get-ResumeProfile
Get-DenzelResumeExperience  -> Get-ResumeExperience
Get-DenzelResumeSkill       -> Get-ResumeSkill
Get-DenzelResumeProject     -> Get-ResumeProject
Find-DenzelResumeItem       -> Find-ResumeItem
Export-DenzelResumeMarkdown -> Export-ResumeMarkdown
Test-DenzelResumeData       -> Test-ResumeData
```

## Examples

Show a human-readable overview:

```powershell
Get-Resume
```

Return the raw parsed YAML object:

```powershell
Get-Resume -Raw
```

Show profile details:

```powershell
Get-ResumeProfile
```

Filter experience:

```powershell
Get-ResumeExperience -Current
Get-ResumeExperience -Technology PowerShell
```

Filter projects:

```powershell
Get-ResumeProject -Tag CLI
Get-ResumeProject -Technology Python
```

Search across sections:

```powershell
Find-ResumeItem -Query automation
Find-ResumeItem -Query privacy -Section ResearchInterests
```

Validate the YAML data:

```powershell
Test-ResumeData
```

Export Markdown:

```powershell
Export-ResumeMarkdown -OutputPath .\resume.md
Export-ResumeMarkdown -PassThru
```

## Tests

Run tests from the repository root:

```powershell
Invoke-Pester .\Tests -Output Detailed
```

Some dependency-related tests may require the real bundled `powershell-yaml` files to be present.

## GitHub cleanup checklist

Before publishing:

1. Replace every fictional value in `Data/resume.yaml`.
2. Replace placeholder repository URLs.
3. Copy the real `powershell-yaml` files into `Dependencies/powershell-yaml/`.
4. Run `Invoke-Pester .\Tests -Output Detailed`.
5. Optionally run `Invoke-ScriptAnalyzer -Path . -Recurse`.
6. Confirm no private contact details or secrets are committed.

## MVP limitations

This project intentionally does not include:

- JSON support
- PDF export
- DOCX export
- HTML export
- TUI
- API hosting
- remote sync
- AI tailoring
- automatic dependency installation
- direct YamlDotNet loading
- custom YAML parsing

The goal is a small, readable, GitHub-friendly PowerShell module that demonstrates data modeling, PowerShell module structure, validation, search, and Markdown export.
