function ConvertTo-ResumeMarkdown {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$ResumeData)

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
    function To-Text { param([object]$Value) if ($null -eq $Value) { '' } elseif ($Value -is [array]) { (@($Value) | Where-Object { $_ }) -join ', ' } else { ([string]$Value).Trim() } }
    function Add-Line { param($Builder, [string]$Line = '') [void]$Builder.AppendLine($Line) }

    $builder = [System.Text.StringBuilder]::new()
    $profile = Get-Value $ResumeData 'profile'
    $name = To-Text (Get-Value $profile 'name')
    if ([string]::IsNullOrWhiteSpace($name)) { throw 'Cannot convert resume to Markdown because profile.name is missing or empty.' }

    Add-Line $builder "# $name"
    Add-Line $builder
    Add-Line $builder ("**{0}**" -f (To-Text (Get-Value $profile 'headline')))
    Add-Line $builder

    $contact = @('location','email','website','linkedin','github') | ForEach-Object { To-Text (Get-Value $profile $_) } | Where-Object { $_ }
    if (@($contact).Count -gt 0) { Add-Line $builder ($contact -join ' | '); Add-Line $builder }

    Add-Line $builder '## Summary'
    Add-Line $builder (To-Text (Get-Value $profile 'summary'))

    Add-Line $builder
    Add-Line $builder '## Skills'
    foreach ($skill in (To-Array (Get-Value $ResumeData 'skills'))) {
        $category = To-Text (Get-Value $skill 'category')
        $items = To-Text (Get-Value $skill 'items')
        if ($category) { Add-Line $builder "- **${category}:** $items" }
    }

    Add-Line $builder
    Add-Line $builder '## Experience'
    foreach ($role in (To-Array (Get-Value $ResumeData 'experience'))) {
        $title = To-Text (Get-Value $role 'title')
        $company = To-Text (Get-Value $role 'company')
        $location = To-Text (Get-Value $role 'location')
        $start = To-Text (Get-Value $role 'startDate')
        $end = if ([bool](Get-Value $role 'current')) { 'Present' } else { To-Text (Get-Value $role 'endDate') }
        $heading = @($title, $company) | Where-Object { $_ }
        Add-Line $builder
        Add-Line $builder ("### {0}" -f ($heading -join ' — '))
        Add-Line $builder ((@($location, "$start - $end") | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) }) -join ' | ')
        Add-Line $builder (To-Text (Get-Value $role 'summary'))
        foreach ($highlight in (To-Array (Get-Value $role 'highlights'))) { Add-Line $builder "- $highlight" }
        $tech = To-Text (Get-Value $role 'technologies')
        if ($tech) { Add-Line $builder "**Technologies:** $tech" }
    }

    Add-Line $builder
    Add-Line $builder '## Projects'
    foreach ($project in (To-Array (Get-Value $ResumeData 'projects'))) {
        Add-Line $builder
        Add-Line $builder ("### {0}" -f (To-Text (Get-Value $project 'name')))
        Add-Line $builder (To-Text (Get-Value $project 'summary'))
        foreach ($highlight in (To-Array (Get-Value $project 'highlights'))) { Add-Line $builder "- $highlight" }
        $tech = To-Text (Get-Value $project 'technologies')
        if ($tech) { Add-Line $builder "**Technologies:** $tech" }
    }

    Add-Line $builder
    Add-Line $builder '## Education'
    foreach ($entry in (To-Array (Get-Value $ResumeData 'education'))) {
        Add-Line $builder
        Add-Line $builder ("### {0}" -f (To-Text (Get-Value $entry 'institution')))
        Add-Line $builder ((@((To-Text (Get-Value $entry 'degree')), (To-Text (Get-Value $entry 'field'))) | Where-Object { $_ }) -join ', ')
    }

    $research = To-Array (Get-Value $ResumeData 'researchInterests')
    if (@($research).Count -gt 0) {
        Add-Line $builder
        Add-Line $builder '## Research Interests'
        foreach ($item in $research) { Add-Line $builder ("- **{0}:** {1}" -f (To-Text (Get-Value $item 'name')), (To-Text (Get-Value $item 'summary'))) }
    }

    $builder.ToString().TrimEnd()
}
