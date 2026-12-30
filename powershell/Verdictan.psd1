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
        ProjectUri = 'https://verdictan.com/docs/api/'
        IconUri = 'https://verdictan.com/brand/logo-128.png'
        Tags = @('Verdictan', 'Gateway', 'API', 'Client')
        ReleaseNotes = 'Source code at https://github.com/verdictan/sdk/tree/main/powershell'
        LicenseUri = 'https://github.com/verdictan/sdk/blob/main/LICENSE'
    } }
}
