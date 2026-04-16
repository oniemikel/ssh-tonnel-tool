# 設定の入力
$RemoteIP    = Read-Host "SSHサーバーのパブリックIP"
$User        = Read-Host "ユーザー名 (デフォルト: opc)"
if ($User -eq "") { $User = "opc" }

$SSHPort     = Read-Host "SSH接続ポート番号 (デフォルト: 22)"
if ($SSHPort -eq "") { $SSHPort = "22" }

$KeyFile     = Read-Host "秘密鍵のパス (例: ~/.ssh/id_rsa)"
$LocalPort   = Read-Host "手元のPCで使うポート番号 (例: 3389)"

$TargetInput = Read-Host "転送先ターゲット (デフォルト: localhost:$LocalPort)"
if ($TargetInput -eq "") {
    $RemoteTarget = "localhost:$LocalPort"
} elseif ($TargetInput -notmatch ":") {
    $RemoteTarget = "localhost:$TargetInput"
} else {
    $RemoteTarget = $TargetInput
}

Write-Host "--- 接続開始: localhost:$LocalPort -> $User@$RemoteIP -> $RemoteTarget ---" -ForegroundColor Cyan

# SSH引数の組み立て
$sshArgs = "-N", "-L", "${LocalPort}:${RemoteTarget}", "-p", $SSHPort
if ($KeyFile -ne "") { $sshArgs += "-i", $KeyFile }
$sshArgs += "${User}@${RemoteIP}"

# バックグラウンド実行
$sshJob = Start-Job -ScriptBlock {
    ssh $using:sshArgs
}

Start-Sleep -Seconds 2
Read-Host "Enterキーを押すとトンネルを終了します"

Stop-Job $sshJob
Remove-Job $sshJob
Write-Host "切断されました。"