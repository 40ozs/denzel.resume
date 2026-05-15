function Test-ResumeData {
    [CmdletBinding()]
    param([Parameter()][ValidateNotNullOrEmpty()][string]$Path)
    Set-StrictMode -Version Latest
    $errors = [System.Collections.Generic.List[string]]::new(); $warnings = [System.Collections.Generic.List[string]]::new(); $resolvedPath = $null
    try { $p=@{}; if ($PSBoundParameters.ContainsKey('Path')) { $p.Path=$Path }; $resolvedPath = Resolve-ResumeDataPath @p } catch { $errors.Add($_.Exception.Message); return [pscustomobject]@{ IsValid=$false; Path=$Path; Errors=@($errors); Warnings=@($warnings) } }
    try { $convertFromYaml = Import-ResumeYamlParser -PassThru } catch { $errors.Add($_.Exception.Message); return [pscustomobject]@{ IsValid=$false; Path=$resolvedPath; Errors=@($errors); Warnings=@($warnings) } }
    try { $yamlContent = Get-Content -LiteralPath $resolvedPath -Raw -ErrorAction Stop } catch { $errors.Add("Failed to read resume YAML data from '$resolvedPath'. Error: $($_.Exception.Message)"); return [pscustomobject]@{ IsValid=$false; Path=$resolvedPath; Errors=@($errors); Warnings=@($warnings) } }
    if ([string]::IsNullOrWhiteSpace($yamlContent)) { $errors.Add("Resume YAML data file is empty: $resolvedPath"); return [pscustomobject]@{ IsValid=$false; Path=$resolvedPath; Errors=@($errors); Warnings=@($warnings) } }
    try { $parsedData = & $convertFromYaml -Yaml $yamlContent } catch { $errors.Add("Failed to parse resume YAML data from '$resolvedPath'. Error: $($_.Exception.Message)"); return [pscustomobject]@{ IsValid=$false; Path=$resolvedPath; Errors=@($errors); Warnings=@($warnings) } }
    $shapeResult = Test-ResumeDataShape -Data $parsedData -Path $resolvedPath
    foreach ($e in $shapeResult.Errors) { $errors.Add($e) }; foreach ($w in $shapeResult.Warnings) { $warnings.Add($w) }
    [pscustomobject]@{ IsValid=($errors.Count -eq 0); Path=$resolvedPath; Errors=@($errors); Warnings=@($warnings) }
}
