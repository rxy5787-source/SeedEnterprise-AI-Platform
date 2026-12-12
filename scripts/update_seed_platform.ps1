# Run from PowerShell; existing local database configuration is required.
$ErrorActionPreference = 'Stop'
function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program failed (exit $LASTEXITCODE). Stop and inspect output." }
}
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    foreach ($tool in @('git','python','mvn','corepack','java','node')) {
        Get-Command $tool -ErrorAction Stop | Out-Null
    }
    $branch = & git branch --show-current
    if ($LASTEXITCODE -ne 0 -or $branch -ne 'feature/b0-business-foundation') { throw 'Wrong branch.' }
    $dirty = & git status --porcelain
    if ($LASTEXITCODE -ne 0 -or $dirty) { throw 'Working tree is not clean. Save changes first.' }
    foreach ($port in @(48180,48181,48182,45173)) {
        if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) {
            throw "Application port $port is occupied. Stop the old application first."
        }
    }
    if (-not $env:SEED_MYSQL_DATABASE) { throw 'Set SEED_MYSQL_DATABASE explicitly to the existing database.' }
    Invoke-Checked git @('pull','--ff-only','origin','feature/b0-business-foundation')
    Invoke-Checked python @('scripts/migrate_seed_business.py')
    if ((Read-Host 'Confirm recoverable database backup and stopped application (type BACKUP)') -cne 'BACKUP') { throw 'Cancelled.' }
    Invoke-Checked python @('scripts/migrate_seed_business.py','--apply')
    Invoke-Checked python @('scripts/migrate_seed_business.py','--require-current')
    Invoke-Checked mvn @('-f','backend/pom.xml','-pl','yudao-server','-am','-Dmaven.test.skip=true','package')
    Push-Location frontend
    try { Invoke-Checked corepack @('pnpm','install','--frozen-lockfile') }
    finally { Pop-Location }
    Invoke-Checked python @('scripts/start_seed_platform.py')
}
finally { Pop-Location }
