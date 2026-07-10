# Classic Pipeline Task Snippets

These are the only two scripts in this entire solution, and neither is
authored by the admin — copy-paste each into the matching Classic Editor
task's *Inline script* box **once**, when building the pipeline in README
Step 5. After that, the pipeline runs on its own; nobody edits these again.

## Snippet 1 — Build stage: PowerShell task, "Inline script"

Install and syntax-check, no credentials involved:

```powershell
Install-Module Microsoft365DSC -Force -Scope CurrentUser
Import-Module Microsoft365DSC

Get-ChildItem "$(Build.SourcesDirectory)/dsc/*.ps1" | ForEach-Object {
    Write-Host "Checking $($_.Name)"
    $null = [System.Management.Automation.PSParser]::Tokenize(
        (Get-Content $_.FullName -Raw), [ref]$null
    )
}
```

## Snippet 2 — Staging/Production stages: Azure PowerShell task, "Inline script"

Run after the **Azure Key Vault** task in the same stage has already pulled
`SPNAppId` and `SPNClientSecret` into pipeline variables — those variable
names come from the Key Vault variable group you linked in `docs/SETUP.md`
Step 3, selected via dropdown in the Key Vault task, not typed here.

```powershell
$securePw = ConvertTo-SecureString $(SPNClientSecret) -AsPlainText -Force
$cred = New-Object System.Management.Automation.PSCredential($(SPNAppId), $securePw)

$dscFile = Get-ChildItem "$(System.DefaultWorkingDirectory)/**/dsc/*.ps1" -Recurse | Select-Object -First 1
. $dscFile.FullName

# Each exported/edited config file defines one Configuration block.
# This invokes it by the name Microsoft365DSC/the Export GUI assigned it,
# compiles to MOF, and applies immediately.
$configName = (Select-String -Path $dscFile.FullName -Pattern '^Configuration\s+(\S+)').Matches.Groups[1].Value
& $configName -Credential $cred -OutputPath "$(System.DefaultWorkingDirectory)/mof"
Start-DscConfiguration -Path "$(System.DefaultWorkingDirectory)/mof" -Wait -Verbose -Force
```

Set the **Azure Subscription** dropdown on this task to the matching service
connection (`m365dsc-staging-service-connection` or `-production-`) created
in `docs/SETUP.md` Step 5 — another dropdown selection, not a credential you
type in.
