@{
    RootModule = 'Verdictan.psm1'
    ModuleVersion = '0.1.0'
    GUID = 'f73a025a-c8c1-464f-a45c-8aedb370a104'
    Author = 'Verdictan'
    Description = 'Verdictan gateway and control-plane API client'
    PowerShellVersion = '7.2'
    FunctionsToExport = @('New-VerdictanClient')
    CmdletsToExport = @()
    AliasesToExport = @()
    VariablesToExport = @()
    PrivateData = @{ PSData = @{
        ProjectUri = 'https://github.com/verdictan/sdk'
        LicenseUri = 'https://github.com/verdictan/sdk/blob/main/LICENSE'
    } }
}
