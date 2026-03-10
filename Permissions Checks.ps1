if ($IncludePermissions) {
  Write-Host "Collecting permissions (site, groups, list-unique)..." -ForegroundColor Cyan

  $groups = Get-PnPGroup
  $groupRows = foreach ($g in $groups) {
    $members = @()
    try { $members = Get-PnPGroupMember -Identity $g -ErrorAction SilentlyContinue } catch {}
    [pscustomobject]@{
      GroupName    = $g.Title
      GroupId      = $g.Id
      Owner        = $g.OwnerTitle
      MemberCount  = ($members | Measure-Object).Count
    }
  }
  Export-Inventory -Data $groupRows -Name 'SiteGroups.csv'

  $siteRoles = Get-PnPRoleAssignment
  $siteRoleRows = foreach ($r in $siteRoles) {
    [pscustomobject]@{
      PrincipalTitle = $r.PrincipalTitle
      PrincipalId    = $r.PrincipalId
      MemberType     = $r.Member.GetType().Name
      Roles          = ($r.RoleDefinitionBindings | ForEach-Object { $_.Name }) -join ';'
      Scope          = 'Web'
      Url            = $webInfo.Url
    }
  }
  Export-Inventory -Data $siteRoleRows -Name 'Site_RoleAssignments.csv'

  $listRoleRows = foreach ($l in $lists) {
    try {
      $breakRoleInheritance = $false
      $listProps = Get-PnPProperty -ClientObject $l -Property HasUniqueRoleAssignments
      if ($listProps.HasUniqueRoleAssignments) {
        $roles = Get-PnPListPermission -Identity $l
        foreach ($role in $roles) {
          [pscustomobject]@{
            ListTitle       = $l.Title
            ListUrl         = $l.RootFolder.ServerRelativeUrl
            PrincipalTitle  = $role.PrincipalTitle
            PrincipalId     = $role.PrincipalId
            Roles           = ($role.RoleDefinitionBindings | ForEach-Object { $_.Name }) -join ';'
            Scope           = 'List'
          }
        }
      }
    } catch { }
  }
  if ($listRoleRows) { Export-Inventory -Data $listRoleRows -Name 'List_UniqueRoleAssignments.csv' }
}