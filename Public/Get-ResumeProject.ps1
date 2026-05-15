function Get-ResumeProject {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path, [Parameter()][ValidateNotNullOrEmpty()][string]$Name, [Parameter()][ValidateNotNullOrEmpty()][string]$Tag, [Parameter()][ValidateNotNullOrEmpty()][string]$Technology)
    Set-StrictMode -Version Latest
    function Get-Value { param($InputObject, [string]$Name) if ($InputObject -is [System.Collections.IDictionary]) { $InputObject[$Name] } else { $InputObject.PSObject.Properties[$Name].Value } }
    function Match-Text { param($Value, [string]$Pattern) if ([string]::IsNullOrWhiteSpace($Pattern)) { $true } elseif ($null -eq $Value) { $false } else { [string]$Value -like "*$Pattern*" } }
    $importParameters = @{}; if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $resumeData = Import-ResumeData @importParameters
    $items = if ($resumeData -is [System.Collections.IDictionary]) { $resumeData['projects'] } else { $resumeData.projects }
    foreach ($project in @($items)) {
        $nameValue = Get-Value $project 'name'; $tagValues = @(Get-Value $project 'tags'); $technologyValues = @(Get-Value $project 'technologies')
        if (-not (Match-Text $nameValue $Name)) { continue }
        if ($PSBoundParameters.ContainsKey('Tag') -and -not (@($tagValues) | Where-Object { Match-Text $_ $Tag })) { continue }
        if ($PSBoundParameters.ContainsKey('Technology') -and -not (@($technologyValues) | Where-Object { Match-Text $_ $Technology })) { continue }
        $summaryValue = Get-Value $project 'summary'; $highlightValues = @(Get-Value $project 'highlights'); $urlValue = Get-Value $project 'url'
        [pscustomobject]@{
            Name              = $nameValue
            Summary           = $summaryValue
            TagSummary        = (@($tagValues) -join ' - ')
            TechnologySummary = (@($technologyValues) -join ' - ')
            HighlightsText    = (@($highlightValues) | ForEach-Object { "- $_" }) -join [Environment]::NewLine
            Tags              = @($tagValues)
            Technologies      = @($technologyValues)
            Highlights        = @($highlightValues)
            Url               = $urlValue
        }
    }
}
