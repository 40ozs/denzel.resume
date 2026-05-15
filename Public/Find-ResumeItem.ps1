function Find-ResumeItem {
    [CmdletBinding()]
    param(
        [Parameter()][ValidateNotNullOrEmpty()][string]$Path,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Query,
        [Parameter()][ValidateSet('All','Profile','Experience','Skills','Projects','Education','ResearchInterests')][string]$Section = 'All'
    )
    Set-StrictMode -Version Latest
    function Get-Value { param($InputObject, [string]$Name) if ($InputObject -is [System.Collections.IDictionary]) { $InputObject[$Name] } else { $InputObject.PSObject.Properties[$Name].Value } }
    function Test-Match { param($Value) if ($null -eq $Value) { return $false }; if ($Value -is [array]) { return [bool](@($Value) | Where-Object { Test-Match $_ }) }; return ([string]$Value) -like "*$Query*" }
    function New-Result { param($SectionName,$Name,$Field,$Value,$Item) [pscustomobject]@{ Section=$SectionName; Name=$Name; MatchField=$Field; MatchValue=$Value; Item=$Item } }
    function Search-Fields { param($SectionName,$Item,$Name,$Fields) foreach ($field in $Fields) { $value = Get-Value $Item $field; if (Test-Match $value) { New-Result $SectionName $Name $field $value $Item } } }
    $importParameters = @{}; if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $data = Import-ResumeData @importParameters
    $profile = Get-Value $data 'profile'; $experience = @(Get-Value $data 'experience'); $skills = @(Get-Value $data 'skills'); $projects = @(Get-Value $data 'projects'); $education = @(Get-Value $data 'education'); $research = @(Get-Value $data 'researchInterests')
    if ($Section -in @('All','Profile')) { Search-Fields 'Profile' $profile (Get-Value $profile 'name') @('name','headline','location','email','website','linkedin','github','summary') }
    if ($Section -in @('All','Experience')) { foreach ($item in $experience) { Search-Fields 'Experience' $item (Get-Value $item 'title') @('company','title','location','startDate','endDate','summary','highlights','technologies') } }
    if ($Section -in @('All','Skills')) { foreach ($item in $skills) { Search-Fields 'Skills' $item (Get-Value $item 'category') @('category','items') } }
    if ($Section -in @('All','Projects')) { foreach ($item in $projects) { Search-Fields 'Projects' $item (Get-Value $item 'name') @('name','summary','tags','highlights','technologies','url') } }
    if ($Section -in @('All','Education')) { foreach ($item in $education) { Search-Fields 'Education' $item (Get-Value $item 'institution') @('institution','degree','field','startDate','endDate','notes') } }
    if ($Section -in @('All','ResearchInterests')) { foreach ($item in $research) { Search-Fields 'ResearchInterests' $item (Get-Value $item 'name') @('name','summary','tags') } }
}
