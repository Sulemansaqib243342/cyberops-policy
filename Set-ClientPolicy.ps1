# Set-ClientPolicy.ps1  (CyberOps Policy Engine - Route 1)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir = "C:\ProgramData\PolicyEngine"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
function Log($m){ "$(Get-Date -Format s)  $m" | Out-File "$dir\policy.log" -Append }

# (a) Wallpaper
try {
    $img = "$dir\wallpaper.jpg"
    Invoke-WebRequest "https://raw.githubusercontent.com/Sulemansaqib243342/cyberops-policy/main/wallpaper.jpg" -OutFile $img -UseBasicParsing
    if (-not ([System.Management.Automation.PSTypeName]'Wall').Type) {
        Add-Type 'using System.Runtime.InteropServices; public class Wall { [DllImport("user32.dll", CharSet=CharSet.Auto)] public static extern int SystemParametersInfo(int a,int b,string c,int d); }'
    }
    [Wall]::SystemParametersInfo(20,0,$img,3) | Out-Null
    Log "Wallpaper applied"
} catch { Log "Wallpaper FAILED: $_" }

# (b) Local user + group
try {
    if (-not (Get-LocalUser -Name 'LabAdmin' -ErrorAction SilentlyContinue)) {
        $pw = ConvertTo-SecureString 'Lab@Admin#2026' -AsPlainText -Force
        New-LocalUser -Name 'LabAdmin' -Password $pw -FullName 'Lab Administrator' -Description 'Created by CyberOps policy' | Out-Null
        Log "LabAdmin created"
    }
    Add-LocalGroupMember -Group 'Administrators' -Member 'LabAdmin' -ErrorAction SilentlyContinue
    Log "LabAdmin group membership ensured"
} catch { Log "User FAILED: $_" }

# (c) Account policy
try {
    net accounts /minpwlen:12 /maxpwage:90 /lockoutthreshold:5 /lockoutduration:30 /lockoutwindow:30 | Out-Null
    Log "Account policy enforced"
} catch { Log "Account policy FAILED: $_" }
