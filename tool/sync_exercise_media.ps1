param(
  [switch]$Upload,
  [string]$ProjectRef = 'pnmdzdmtunepckcbcfzv'
)

$ErrorActionPreference = 'Stop'

$media = @(
  @{ Slug = 'bench-press'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/pectorals/barbell-bench-press.gif' },
  @{ Slug = 'barbell-squat'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/quads/barbell-wide-squat.gif' },
  @{ Slug = 'lat-pulldown'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/lats/cable-pulldown.gif' },
  @{ Slug = 'leg-press'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/quads/lever-alternate-leg-press.gif' },
  @{ Slug = 'conventional-deadlift'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/glutes/barbell-deadlift.gif' },
  @{ Slug = 'dumbbell-curl'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/biceps/dumbbell-alternate-biceps-curl.gif' },
  @{ Slug = 'triceps-pushdown'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/triceps/cable-pushdown-with-rope-attachment.gif' },
  @{ Slug = 'dumbbell-shoulder-press'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/delts/dumbbell-bench-seated-press.gif' },
  @{ Slug = 'lateral-raise'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/delts/dumbbell-lateral-raise.gif' },
  @{ Slug = 'seated-cable-row'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/upper-back/cable-seated-row.gif' },
  @{ Slug = 'face-pull'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/delts/cable-standing-rear-delt-row-with-rope.gif' },
  @{ Slug = 'machine-chest-press'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/pectorals/lever-decline-chest-press.gif' },
  @{ Slug = 'pull-up'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/lats/pull-up.gif' },
  @{ Slug = 'incline-dumbbell-press'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/pectorals/dumbbell-incline-bench-press.gif' },
  @{ Slug = 'seated-leg-curl'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/hamstrings/lever-seated-leg-curl.gif' },
  @{ Slug = 'leg-extension'; Url = 'https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/main/quads/lever-leg-extension.gif' }
)

$downloadRoot = Join-Path ([System.IO.Path]::GetTempPath()) 'fittrack-exercise-media'
New-Item -ItemType Directory -Force -Path $downloadRoot | Out-Null

foreach ($item in $media) {
  $directory = Join-Path $downloadRoot $item.Slug
  $target = Join-Path $directory 'exercise.gif'
  $partial = "$target.download"
  New-Item -ItemType Directory -Force -Path $directory | Out-Null
  Remove-Item -LiteralPath $partial -Force -ErrorAction SilentlyContinue

  $response = Invoke-WebRequest `
    -Uri $item.Url `
    -OutFile $partial `
    -PassThru `
    -UseBasicParsing
  if ($response.StatusCode -ne 200) {
    throw "Download failed for $($item.Slug): HTTP $($response.StatusCode)"
  }

  $contentType = [string]$response.Headers['Content-Type']
  if (-not $contentType.StartsWith('image/gif', [StringComparison]::OrdinalIgnoreCase)) {
    throw "Invalid content type for $($item.Slug): $contentType"
  }

  $stream = [System.IO.File]::OpenRead($partial)
  try {
    $headerBytes = New-Object byte[] 6
    if ($stream.Read($headerBytes, 0, 6) -ne 6) {
      throw "Downloaded file is too short for $($item.Slug)"
    }
    $signature = [System.Text.Encoding]::ASCII.GetString($headerBytes)
  } finally {
    $stream.Dispose()
  }

  if ($signature -notin @('GIF87a', 'GIF89a')) {
    throw "Invalid GIF signature for $($item.Slug): $signature"
  }

  Move-Item -LiteralPath $partial -Destination $target -Force
  $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
  $size = (Get-Item -LiteralPath $target).Length
  Write-Output "$($item.Slug) verified size=$size sha256=$hash"

  if ($Upload) {
    $destination = "ss:///exercise-media/exercises/$($item.Slug)/exercise.gif"
    $remoteDirectory = "ss:///exercise-media/exercises/$($item.Slug)/"
    $listing = & npx.cmd supabase@latest --experimental storage ls $remoteDirectory `
      --project-ref $ProjectRef
    if ($LASTEXITCODE -ne 0) {
      throw "Storage listing failed for $($item.Slug)"
    }
    $paths = ($listing | ConvertFrom-Json).paths
    if ($paths -contains 'exercise.gif') {
      Write-Output "$($item.Slug) already uploaded"
      continue
    }

    Push-Location $directory
    try {
      & npx.cmd supabase@latest --experimental storage cp 'exercise.gif' $destination `
        --project-ref $ProjectRef `
        --content-type image/gif `
        --cache-control 'public, max-age=31536000, immutable' `
        --yes
      if ($LASTEXITCODE -ne 0) {
        throw "Storage upload failed for $($item.Slug)"
      }
    } finally {
      Pop-Location
    }
  }
}

Write-Output "Validated $($media.Count) exercise GIF files in $downloadRoot"
