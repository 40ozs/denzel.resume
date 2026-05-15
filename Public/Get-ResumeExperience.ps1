function Get-ResumeExperience {
    [CmdletBinding()]
    param(
        [Parameter()][ValidateNotNullOrEmpty()][string]$Path,
        [Parameter()][ValidateNotNullOrEmpty()][string]$Company,
        [Parameter()][ValidateNotNullOrEmpty()][string]$Title,
        [Parameter()][ValidateNotNullOrEmpty()][string]$Technology,
        [Parameter()][switch]$Current
    )
    Set-StrictMode -Version Latest
    function Get-Value { param($InputObject, [string]$Name) if ($InputObject -is [System.Collections.IDictionary]) { $InputObject[$Name] } else { $InputObject.PSObject.Properties[$Name].Value } }
    function Match-Text { param($Value, [string]$Pattern) if ([string]::IsNullOrWhiteSpace($Pattern)) { $true } elseif ($null -eq $Value) { $false } else { [string]$Value -like "*$Pattern*" } }
    $importParameters = @{}; if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $resumeData = Import-ResumeData @importParameters
    $items = if ($resumeData -is [System.Collections.IDictionary]) { $resumeData['experience'] } else { $resumeData.experience }
    foreach ($item in @($items)) {
        $companyValue = Get-Value $item 'company'; $titleValue = Get-Value $item 'title'; $currentValue = Get-Value $item 'current'
        $technologyValues = @(Get-Value $item 'technologies')
        if (-not (Match-Text $companyValue $Company)) { continue }
        if (-not (Match-Text $titleValue $Title)) { continue }
        if ($PSBoundParameters.ContainsKey('Technology') -and -not (@($technologyValues) | Where-Object { Match-Text $_ $Technology })) { continue }
        if ($Current -and (-not [bool]$currentValue)) { continue }
        $locationValue = Get-Value $item 'location'; $startDateValue = Get-Value $item 'startDate'; $endDateValue = Get-Value $item 'endDate'
        $summaryValue = Get-Value $item 'summary'; $highlightValues = @(Get-Value $item 'highlights')
        $periodValue = if ([bool]$currentValue) { "$startDateValue - Present" } elseif ($endDateValue) { "$startDateValue - $endDateValue" } else { $startDateValue }
        [pscustomobject]@{
            Title             = $titleValue
            Company           = $companyValue
            Location          = $locationValue
            Period            = $periodValue
            Current           = [bool]$currentValue
            Summary           = $summaryValue
            TechnologySummary = (@($technologyValues) -join ' - ')
            HighlightText     = (@($highlightValues) | ForEach-Object { "- $_" }) -join [Environment]::NewLine
            Technologies      = @($technologyValues)
            Highlights        = @($highlightValues)
        }
    }
}
