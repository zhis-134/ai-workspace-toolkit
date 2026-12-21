$ErrorActionPreference = 'Stop'
$voice = New-Object -ComObject SAPI.SpVoice
$voice.Voice = $voice.GetVoices() | Where-Object { $_.GetDescription() -like '*Huihui*' } | Select-Object -First 1
$voice.Rate = 2
$parts = (Get-Content "$PSScriptRoot/../sample.srt" -Raw -Encoding utf8) -split '\r?\n\r?\n'
foreach ($index in 0,1) {
    $name = @('first','next')[$index]
    $dest = "$PSScriptRoot/public/$name.wav"
    if (Test-Path $dest) {throw 'audio exists'}
    $stream = New-Object -ComObject SAPI.SpFileStream
    $stream.Open($dest,3,$false)
    $voice.AudioOutputStream = $stream
    try { $voice.Speak((($parts[$index] -split '\r?\n' | Select-Object -Skip 2) -join '')) | Out-Null }
    finally { $stream.Close() }
}
