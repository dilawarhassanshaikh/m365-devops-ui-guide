# REFERENCE EXAMPLE ONLY — illustrative of Export GUI output for
# SPOTenantSettings + TeamsGuestMeetingConfiguration. Generate your own via
# README Step 1; edit values only through the Azure Repos web editor.

Configuration TenantSharingConfig {
    Import-DSCResource -ModuleName Microsoft365DSC

    node localhost {
        SPOTenantSettings TenantSharingSettings {
            IsSingleInstance          = 'Yes'
            SharingCapability         = 'ExistingExternalUserSharingOnly'   # <- typical edited value
            DefaultSharingLinkType    = 'Internal'
            Credential                = $Credsglobaladmin
        }

        TeamsGuestMeetingConfiguration GuestAccessSettings {
            IsSingleInstance   = 'Yes'
            AllowGuestAccess   = $false   # <- typical edited value
            Credential         = $Credsglobaladmin
        }
    }
}
