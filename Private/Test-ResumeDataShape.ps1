function Test-ResumeDataShape {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Data, [Parameter()][string]$Path)

    Set-StrictMode -Version Latest

    $errors = [System.Collections.Generic.List[string]]::new()
    $warnings = [System.Collections.Generic.List[string]]::new()

    function Test-ResumePropertyExists {
        param([Parameter(Mandatory)][object]$InputObject, [Parameter(Mandatory)][string]$Name)
        if ($null -eq $InputObject) { return $false }
        if ($InputObject -is [System.Collections.IDictionary]) { return $InputObject.Contains($Name) }
        return [bool]($InputObject.PSObject.Properties[$Name])
    }

    function Get-ResumePropertyValue {
        param([Parameter(Mandatory)][object]$InputObject, [Parameter(Mandatory)][string]$Name)
        if ($null -eq $InputObject) { return $null }
        if ($InputObject -is [System.Collections.IDictionary]) { return $InputObject[$Name] }
        $property = $InputObject.PSObject.Properties[$Name]
        if ($property) { return $property.Value }
        return $null
    }

    function Test-ResumeSequenceSection {
        param([object]$Value)
        if ($null -eq $Value) { return $false }
        if ($Value -is [string]) { return $false }
        return $true
    }

    function Get-ResumeSequenceCount {
        param([object]$Value)
        if (-not (Test-ResumeSequenceSection -Value $Value)) { return 0 }
        return @($Value).Count
    }

    if ($null -eq $Data) { $errors.Add('Resume YAML data parsed to a null or empty object.') }

    foreach ($section in @('metadata', 'profile', 'experience', 'skills', 'projects')) {
        if (-not (Test-ResumePropertyExists -InputObject $Data -Name $section)) {
            $errors.Add("Resume YAML data is missing required top-level section: $section")
        }
    }

    if ($errors.Count -eq 0) {
        $metadataSection = Get-ResumePropertyValue -InputObject $Data -Name 'metadata'
        $profileSection = Get-ResumePropertyValue -InputObject $Data -Name 'profile'
        $experienceSection = Get-ResumePropertyValue -InputObject $Data -Name 'experience'
        $skillsSection = Get-ResumePropertyValue -InputObject $Data -Name 'skills'
        $projectsSection = Get-ResumePropertyValue -InputObject $Data -Name 'projects'

        if (-not (Test-ResumePropertyExists -InputObject $metadataSection -Name 'schemaVersion')) { $errors.Add('Resume metadata is missing required field: schemaVersion') }
        foreach ($field in @('name', 'headline', 'summary')) {
            if (-not (Test-ResumePropertyExists -InputObject $profileSection -Name $field)) { $errors.Add("Resume profile is missing required field: $field") }
        }
        foreach ($sectionCheck in @(@('experience', $experienceSection), @('skills', $skillsSection), @('projects', $projectsSection))) {
            if (-not (Test-ResumeSequenceSection -Value $sectionCheck[1])) { $errors.Add("Resume $($sectionCheck[0]) section must be a YAML sequence or one parsed sequence item.") }
            elseif ((Get-ResumeSequenceCount -Value $sectionCheck[1]) -eq 0) { $warnings.Add("Resume $($sectionCheck[0]) section is empty.") }
        }
    }

    [pscustomobject]@{ IsValid = ($errors.Count -eq 0); Path = $Path; Errors = @($errors); Warnings = @($warnings) }
}
