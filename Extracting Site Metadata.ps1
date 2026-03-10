Write-Host "Collecting site/web metadata..." -ForegroundColor Cyan
$siteInfo = Get-PnPSite -Includes ServerRelativeUrl, Url, Template, Owner, OwnerEmail, GroupId
$webInfo  = Get-PnPWeb -Includes Title, Url, Created, Language, UICulture, Description, SiteLogoUrl

$siteRecord = [pscustomobject]@{
  SiteUrl           = $siteInfo.Url
  ServerRelativeUrl = $siteInfo.ServerRelativeUrl
  Template          = $siteInfo.Template
  Owner             = $siteInfo.Owner
  OwnerEmail        = $siteInfo.OwnerEmail
  GroupId           = $siteInfo.GroupId
  WebTitle          = $webInfo.Title
  WebUrl            = $webInfo.Url
  Created           = $webInfo.Created
  Language          = $webInfo.Language
  UICulture         = $webInfo.UICulture
  Description       = $webInfo.Description
  SiteLogoUrl       = $webInfo.SiteLogoUrl
}

try {
  $tenantSite = Get-PnPTenantSite -Url $SiteUrl -ErrorAction Stop
  $siteRecord | Add-Member -NotePropertyName StorageQuotaMB        -NotePropertyValue $tenantSite.StorageQuota
  $siteRecord | Add-Member -NotePropertyName StorageUsedMB         -NotePropertyValue $tenantSite.StorageUsage
  $siteRecord | Add-Member -NotePropertyName SharingCapability     -NotePropertyValue $tenantSite.SharingCapability
  $siteRecord | Add-Member -NotePropertyName LockState             -NotePropertyValue $tenantSite.LockState
  $siteRecord | Add-Member -NotePropertyName IsHubSite             -NotePropertyValue $tenantSite.IsHubSite
} catch {
  Write-Verbose "Tenant site details not available (insufficient rights or app context not used)."
}

Export-Inventory -Data $siteRecord -Name 'SiteWeb_Metadata.csv'