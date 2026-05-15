function Get-ResumeSkill {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path, [Parameter()][ValidateNotNullOrEmpty()][string]$Category, [Parameter()][ValidateNotNullOrEmpty()][string]$Name)
    Set-StrictMode -Version Latest
    function Get-Value { param($InputObject, [string]$Name) if ($InputObject -is [System.Collections.IDictionary]) { $InputObject[$Name] } else { $InputObject.PSObject.Properties[$Name].Value } }
    function Match-Text { param($Value, [string]$Pattern) if ([string]::IsNullOrWhiteSpace($Pattern)) { $true } elseif ($null -eq $Value) { $false } else { [string]$Value -like "*$Pattern*" } }
    $importParameters = @{}; if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $resumeData = Import-ResumeData @importParameters
    $items = if ($resumeData -is [System.Collections.IDictionary]) { $resumeData['skills'] } else { $resumeData.skills }
    foreach ($item in @($items)) {
        $categoryValue = Get-Value $item 'category'; $skillItems = @(Get-Value $item 'items')
        if (-not (Match-Text $categoryValue $Category)) { continue }
        if ($PSBoundParameters.ContainsKey('Name') -and -not (@($skillItems) | Where-Object { Match-Text $_ $Name })) { continue }
        [pscustomobject]@{ Category = $categoryValue; SkillSummary = (@($skillItems) -join ' - '); Items = @($skillItems) }
    }
}
