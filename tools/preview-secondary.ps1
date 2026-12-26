param([ValidateSet('battle','route')][string]$Scene='battle', [switch]$CheckOnly)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
$primary=[System.Windows.Forms.Screen]::PrimaryScreen
$screens=@([System.Windows.Forms.Screen]::AllScreens | Where-Object {
    !$_.Primary -and $_.Bounds.Left -ge $primary.Bounds.Right -and $_.Bounds.Height -gt $_.Bounds.Width
})
if ($screens.Count -ne 1) { throw 'Secondary portrait display unavailable or ambiguous.' }
$area=$screens[0].WorkingArea
$height=if ($Scene -eq 'battle') {540} else {490}
if ($area.Width -lt 992 -or $area.Height -lt ($height+96)) { throw 'Secondary display too small.' }
$x=$area.X+[math]::Floor(($area.Width-960)/2)
$y=$area.Y+[math]::Floor(($area.Height-$height)/2)
Write-Output "Secondary preview at $x,$y 960x$height"
if ($CheckOnly) { return }
$project=Join-Path (Split-Path -Parent $PSScriptRoot) 'game'
$engine=Join-Path $project '.engine/Godot_v4.4.1-stable_win64.exe'
$log=Join-Path $project '.godot-secondary.log'
$argsList=@('--path',"`"$project`"",'--position',"$x,$y",'--resolution',"960x$height",'--rendering-method','gl_compatibility','--log-file',"`"$log`"",'--script',"preview_$Scene.gd",'--max-fps','60','--quit-after','420')
$process=Start-Process -FilePath $engine -ArgumentList $argsList -PassThru -Wait
$lines=Get-Content -LiteralPath $log -Raw
$expected=if ($Scene -eq 'battle') {'PASS armory grid'} else {'PASS route preview'}
if ($process.ExitCode -ne 0 -or $lines -match 'ERROR:' -or $lines -notmatch $expected) { throw $lines }
Write-Output $lines
