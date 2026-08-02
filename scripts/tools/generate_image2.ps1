param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ImageGenArgs
)

$ErrorActionPreference = "Stop"

$projectRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$globalEnvPath = "D:\company\.env.image.local"
$localEnvPath = Join-Path $projectRoot ".env.image.local"

foreach ($envPath in @($globalEnvPath, $localEnvPath)) {
    if (Test-Path -LiteralPath $envPath) {
        Get-Content -LiteralPath $envPath | ForEach-Object {
            $line = $_.Trim()
            if ($line -eq "" -or $line.StartsWith("#")) {
                return
            }
            $parts = $line.Split("=", 2)
            if ($parts.Count -eq 2) {
                [Environment]::SetEnvironmentVariable($parts[0].Trim(), $parts[1].Trim(), "Process")
            }
        }
    }
}

$isDryRun = $ImageGenArgs -contains "--dry-run"

if (-not $env:OPENAI_API_KEY -and -not $isDryRun) {
    throw "OPENAI_API_KEY is not set. Set it in your user environment, D:\company\.env.image.local, or the project .env.image.local."
}

$env:OPENAI_BASE_URL = if ($env:IMAGE_OPENAI_BASE_URL) {
    $env:IMAGE_OPENAI_BASE_URL
} else {
    "https://api.86gamestore.com/v1"
}

$imageGen = "D:\company\Codex\.codex\skills\.system\imagegen\scripts\image_gen.py"
if (-not (Test-Path -LiteralPath $imageGen)) {
    throw "Image generation script not found: $imageGen"
}

python $imageGen @ImageGenArgs
