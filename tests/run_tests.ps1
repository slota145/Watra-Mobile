<#
Uruchamia wszystkie testy gry (tests/*.gd) w Godocie i podsumowuje wyniki.
Testy z oknem (zrzuty, mysz, interfejs) otwierają na chwilę okno gry; reszta działa bez okna.
Zapisy testów idą do user://test_savegame.json - prawdziwy zapis gracza zostaje nietknięty.

Użycie:  powershell -File tests/run_tests.ps1 [-Godot <ścieżka do Godot_v4.7.2-stable_win64_console.exe>]
Ścieżkę do Godota można też podać w zmiennej środowiskowej GODOT.
#>
param([string]$Godot = $env:GODOT)

$ErrorActionPreference = "Stop"
$project = Split-Path -Parent $PSScriptRoot
if (-not $Godot -or -not (Test-Path $Godot)) {
    Write-Host "Podaj ścieżkę do Godota: -Godot <plik .exe> albo zmienna GODOT" -ForegroundColor Red
    exit 2
}
$out = Join-Path ([System.IO.Path]::GetTempPath()) "watra_mobile_tests"
New-Item -ItemType Directory -Force $out | Out-Null

# [plik, czy potrzebuje okna]
$tests = @(
    @("test_project.gd", $false), @("test_prototype.gd", $false), @("test_horde.gd", $false), @("test_hero_levels.gd", $false), @("test_items.gd", $false), @("test_item_tiers.gd", $false), @("test_stash.gd", $false), @("test_skills.gd", $false), @("test_gems.gd", $false), @("test_auras.gd", $false), @("test_talismans.gd", $false), @("test_base.gd", $false), @("test_runes.gd", $false), @("test_market.gd", $false), @("test_tree.gd", $false), @("test_elements.gd", $false), @("test_glaive.gd", $false), @("test_hydrosphere.gd", $false), @("test_katana.gd", $false), @("test_bow.gd", $false), @("test_book.gd", $false), @("test_flooded.gd", $false), @("test_catacombs.gd", $false), @("test_plains.gd", $false), @("test_volcano.gd", $false), @("test_zmij.gd", $false), @("test_sky.gd", $false), @("test_goals.gd", $false), @("test_unlocks.gd", $false), @("test_characters.gd", $false), @("test_touch_ui.gd", $false), @("test_dev.gd", $false), @("test_uniques.gd", $false), @("test_loot_show.gd", $false), @("test_loot_filter.gd", $false), @("test_essences.gd", $false), @("test_scythe.gd", $false), @("test_hammer.gd", $false), @("test_rapier.gd", $false), @("test_frost.gd", $false), @("test_staff.gd", $false), @("test_forest.gd", $false), @("test_spear.gd", $false), @("test_temple.gd", $false), @("test_mine.gd", $false), @("test_tower.gd", $false), @("test_deeps.gd", $false), @("test_spare_weapon.gd", $false), @("test_trigger_gems.gd", $false), @("test_jewels.gd", $false), @("test_language.gd", $false), @("test_credits.gd", $false), @("test_sounds.gd", $false), @("test_hub.gd", $false), @("test_updater.gd", $false, "--with-updates")
)

Write-Host "Import zasobów..."
$p = Start-Process $Godot -ArgumentList "--path", $project, "--headless", "--import" -PassThru -NoNewWindow `
    -RedirectStandardOutput "$out\import_out.txt" -RedirectStandardError "$out\import_err.txt"
$p.WaitForExit(300000) | Out-Null

$failed = 0
foreach ($t in $tests) {
    $name = $t[0]
    $args = @("--path", $project)
    if ($t[1]) { $args += @("--resolution", "450x800") } else { $args += "--headless" }
    $args += @("-s", (Join-Path $PSScriptRoot $name))
    if ($t.Count -gt 2) { $args += @("--", $t[2]) }  # dodatkowy argument testu (np. --with-updates)
    $log = $name -replace "[^A-Za-z0-9_.]", "_"
    $p = Start-Process $Godot -ArgumentList $args -PassThru -NoNewWindow `
        -RedirectStandardOutput "$out\$log.out.txt" -RedirectStandardError "$out\$log.err.txt"
    $timeout = 180000
    if (-not $p.WaitForExit($timeout)) { $p.Kill(); Write-Host "[CZAS] $name" -ForegroundColor Red; $failed++; continue }
    $lines = Get-Content "$out\$log.out.txt" -Encoding UTF8
    # błędy skryptów i zgłaszane przez silnik pomyłki (zwolnione obiekty w listach, błędne wywołania)
    $errors = Get-Content "$out\$log.err.txt" -Encoding UTF8 | Select-String "SCRIPT ERROR|Parse Error|Attempted to|Error calling"
    $bad = $lines | Select-String -CaseSensitive "^FAIL|BLAD|: BLAD"
    $good = ($lines | Select-String "^OK|: OK|WYNIK: OK|^===").Count
    if ($errors -or $bad -or $good -eq 0) {
        $failed++
        Write-Host "[BŁĄD] $name" -ForegroundColor Red
        $bad | ForEach-Object { Write-Host "    $_" }
        $errors | Select-Object -First 5 | ForEach-Object { Write-Host "    $_" }
    } else {
        Write-Host "[OK]   $name ($good)" -ForegroundColor Green
    }
}
Write-Host ""
if ($failed -eq 0) { Write-Host "Wszystkie testy przeszły." -ForegroundColor Green } else { Write-Host "Nieudane: $failed" -ForegroundColor Red }
exit $failed
