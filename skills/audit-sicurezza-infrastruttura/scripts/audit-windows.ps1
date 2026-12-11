# Audit sicurezza Windows 11 - SOLA LETTURA. Uso (da admin): powershell -ExecutionPolicy Bypass -File audit-windows.ps1
# Skill audit-sicurezza-infrastruttura v1.0 - adatto anche a comando forzato SSH per i controlli pianificati (es. C:\ProgramData\audit\audit-windows.ps1)
$ErrorActionPreference = 'SilentlyContinue'
function S($t){ "`n=== $t" }
S "SISTEMA"; $os=Get-CimInstance Win32_OperatingSystem; "$($os.Caption) $($os.Version) build $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR)"; "Ultimo avvio: $($os.LastBootUpTime)"
"Admin in questa sessione: " + ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
S "REBOOT PENDENTE"; (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending')
S "ULTIMI AGGIORNAMENTI INSTALLATI"; Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 HotFixID,Description,InstalledOn | Format-Table -AutoSize | Out-String -Width 200
S "AGGIORNAMENTI MANCANTI (Windows Update)"; try { $r=(New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0"); "Totale: $($r.Updates.Count)"; $r.Updates | ForEach-Object { " - $($_.Title) [$($_.MsrcSeverity)]" } } catch { "ricerca WU non riuscita: $_" }
S "WINGET (app da aggiornare)"; winget upgrade --accept-source-agreements 2>$null | Select-Object -Last 25
S "DEFENDER"; Get-MpComputerStatus | Select-Object AMRunningMode,AntivirusEnabled,RealTimeProtectionEnabled,IsTamperProtected,AntivirusSignatureLastUpdated,QuickScanEndTime,FullScanEndTime | Format-List | Out-String
Get-MpThreatDetection | Select-Object -First 5 InitialDetectionTime,ThreatID,ActionSuccess | Format-Table | Out-String
S "FIREWALL PROFILI"; Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction | Format-Table -AutoSize | Out-String
S "REGOLE FIREWALL IN INGRESSO ABILITATE (Allow, non di sistema)"; Get-NetFirewallRule -Direction Inbound -Enabled True -Action Allow | Where-Object { $_.Group -notlike '@*' -and $_.DisplayGroup -eq $null } | Select-Object -First 40 DisplayName,Profile | Format-Table -AutoSize | Out-String -Width 200
S "PORTE IN ASCOLTO"; Get-NetTCPConnection -State Listen | Where-Object { $_.LocalAddress -notin '127.0.0.1','::1' } | Sort-Object LocalPort -Unique | ForEach-Object { "{0,-6} {1,-16} {2}" -f $_.LocalPort,$_.LocalAddress,(Get-Process -Id $_.OwningProcess).ProcessName }
Get-NetUDPEndpoint | Where-Object { $_.LocalAddress -in '0.0.0.0','::' } | Sort-Object LocalPort -Unique | ForEach-Object { "udp {0,-6} {1}" -f $_.LocalPort,(Get-Process -Id $_.OwningProcess).ProcessName }
S "RDP"; $ts=Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server'; "RDP disattivato (fDenyTSConnections): $($ts.fDenyTSConnections)"; $rdp=Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp'; "NLA (UserAuthentication): $($rdp.UserAuthentication)  Porta: $($rdp.PortNumber)  SecurityLayer: $($rdp.SecurityLayer)"
S "OPENSSH SERVER"; Get-Service sshd | Select-Object Status,StartType | Format-Table | Out-String; Get-Content "$env:ProgramData\ssh\sshd_config" | Where-Object { $_ -match '^\s*(PasswordAuthentication|PubkeyAuthentication|PermitRootLogin|AllowUsers|AllowGroups|Port|Match)' }
if (Test-Path "$env:ProgramData\ssh\administrators_authorized_keys") { "administrators_authorized_keys: $((Get-Content "$env:ProgramData\ssh\administrators_authorized_keys" | Where-Object {$_}).Count) chiavi" }
S "NVIDIA SHIELD REGOLE ATTIVE"; (Get-NetFirewallRule -DisplayName 'NVIDIA SHIELD*' | Where-Object Enabled -eq 'True').Count
S "REGOLE SSH/RDP/SMB (RemoteAddress)"; foreach ($n in 'OpenSSH-Server-In-TCP','RemoteDesktop-UserMode-In-TCP','FPS-SMB-In-TCP') { "$n : $((Get-NetFirewallRule -Name $n | Get-NetFirewallAddressFilter).RemoteAddress -join ',')" }
S "SMB"; Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol,EnableSMB2Protocol,RequireSecuritySignature,EncryptData | Format-List | Out-String; Get-SmbShare | Where-Object { $_.Name -notmatch '\$$' } | Select-Object Name,Path | Format-Table | Out-String
S "BITLOCKER"; Get-BitLockerVolume | Select-Object MountPoint,VolumeStatus,ProtectionStatus,EncryptionMethod | Format-Table | Out-String
S "SECURE BOOT / TPM / VBS"; "SecureBoot: $(Confirm-SecureBootUEFI)"; Get-Tpm | Select-Object TpmPresent,TpmReady | Format-List | Out-String
$dg=Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard; "VBS stato: $($dg.VirtualizationBasedSecurityStatus)  Servizi attivi: $($dg.SecurityServicesRunning -join ',')"
"LSA protetta (RunAsPPL, 1=ok): $((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa').RunAsPPL)"
S "UAC"; $p=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'; "EnableLUA: $($p.EnableLUA)  ConsentPromptBehaviorAdmin: $($p.ConsentPromptBehaviorAdmin)"
S "UTENTI LOCALI"; Get-LocalUser | Select-Object Name,Enabled,PasswordRequired,PasswordLastSet,LastLogon | Format-Table -AutoSize | Out-String -Width 200
S "AMMINISTRATORI"; Get-LocalGroupMember -SID S-1-5-32-544 | Select-Object Name,PrincipalSource | Format-Table | Out-String
S "ACCOUNT / LOCKOUT POLICY"; net accounts
S "ACCESSI FALLITI (24h, evento 4625)"; (Get-WinEvent -FilterHashtable @{LogName='Security';Id=4625;StartTime=(Get-Date).AddDays(-1)} -MaxEvents 5000).Count
S "ACCESSI FALLITI (7gg, evento 4625)"; (Get-WinEvent -FilterHashtable @{LogName='Security';Id=4625;StartTime=(Get-Date).AddDays(-7)} -MaxEvents 5000).Count
S "PROGRAMMI ALL'AVVIO"; Get-CimInstance Win32_StartupCommand | Select-Object Name,Command | Format-Table -AutoSize | Out-String -Width 200
S "ATTIVITA' PIANIFICATE NON MICROSOFT"; Get-ScheduledTask | Where-Object { $_.TaskPath -notlike '\Microsoft\*' -and $_.State -ne 'Disabled' } | Select-Object TaskPath,TaskName,State | Format-Table -AutoSize | Out-String -Width 200
S "SOFTWARE DI ACCESSO REMOTO"; Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object { $_.DisplayName -match 'AnyDesk|TeamViewer|VNC|Chrome Remote|RustDesk|Splashtop|LogMeIn|Tailscale|ZeroTier|Parsec' } | Select-Object DisplayName,DisplayVersion | Format-Table -AutoSize | Out-String
S "SOFTWARE A RISCHIO (versioni)"; Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' | Where-Object { $_.DisplayName -match 'Java|Adobe|Acrobat|7-Zip|WinRAR|Python|Node|Office|Chrome|Firefox|Edge|VLC|Zoom' } | Select-Object DisplayName,DisplayVersion | Sort-Object DisplayName | Format-Table -AutoSize | Out-String -Width 200
S "POWERSHELL v2 / SCRIPT LOGGING"; (Get-WindowsOptionalFeature -Online -FeatureName MicrosoftWindowsPowerShellV2Root).State; (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging').EnableScriptBlockLogging
"`n=== FINE AUDIT $(Get-Date -Format s)"
