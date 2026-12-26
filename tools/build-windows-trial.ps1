$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$source=Join-Path $root 'game'
$engine=Join-Path $source '.engine/Godot_v4.4.1-stable_win64_console.exe'
$work=Join-Path $root ('dist/windows-trial/'+[guid]::NewGuid().ToString('N'))
$stage=Join-Path $work 'stage'
$out=Join-Path $work 'local'
New-Item -ItemType Directory -Path $stage,$out | Out-Null
Write-Output $work
$profilePath=Join-Path $work 'profile'
$template='Godot/export_templates/4.4.1.stable'
$templates=New-Item -ItemType Directory -Path (Join-Path $profilePath $template)
Copy-Item "$env:APPDATA/$template/windows_release_x86_64.exe" $templates.FullName
Get-ChildItem $source -File -Filter '*.gd' | Where-Object Name -NotMatch '^(test_|preview_|\.)' | Copy-Item -Destination $stage
foreach ($name in 'project.godot','battle.tscn','birth.json','routes.json','childhood.json') {
    Copy-Item (Join-Path $source $name) $stage
}
$config=Join-Path $stage 'project.godot'
$settings=Get-Content -LiteralPath $config
$settings | ForEach-Object {
    $_
    if ($_ -eq '[application]') {
        'config/use_custom_user_dir=true'
        'config/custom_user_dir_name="VoyageLocalTrial"'
    }
} | Set-Content -LiteralPath $config -Encoding utf8
foreach ($group in 'icons','ninja','terrain') {
    $folder=New-Item -ItemType Directory -Path (Join-Path $stage "art/$group")
    Get-ChildItem (Join-Path $source "art/$group") -File -Filter '*.png' | Copy-Item -Destination $folder.FullName
}
Copy-Item "$PSScriptRoot/windows-smoke.gd" $stage
Copy-Item "$source/art/SOURCES.md" $out
@'
[preset.0]
name="Windows Trial"
platform="Windows Desktop"
runnable=true
export_filter="all_resources"
include_filter="birth.json,childhood.json,routes.json"
exclude_filter=""
script_export_mode=2

[preset.0.options]
binary_format/architecture="x86_64"
binary_format/embed_pck=true
application/modify_resources=false
'@ | Set-Content "$stage/export_presets.cfg" -Encoding utf8
$exe=Join-Path $out 'VoyageTrial.exe'
foreach ($phase in 'import','export','smoke','write','read','boot') {
    $log=Join-Path $work "$phase.log"
    $program=$engine
    $parameters=@('--headless','--log-file',$log,'--path',$stage)
    if ($phase -eq 'import') { $parameters+='--import' }
    if ($phase -eq 'export') { $parameters+=@('--export-release','Windows Trial',$exe) }
    if ($phase -in 'smoke','write','read') {
        $program=$exe
        $parameters=@('--headless','--log-file',$log,'--script','res://windows-smoke.gd','--quit-after','120')
    }
    if ($phase -in 'write','read') { $parameters+=@('--',$phase) }
    if ($phase -eq 'boot') {
        $program=$exe
        $parameters=@('--headless','--log-file',$log,'--quit-after','10')
    }
    $process=Start-Process -FilePath $program -WorkingDirectory $out -ArgumentList ($parameters | ForEach-Object { '"'+$_+'"' }) -Environment @{APPDATA=$profilePath;LOCALAPPDATA=$profilePath} -WindowStyle Hidden -Wait -PassThru
    $lines=Get-Content $log -Raw
    if ($phase -in 'write','read' -and $lines -notmatch "PASS Windows $phase") {
        Get-Content $log -Tail 12
        throw "Missing Windows $phase result"
    }
    if ($process.ExitCode -ne 0 -or $lines -match 'ERROR:' -or ($phase -eq 'smoke' -and $lines -notmatch 'PASS Windows')) {
        Get-Content $log -Tail 12
        throw "Windows trial failed at $phase"
    }
}
foreach ($slot in 0,1) {
    $save=Join-Path $profilePath "VoyageLocalTrial/trial-smoke$slot.sav"
    if (!(Test-Path -LiteralPath $save -PathType Leaf)) { throw "Missing isolated slot $slot" }
}
@'
# 항해록 Windows x64 로컬 시험판

- VoyageTrial.exe에 게임 데이터가 포함되어 있습니다. 외부 배포용이 아닙니다.
- 새 항해와 설정은 %APPDATA%\VoyageLocalTrial 폴더에 저장됩니다. 개발판의 기록은 자동으로 옮기지 않습니다.
- Esc로 설정을 열어 효과음과 전투 모션을 변경할 수 있습니다. 효과음은 기본으로 꺼져 있습니다.
- 전투 중 숫자 1~9와 0으로 카드를 선택하고 Enter로 사용합니다. R은 재굴림, E는 턴 종료 버튼으로 이동합니다.
- Q로 적과 아군 화면을 전환합니다. A와 D로 이전 또는 다음 생존 아군을 선택합니다.
- 그래픽 출처는 SOURCES.md에서 확인할 수 있습니다.
'@ | Set-Content "$out/README.md" -Encoding utf8
Write-Output "PASS Windows local trial $exe"
