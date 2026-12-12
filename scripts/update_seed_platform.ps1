# Run from PowerShell. -Since must be the commit currently running locally.
param([string]$Since, [switch]$Full)
$ErrorActionPreference = 'Stop'
function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program failed (exit $LASTEXITCODE). Stop and inspect output." }
}
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    foreach ($tool in @('git')) {
        Get-Command $tool -ErrorAction Stop | Out-Null
    }
    $branch = & git branch --show-current
    if ($LASTEXITCODE -ne 0 -or $branch -ne 'feature/b0-business-foundation') { throw 'Wrong branch.' }
    $dirty = & git status --porcelain
    if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Working tree is not clean. Save changes first.' }
    if (-not $Since -and -not $Full -and (Test-Path runtime/launcher-state.json)) {
        try {
            $state = Get-Content runtime/launcher-state.json -Raw | ConvertFrom-Json
            $launcher = Get-CimInstance Win32_Process -Filter "ProcessId = $($state.launcher_pid)"
            $frontend = Get-NetTCPConnection -State Listen -LocalPort 45173 -ErrorAction SilentlyContinue
            if ($launcher -and $launcher.CommandLine -match 'start_seed_platform\.py' -and
                @($frontend | Where-Object { $_.OwningProcess -eq $state.services.frontend }).Count -gt 0 -and
                $state.revision -match '^[0-9a-f]{40}
    if ($Since -and -not $Full) {
        Invoke-Checked git @('merge-base','--is-ancestor',$Since,'HEAD')
        $changed = @(& git diff --name-only --no-renames $Since HEAD)
        if ($LASTEXITCODE -ne 0) { throw 'Cannot determine changed files.' }
        $unsafe = @($changed | Where-Object { $_ -notmatch '^(frontend/src/|frontend/public/|docs/|README\.md$|database/business/manual/)' })
        if ($unsafe.Count -eq 0 -and (Get-NetTCPConnection -State Listen -LocalPort 45173 -ErrorAction SilentlyContinue)) {
            Write-Host 'Only frontend source or documentation changed. Existing Vite server may hot reload; refresh and sign in again. No database writes or rebuild.'
            return
        }
        Write-Host 'Full restart required or frontend not running. No services will be killed automatically.'
    }
    # Resolve Maven only from explicit, conventional installation locations.
    if (-not (Get-Command mvn -ErrorAction SilentlyContinue)) {
        foreach ($homePath in @($env:MAVEN_HOME,$env:M2_HOME)) {
            if ($homePath -and (Test-Path (Join-Path $homePath 'bin\mvn.cmd'))) {
                $env:Path = (Join-Path $homePath 'bin') + ';' + $env:Path
                break
            }
        }
    }
    $build = $true
    if ($Since -and -not $Full -and (Test-Path backend/yudao-server/target/yudao-server.jar)) {
        $build = @($changed | Where-Object { $_ -match '^backend/' }).Count -gt 0
    }
    $tools = @('python','java','node')
    if ($build) { $tools += 'mvn' }
    foreach ($tool in $tools) {
        Get-Command $tool -ErrorAction Stop | Out-Null
    }
    foreach ($port in @(48180,48181,48182,45173)) {
        if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) {
            throw "Application port $port is occupied. Stop the old application first."
        }
    }
    if (-not $env:SEED_MYSQL_DATABASE) { throw 'Set SEED_MYSQL_DATABASE explicitly to the existing database.' }
    $plan = @(& python scripts/migrate_seed_business.py)
    if ($LASTEXITCODE -ne 0) { throw 'Migration plan failed. No SQL applied.' }
    $plan | Write-Host
    if (@($plan | Where-Object { $_ -match '^V\d+ PENDING ' }).Count -gt 0) {
        if ((Read-Host 'Confirm recoverable database backup and stopped application (type BACKUP)') -cne 'BACKUP') { throw 'Cancelled.' }
        Invoke-Checked python @('scripts/migrate_seed_business.py','--apply')
    }
    Invoke-Checked python @('scripts/migrate_seed_business.py','--require-current')
    if ($build) { Invoke-Checked mvn @('-f','backend/pom.xml','-pl','yudao-server','-am','-Dmaven.test.skip=true','package') }
    else { Write-Host 'Reusing existing backend jar; no backend source changes since supplied baseline.' }
    $install = $true
    if ($Since -and -not $Full -and (Test-Path frontend/node_modules/vite/bin/vite.js)) {
        $install = @($changed | Where-Object { $_ -match '^frontend/(package\.json|pnpm-lock\.yaml|\.npmrc|pnpm-workspace\.yaml|patches/)' }).Count -gt 0
    }
    if ($install) {
        Get-Command corepack -ErrorAction Stop | Out-Null
        Push-Location frontend
        try { Invoke-Checked corepack @('pnpm','install','--frozen-lockfile') }
        finally { Pop-Location }
    }
    $env:SEED_LAUNCH_REVISION = (& git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Cannot record launch revision.' }
    Invoke-Checked python @('scripts/start_seed_platform.py')
}
finally { Pop-Location }
) {
                $Since = $state.revision
                Write-Host "Detected running revision: $Since"
            }
        } catch { Write-Warning 'Cannot verify running revision; using conservative full update.' }
    }
    Invoke-Checked git @('pull','--ff-only','origin','feature/b0-business-foundation')
    if ($Since -and -not $Full) {
        Invoke-Checked git @('merge-base','--is-ancestor',$Since,'HEAD')
        $changed = @(& git diff --name-only --no-renames $Since HEAD)
        if ($LASTEXITCODE -ne 0) { throw 'Cannot determine changed files.' }
        $unsafe = @($changed | Where-Object { $_ -notmatch '^(frontend/src/|frontend/public/|docs/|README\.md$|database/business/manual/)' })
        if ($unsafe.Count -eq 0 -and (Get-NetTCPConnection -State Listen -LocalPort 45173 -ErrorAction SilentlyContinue)) {
            Write-Host 'Only frontend source or documentation changed. Existing Vite server may hot reload; refresh and sign in again. No database writes or rebuild.'
            return
        }
        Write-Host 'Full restart required or frontend not running. No services will be killed automatically.'
    }
    # Resolve Maven only from explicit, conventional installation locations.
    if (-not (Get-Command mvn -ErrorAction SilentlyContinue)) {
        foreach ($homePath in @($env:MAVEN_HOME,$env:M2_HOME)) {
            if ($homePath -and (Test-Path (Join-Path $homePath 'bin\mvn.cmd'))) {
                $env:Path = (Join-Path $homePath 'bin') + ';' + $env:Path
                break
            }
        }
    }
    $build = $true
    if ($Since -and -not $Full -and (Test-Path backend/yudao-server/target/yudao-server.jar)) {
        $build = @($changed | Where-Object { $_ -match '^backend/' }).Count -gt 0
    }
    $tools = @('python','java','node')
    if ($build) { $tools += 'mvn' }
    foreach ($tool in $tools) {
        Get-Command $tool -ErrorAction Stop | Out-Null
    }
    foreach ($port in @(48180,48181,48182,45173)) {
        if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) {
            throw "Application port $port is occupied. Stop the old application first."
        }
    }
    if (-not $env:SEED_MYSQL_DATABASE) { throw 'Set SEED_MYSQL_DATABASE explicitly to the existing database.' }
    $plan = @(& python scripts/migrate_seed_business.py)
    if ($LASTEXITCODE -ne 0) { throw 'Migration plan failed. No SQL applied.' }
    $plan | Write-Host
    if (@($plan | Where-Object { $_ -match '^V\d+ PENDING ' }).Count -gt 0) {
        if ((Read-Host 'Confirm recoverable database backup and stopped application (type BACKUP)') -cne 'BACKUP') { throw 'Cancelled.' }
        Invoke-Checked python @('scripts/migrate_seed_business.py','--apply')
    }
    Invoke-Checked python @('scripts/migrate_seed_business.py','--require-current')
    if ($build) { Invoke-Checked mvn @('-f','backend/pom.xml','-pl','yudao-server','-am','-Dmaven.test.skip=true','package') }
    else { Write-Host 'Reusing existing backend jar; no backend source changes since supplied baseline.' }
    $install = $true
    if ($Since -and -not $Full -and (Test-Path frontend/node_modules/vite/bin/vite.js)) {
        $install = @($changed | Where-Object { $_ -match '^frontend/(package\.json|pnpm-lock\.yaml|\.npmrc|pnpm-workspace\.yaml|patches/)' }).Count -gt 0
    }
    if ($install) {
        Get-Command corepack -ErrorAction Stop | Out-Null
        Push-Location frontend
        try { Invoke-Checked corepack @('pnpm','install','--frozen-lockfile') }
        finally { Pop-Location }
    }
    Invoke-Checked python @('scripts/start_seed_platform.py')
}
finally { Pop-Location }
