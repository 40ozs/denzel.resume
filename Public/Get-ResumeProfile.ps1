function Get-ResumeProfile {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path)
    Set-StrictMode -Version Latest
    $importParameters = @{}
    if ($PSBoundParameters.ContainsKey('Path')) { $importParameters.Path = $Path }
    $resumeData = Import-ResumeData @importParameters
    $profile = if ($resumeData -is [System.Collections.IDictionary]) { $resumeData['profile'] } else { $resumeData.profile }
    [pscustomobject]@{
        Name     = if ($profile -is [System.Collections.IDictionary]) { $profile['name'] } else { $profile.name }
        Headline = if ($profile -is [System.Collections.IDictionary]) { $profile['headline'] } else { $profile.headline }
        Location = if ($profile -is [System.Collections.IDictionary]) { $profile['location'] } else { $profile.location }
        Email    = if ($profile -is [System.Collections.IDictionary]) { $profile['email'] } else { $profile.email }
        Website  = if ($profile -is [System.Collections.IDictionary]) { $profile['website'] } else { $profile.website }
        LinkedIn = if ($profile -is [System.Collections.IDictionary]) { $profile['linkedin'] } else { $profile.linkedin }
        GitHub   = if ($profile -is [System.Collections.IDictionary]) { $profile['github'] } else { $profile.github }
        Summary  = if ($profile -is [System.Collections.IDictionary]) { $profile['summary'] } else { $profile.summary }
    }
}
