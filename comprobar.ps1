# Windows PowerShell como administrador. Solo lectura.
try {
    Get-Tpm -ErrorAction Stop | Format-List TpmPresent,TpmReady,TpmEnabled,TpmActivated,ManufacturerIdTxt,ManufacturerVersion
} catch { Write-Warning $_.Exception.Message }
try {
    $chip = Get-CimInstance -Namespace root\CIMV2\Security\MicrosoftTpm -ClassName Win32_Tpm -ErrorAction Stop
    if ($chip) { $chip | Format-List SpecVersion } else { Write-Warning 'Windows no enumera un TPM.' }
} catch { Write-Warning $_.Exception.Message }
try {
    $secure = Confirm-SecureBootUEFI -ErrorAction Stop
    Write-Output "Secure Boot = $secure"
} catch { Write-Warning $_.Exception.Message }
