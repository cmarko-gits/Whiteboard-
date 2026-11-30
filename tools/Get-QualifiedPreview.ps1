# Only this immutable, already qualified candidate may be used by the additional matrix.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or -not $IsLinux -or -not $env:GITHUB_TOKEN) {
    throw 'This download is restricted to the read-only Linux qualification job.'
}
$source = 'b34fc7da2bf6c484aab5cb6d0b3182d7873b6820'
if ((git rev-parse HEAD).Trim() -cne $source) { throw 'Not the pinned qualified candidate checkout.' }
$directory = Join-Path $PWD 'artifacts/qa-extra'
New-Item -ItemType Directory -Path $directory -Force | Out-Null
$headers = @{ 'User-Agent' = 'Whiteboard-qualification'; Authorization = "Bearer $env:GITHUB_TOKEN" }
$client = $null
$zip = $null
$memory = $null
try {
    $url = 'https://api.github.com/repos/cmarko-gits/Whiteboard-/actions/artifacts/15341013690'
    $metadata = Invoke-RestMethod -Uri $url -Headers $headers
    if ($metadata.expired -or $metadata.size_in_bytes -gt 33554432 -or $metadata.workflow_run.head_sha -cne $source) {
        throw 'The pinned artifact is expired, oversized or from another source. No latest fallback is allowed.'
    }
    $client = [Net.Http.HttpClient]::new()
    $client.DefaultRequestHeaders.Add('User-Agent', 'Whiteboard-qualification')
    $client.DefaultRequestHeaders.Add('Authorization', $headers.Authorization)
    $bytes = $client.GetByteArrayAsync("$url/zip").GetAwaiter().GetResult()
    $archiveHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    if ($bytes.Length -gt 33554432 -or $archiveHash -cne '7CCCA71D44B8B467040F8A65A5E246AC4C0EA0E33625B704BC024830F70CFDB4') {
        throw 'Pinned artifact archive digest mismatch.'
    }
    $memory = [IO.MemoryStream]::new($bytes, $false)
    $zip = [IO.Compression.ZipArchive]::new($memory, [IO.Compression.ZipArchiveMode]::Read)
    $entries = @($zip.Entries | Where-Object FullName -ceq 'artifacts/device-release/whiteboard-ci-preview.apk')
    if ($entries.Count -ne 1 -or $entries[0].Length -gt 8388608) { throw 'Missing unique bounded preview entry.' }
    $stream = $entries[0].Open()
    $payload = [IO.MemoryStream]::new()
    try { $stream.CopyTo($payload); $apk = $payload.ToArray() } finally { $stream.Dispose(); $payload.Dispose() }
    $apkHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($apk))
    if ($apkHash -cne 'D99E75DDCCD83A9D4D58601EE6B7E23EC841F84D08FB5C16DE133FBD3C4AD4D8') {
        throw 'Qualified APK digest mismatch.'
    }
    [IO.File]::WriteAllBytes((Join-Path $directory 'qualified-preview.apk'), $apk)
    [ordered]@{
        sourceCommit = $source; originalRunId = 46336107291; artifactId = 15341013690
        archiveSha256 = $archiveHash; apkSha256 = $apkHash; entry = $entries[0].FullName
        bytes = $apk.Length; downloadedAtUtc = [datetime]::UtcNow.ToString('o')
        scope = 'Original qualified R8 binary, ephemeral CI development certificate; no owner key or new distribution package.'
    } | ConvertTo-Json | Set-Content (Join-Path $directory 'qualified-preview-provenance.json')
} finally {
    if ($zip) { $zip.Dispose() }; if ($memory) { $memory.Dispose() }; if ($client) { $client.Dispose() }
    $headers.Clear()
}
