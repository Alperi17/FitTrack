$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$migrationRoot = Join-Path $projectRoot 'supabase\migrations'
$schemaPath = Join-Path $migrationRoot '20260810000100_phase1_schema.sql'
$rlsPath = Join-Path $migrationRoot '20260810000200_phase1_rls.sql'
$seedPath = Join-Path $migrationRoot '20260810000300_phase1_seed.sql'

$schema = Get-Content -Raw -LiteralPath $schemaPath
$rls = Get-Content -Raw -LiteralPath $rlsPath
$seed = Get-Content -Raw -LiteralPath $seedPath

$expectedTables = @(
  'profiles',
  'user_targets',
  'user_access',
  'exercises',
  'exercise_media',
  'program_templates',
  'program_template_days',
  'program_template_exercises',
  'user_programs',
  'user_program_days',
  'user_program_exercises',
  'workout_sessions',
  'workout_session_exercises',
  'workout_sets',
  'meal_types',
  'foods',
  'food_entries',
  'favorite_foods',
  'water_entries',
  'body_measurements',
  'personal_records',
  'notification_preferences'
)

function Assert-EqualSet {
  param(
    [Parameter(Mandatory)] [string[]] $Expected,
    [Parameter(Mandatory)] [string[]] $Actual,
    [Parameter(Mandatory)] [string] $Label
  )

  $difference = Compare-Object ($Expected | Sort-Object) ($Actual | Sort-Object)
  if ($difference) {
    throw "$Label eslesmiyor:`n$($difference | Out-String)"
  }
}

function Get-SqlBlock {
  param(
    [Parameter(Mandatory)] [string] $Sql,
    [Parameter(Mandatory)] [string] $TableName
  )

  $pattern = "(?s)insert\s+into\s+public\.$TableName\s*\(.*?\)\s*values\s*(?<rows>.*?)\s*on\s+conflict"
  $match = [regex]::Match($Sql, $pattern)
  if (-not $match.Success) {
    throw "$TableName seed blogu bulunamadi."
  }

  return $match.Groups['rows'].Value
}

foreach ($migration in @($schema, $rls, $seed)) {
  if ($migration -notmatch '(?is)^\s*begin\s*;.*commit\s*;\s*$') {
    throw 'Bir migration BEGIN/COMMIT transaction sinirlari icinde degil.'
  }
}

$schemaTables = [regex]::Matches(
  $schema,
  '(?im)^create\s+table\s+public\.([a-z_]+)'
) | ForEach-Object { $_.Groups[1].Value }

$rlsTables = [regex]::Matches(
  $rls,
  '(?im)^alter\s+table\s+public\.([a-z_]+)\s+enable\s+row\s+level\s+security'
) | ForEach-Object { $_.Groups[1].Value }

Assert-EqualSet -Expected $expectedTables -Actual $schemaTables -Label 'Schema tablolari'
Assert-EqualSet -Expected $expectedTables -Actual $rlsTables -Label 'RLS tablolari'

$requiredParentPolicies = @(
  'user_program_days_manage_through_parent',
  'user_program_exercises_manage_through_parent',
  'workout_session_exercises_manage_through_parent',
  'workout_sets_manage_through_parent',
  'food_entries_insert_own',
  'favorite_foods_insert_own_visible_food',
  'personal_records_insert_own'
)

foreach ($policy in $requiredParentPolicies) {
  if ($rls -notmatch "(?im)^create\s+policy\s+$policy\b") {
    throw "Beklenen parent ownership policy bulunamadi: $policy"
  }
}

$exerciseRows = Get-SqlBlock -Sql $seed -TableName 'exercises'
$exerciseSlugs = [regex]::Matches(
  $exerciseRows,
  "(?m)^\s*\(\s*'[^']+'\s*,\s*'(?<slug>[a-z0-9-]+)'"
) | ForEach-Object { $_.Groups['slug'].Value }

$programRows = Get-SqlBlock -Sql $seed -TableName 'program_templates'
$programSlugs = [regex]::Matches(
  $programRows,
  "(?m)^\s*\(\s*'[^']+'\s*,\s*'(?<slug>[a-z0-9-]+)'"
) | ForEach-Object { $_.Groups['slug'].Value }

$foodRows = Get-SqlBlock -Sql $seed -TableName 'foods'
$foodSlugs = [regex]::Matches(
  $foodRows,
  "(?m)^\s*\(\s*'[^']+'\s*,\s*'(?<slug>[a-z0-9-]+)'"
) | ForEach-Object { $_.Groups['slug'].Value }

$mealRows = Get-SqlBlock -Sql $seed -TableName 'meal_types'
$mealSlugs = [regex]::Matches(
  $mealRows,
  "(?m)^\s*\(\s*'[^']+'\s*,\s*'(?<slug>[a-z0-9-]+)'"
) | ForEach-Object { $_.Groups['slug'].Value }

$programExerciseReferences = [regex]::Matches(
  $seed,
  "(?m)^\s*\('(?<program>[a-z0-9-]+)'\s*,\s*\d+\s*,\s*\d+\s*,\s*'(?<exercise>[a-z0-9-]+)'"
)

$missingExercises = $programExerciseReferences |
  ForEach-Object { $_.Groups['exercise'].Value } |
  Where-Object { $_ -notin $exerciseSlugs } |
  Sort-Object -Unique

$missingPrograms = $programExerciseReferences |
  ForEach-Object { $_.Groups['program'].Value } |
  Where-Object { $_ -notin $programSlugs } |
  Sort-Object -Unique

if ($missingExercises) {
  throw "Programlarda seed edilmeyen egzersiz slug'lari var: $($missingExercises -join ', ')"
}

if ($missingPrograms) {
  throw "Egzersiz satirlarinda seed edilmeyen program slug'lari var: $($missingPrograms -join ', ')"
}

$expectedCounts = @{
  Exercises = 60
  Programs = 4
  ProgramExercises = 72
  MealTypes = 4
  Foods = 30
}

$actualCounts = @{
  Exercises = $exerciseSlugs.Count
  Programs = $programSlugs.Count
  ProgramExercises = $programExerciseReferences.Count
  MealTypes = $mealSlugs.Count
  Foods = $foodSlugs.Count
}

foreach ($key in $expectedCounts.Keys) {
  if ($actualCounts[$key] -ne $expectedCounts[$key]) {
    throw "$key seed sayisi beklenenden farkli. Beklenen: $($expectedCounts[$key]), bulunan: $($actualCounts[$key])"
  }
}

Write-Output "Phase 1 static validation passed."
Write-Output "Tables/RLS: $($expectedTables.Count)/$($rlsTables.Count)"
Write-Output "Seeds: $($actualCounts.Exercises) exercises, $($actualCounts.Programs) programs, $($actualCounts.ProgramExercises) program exercises, $($actualCounts.MealTypes) meal types, $($actualCounts.Foods) foods"
