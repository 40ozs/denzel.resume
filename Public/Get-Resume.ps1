function Get-Resume {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path, [Parameter()][switch]$Raw)

    Set-StrictMode -Version Latest

    function Get-Value {
        param([object]$InputObject, [string]$Name)
        if ($null -eq $InputObject) { return $null }
        if ($InputObject -is [System.Collections.IDictionary]) { return $InputObject[$Name] }
        $property = $InputObject.PSObject.Properties[$Name]
        if ($property) { return $property.Value }
        return $null
    }
    function To-Array { param([object]$Value) if ($null -eq $Value) { @() } else { @($Value) } }
    function Join-Text { param([object]$Value, [string]$Separator = ', ') ((To-Array $Value) | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) }) -join $Separator }

    $importParameters = @{}
    if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $resumeData = Import-ResumeData @importParameters
    if ($Raw) { return $resumeData }

    $metadata = Get-Value $resumeData 'metadata'
    $profile = Get-Value $resumeData 'profile'
    $experience = To-Array (Get-Value $resumeData 'experience')
    $skills = To-Array (Get-Value $resumeData 'skills')
    $projects = To-Array (Get-Value $resumeData 'projects')
    $education = To-Array (Get-Value $resumeData 'education')
    $researchInterests = To-Array (Get-Value $resumeData 'researchInterests')

    $skillCategories = foreach ($skill in $skills) { Get-Value $skill 'category' }
    $currentRoles = foreach ($role in $experience) {
        if ([bool](Get-Value $role 'current')) {
            $title = Get-Value $role 'title'; $company = Get-Value $role 'company'
            (@($title, $company) | Where-Object { $_ }) -join ' at '
        }
    }
    $educationSummary = foreach ($entry in $education) {
        $institution = Get-Value $entry 'institution'; $degree = Get-Value $entry 'degree'; $field = Get-Value $entry 'field'
        $program = (@($degree, $field) | Where-Object { $_ }) -join ', '
        if ($program) { "$institution - $program" } else { $institution }
    }
    $researchSummary = foreach ($interest in $researchInterests) { Get-Value $interest 'name' }

    [pscustomobject]@{
        Name              = Get-Value $profile 'name'
        Headline          = Get-Value $profile 'headline'
        Location          = Get-Value $profile 'location'
        Summary           = Get-Value $profile 'summary'
        CurrentRole       = Join-Text $currentRoles
        ExperienceCount   = @($experience).Count
        SkillCategories   = Join-Text $skillCategories
        ProjectCount      = @($projects).Count
        Education         = Join-Text $educationSummary -Separator '; '
        ResearchInterests = Join-Text $researchSummary
        Updated           = Get-Value $metadata 'updated'
    }
}
