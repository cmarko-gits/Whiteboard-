$ErrorActionPreference = 'Stop'
$workspace = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
$fixtureParent = Join-Path $workspace 'artifacts'
$fixtureRoot = Join-Path $fixtureParent ('license-fetch-test-' + [Guid]::NewGuid().ToString('N'))
$originalGradleHome = $env:GRADLE_USER_HOME
$script:pomFixture = $null

class PomFixtureException : System.Exception {
    [object] $Response
    PomFixtureException([int] $status, [int] $retryAfter) : base('Simulated metadata response') {
        $retry = if ($retryAfter -gt 0) { [pscustomobject]@{ Delta = [TimeSpan]::FromSeconds($retryAfter); Date = $null } } else { $null }
        $this.Response = [pscustomobject]@{ StatusCode = $status; Headers = [pscustomobject]@{ RetryAfter = $retry } }
    }
}

function Invoke-WebRequest {
    param([string] $Uri, [string] $OutFile, [int] $TimeoutSec)
    if ($Uri -cne 'https://repo.maven.apache.org/maven2/fixture/example/1.0/example-1.0.pom' -or $TimeoutSec -ne 20) {
        throw 'Unexpected network destination or unbounded timeout.'
    }
    $script:pomFixture.calls++
    # Real HTTP failures can leave an output file behind. The next attempt must
    # replace it, and a permanent failure must never publish it as cached metadata.
    [IO.File]::WriteAllText($OutFile, '<partial-response>')
    if ($script:pomFixture.calls -le $script:pomFixture.failures) {
        if ($script:pomFixture.status -eq 0) { throw [Net.Http.HttpRequestException]::new('Simulated connection failure') }
        throw [PomFixtureException]::new($script:pomFixture.status, $script:pomFixture.retryAfter)
    }
    [IO.File]::WriteAllText($OutFile, $script:pomFixture.content)
}

function Start-Sleep {
    param([int] $Seconds)
    if ($Seconds -lt 1 -or $Seconds -gt 20) { throw 'Metadata retry delay escaped its bound.' }
    $script:pomFixture.delays.Add($Seconds)
}

function Invoke-LicenseFixture {
    param([string] $Name, [int] $Failures, [int] $Status, [int] $ExpectedCalls,
        [bool] $ExpectedMetadata, [string] $Content, [int] $RetryAfter = 0)
    $caseDirectory = Join-Path $fixtureRoot $Name
    New-Item -ItemType Directory -Path $caseDirectory -Force | Out-Null
    $inventory = Join-Path $caseDirectory 'runtime.tsv'
    "package`tversion`nfixture:example`t1.0" | Set-Content -LiteralPath $inventory -Encoding utf8
    $report = Join-Path $caseDirectory 'licenses.json'
    $script:pomFixture = @{ calls = 0; failures = $Failures; status = $Status; retryAfter = $RetryAfter;
        content = $Content; delays = [Collections.Generic.List[int]]::new() }
    . (Join-Path $PSScriptRoot 'Get-DependencyLicenses.ps1') -RuntimeInventory $inventory -OutputPath $report -FetchMissing | Out-Null
    $items = @(Get-Content -LiteralPath $report -Raw | ConvertFrom-Json)
    $available = $items.Count -eq 1 -and $items[0].Licenses.Count -eq 1 -and $items[0].Licenses[0].Name -ceq 'Apache-2.0'
    $cached = Join-Path $caseDirectory 'license-poms/fixture-example-1.0.pom'
    if ($script:pomFixture.calls -ne $ExpectedCalls -or $available -ne $ExpectedMetadata -or
        (Test-Path -LiteralPath $cached) -ne $ExpectedMetadata -or
        @(Get-ChildItem -LiteralPath (Split-Path $cached) -Filter '*.download-*').Count) {
        throw "Incorrect fetch, cache or metadata outcome for $Name."
    }
    if ($ExpectedMetadata) {
        # An already validated cache entry must work without any network call.
        $script:pomFixture.calls = 0
        $script:pomFixture.failures = 99
        . (Join-Path $PSScriptRoot 'Get-DependencyLicenses.ps1') -RuntimeInventory $inventory -OutputPath $report -FetchMissing | Out-Null
        if ($script:pomFixture.calls -ne 0) { throw 'A validated cache entry was downloaded again.' }
    } else {
        $rejected = $false
        try {
            & (Join-Path $PSScriptRoot 'Build-LicenseNotices.ps1') -LicenseReport $report -ApkPath 'must-not-be-opened.apk' -Verify | Out-Null
        } catch {
            if ($_.Exception.Message -notlike 'Resolve missing license metadata*') { throw }
            $rejected = $true
        }
        if (-not $rejected) { throw 'Unresolved metadata bypassed the application notice gate.' }
    }
    Write-Output "PASS: $Name"
}

try {
    New-Item -ItemType Directory -Path $fixtureRoot -Force | Out-Null
    $env:GRADLE_USER_HOME = Join-Path $fixtureRoot 'empty-gradle-cache'
    $pom = '<project><url>https://example.invalid/project</url><licenses><license><name>Apache-2.0</name><url>https://www.apache.org/licenses/LICENSE-2.0</url></license></licenses></project>'
    Invoke-LicenseFixture 'partial-429-then-success' 1 429 2 $true $pom -RetryAfter 3
    if ($script:pomFixture.delays.Count -ne 1 -or $script:pomFixture.delays[0] -ne 3) { throw 'Retry-After was not honored.' }
    Invoke-LicenseFixture 'permanent-404' 9 404 1 $false $pom
    if ($script:pomFixture.delays.Count) { throw 'A permanent failure was retried.' }
    Invoke-LicenseFixture 'bounded-503-exhaustion' 9 503 3 $false $pom
    if (($script:pomFixture.delays -join ',') -cne '2,4') { throw 'Transient retry delays were not bounded.' }
    Invoke-LicenseFixture 'connection-failure-then-success' 1 0 2 $true $pom
    Invoke-LicenseFixture 'long-retry-after-fails-closed' 9 429 1 $false $pom -RetryAfter 60
    if ($script:pomFixture.delays.Count) { throw 'A long server backoff blocked the job.' }
    Invoke-LicenseFixture 'html-response-rejected' 0 0 1 $false '<html><body>Service unavailable</body></html>'
    Invoke-LicenseFixture 'external-entity-rejected' 0 0 1 $false '<!DOCTYPE project [<!ENTITY external SYSTEM "file:///must-not-be-read">]><project><url>&external;</url></project>'
    Invoke-LicenseFixture 'empty-response-rejected' 0 0 1 $false ''
    Write-Output 'PASS: bounded metadata retrieval; atomic validated cache; unresolved licenses still fail closed. No network or device calls.'
} finally {
    $env:GRADLE_USER_HOME = $originalGradleHome
    $resolvedFixture = [IO.Path]::GetFullPath($fixtureRoot)
    $allowedParent = [IO.Path]::GetFullPath($fixtureParent).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
    if (-not $resolvedFixture.StartsWith($allowedParent, [StringComparison]::OrdinalIgnoreCase) -or
        [IO.Path]::GetFileName($resolvedFixture) -notmatch '^license-fetch-test-[a-f0-9]{32}$') {
        throw 'Refusing fixture cleanup outside the owned directory.'
    }
    if (Test-Path -LiteralPath $resolvedFixture) {
        $ownedItems = @((Get-Item -LiteralPath $resolvedFixture -Force)) + @(Get-ChildItem -LiteralPath $resolvedFixture -Force -Recurse)
        if (@($ownedItems | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }).Count) {
            throw 'Refusing fixture cleanup through a reparse point.'
        }
        Remove-Item -LiteralPath $resolvedFixture -Recurse -Force
    }
    $script:pomFixture = $null
}
