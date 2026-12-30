# Runs on GitHub: installs a test package with tool/windows_package_check.dart inside and compares what
# it reports. It replaces the build output, so it has to be the last step that needs it.
$ErrorActionPreference = 'Stop'
$result = "$PWD\build\package-check.json"

flutter build windows --release -t tool/windows_package_check.dart "--dart-define=RESULT=$result"
if ($LASTEXITCODE) { throw 'The build failed' }
# Without a certificate of our own, the msix tool signs with its public test certificate.
dart run msix:create --build-windows false --output-path build\package-check --output-name check
if ($LASTEXITCODE) { throw 'The package failed' }

$package = "$PWD\build\package-check\check.msix"
$certificate = (Get-AuthenticodeSignature $package).SignerCertificate
$store = [System.Security.Cryptography.X509Certificates.X509Store]::new('TrustedPeople', 'LocalMachine')
$store.Open('ReadWrite')
$store.Add($certificate)
$store.Close()
Add-AppxPackage $package
$installed = Get-AppxPackage -Name net.eventpics.folderuploader
if (-not $installed) { $installed = Get-AppxPackage | Where-Object Name -like '*olderUploader*' }
$id = (Get-AppxPackageManifest $installed).Package.Applications.Application.Id

function Test-Package($expected) {
  Remove-Item $result -ErrorAction Ignore
  Start-Process "shell:AppsFolder\$($installed.PackageFamilyName)!$id"
  for ($i = 0; $i -lt 60 -and -not (Test-Path $result); $i++) { Start-Sleep 1 }
  if (-not (Test-Path $result)) { throw 'The app in the package reported nothing' }
  Start-Sleep 1
  $found = Get-Content $result -Raw
  Write-Output $found
  if ($found.Trim() -ne $expected) { throw "Expected $expected" }
}

$settings = '"folder":"C:\\Photos","key":"test-key"'
Test-Package "{`"before`":false,`"on`":true,`"stillOn`":true,`"off`":false,$settings}"

# Switched off by the user in the Task Manager or the Windows settings: the app must not claim to be on.
$task = "HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\SystemAppData\$($installed.PackageFamilyName)\EventPicsFolderUploader"
Set-ItemProperty $task -Name State -Value 1 -Type DWord
Test-Package "{`"before`":false,`"on`":false,`"stillOn`":false,`"off`":false,$settings}"

Remove-AppxPackage $installed
