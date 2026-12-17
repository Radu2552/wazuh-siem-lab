# Generates test security events on the Windows agent. Run as Administrator, on a LAB machine only.

Write-Host "[1/3] Creating a local user (rule 60109)"
net user testuser 'Parola123!' /add

Write-Host "[2/3] Adding it to Administrators (rule 60154, level 12)"
net localgroup administrators testuser /add

Write-Host "[3/3] Failed logon with an unknown user (rule 60122) - type any password"
runas /user:userfals cmd

Write-Host "Done. Check Threat Hunting in the dashboard in 2-3 minutes."
Write-Host "Cleanup: net user testuser /delete"
