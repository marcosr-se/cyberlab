# A small copy, for this lab, of the module ActiveDirectory of Microsoft. The names of the commands, their options and what
# they show are the ones of the real module. Behind them there are only the tables of ~/office/.directory
$Root = 'DC=lantern,DC=example'
$Store = Join-Path $HOME 'office/.directory'

function Read-Table($name) { @(Import-Csv (Join-Path $Store "$name.csv")) }
function Save-Table($name, $rows) { $rows | Export-Csv (Join-Path $Store "$name.csv") -UseQuotes Always }
function Get-Dn($row) { "CN=$($row.Name),$($row.OU)" }
function Get-Text($identity) {
    if ($identity.PSObject.Properties['SamAccountName']) { return [string]$identity.SamAccountName }
    [string]$identity
}
function Find-Row($rows, $identity) {
    $text = Get-Text $identity
    # The short name of a computer ends in $, and nobody has to write it
    $rows | Where-Object { $text -in $_.SamAccountName, $_.SID, (Get-Dn $_) -or "$text$" -eq $_.SamAccountName } | Select-Object -First 1
}
function Stop-NotFound($cmdlet, $identity) {
    $text = "Cannot find an object with identity: '$(Get-Text $identity)' under: '$Root'."
    $cmdlet.ThrowTerminatingError([Management.Automation.ErrorRecord]::new([Exception]::new($text), 'NotFound', 'ObjectNotFound', $identity))
}

# What each kind of object shows, and what it only shows with -Properties
function Show-Row($row, $class, [string[]]$more) {
    $o = [ordered]@{ DistinguishedName = Get-Dn $row }
    if ($class -ne 'group') { $o.Enabled = $row.Enabled -eq 'True' }
    if ($class -eq 'user') { $o.GivenName = $row.Name.Split(' ')[0] }
    $o.Name = $row.Name; $o.ObjectClass = $class; $o.SamAccountName = $row.SamAccountName; $o.SID = $row.SID
    if ($class -eq 'user') { $o.Surname = if ($row.Name.Contains(' ')) { $row.Name.Split(' ', 2)[1] } else { '' } }
    foreach ($p in $more) {
        $names = if ($p -eq '*') { $row.PSObject.Properties.Name | Where-Object { $_ -ne 'OU' } } else { $p }
        foreach ($n in $names) {
            if ($o.Contains($n)) { continue }
            if (-not $row.PSObject.Properties[$n]) { throw "One or more properties are invalid.`nParameter name: $n" }
            $o[$n] = if ($n -like '*Date' -and $row.$n) { [datetime]$row.$n } else { $row.$n }
        }
    }
    [pscustomobject]$o
}
function Select-Row($cmdlet, $table, $class, $identity, $filter, $more) {
    $rows = Read-Table $table
    if ($identity) {
        $row = Find-Row $rows $identity
        if (-not $row) { Stop-NotFound $cmdlet $identity }
        return Show-Row $row $class $more
    }
    if ($filter -eq '*') { return $rows | ForEach-Object { Show-Row $_ $class $more } }
    if ($filter -notmatch '^\s*(\w+)\s+-(eq|ne|like|notlike)\s+(.+?)\s*$') { throw "This lab only understands easy filters. Write -Filter * and then Where-Object." }
    $field, $op, $value = $Matches[1], $Matches[2], $Matches[3].Trim("'", '"').TrimStart('$')
    $rows | Where-Object {
        $have = if ($field -eq 'DistinguishedName') { Get-Dn $_ } else { $_.$field }
        switch ($op) { eq { $have -eq $value } ne { $have -ne $value } like { $have -like $value } notlike { $have -notlike $value } }
    } | ForEach-Object { Show-Row $_ $class $more }
}

function Get-ADUser {
    [CmdletBinding(DefaultParameterSetName = 'Filter')]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline, ParameterSetName = 'Identity')]$Identity,
        [Parameter(Mandatory, ParameterSetName = 'Filter')][string]$Filter, [string[]]$Properties)
    process { Select-Row $PSCmdlet users user $Identity $Filter $Properties }
}
function Get-ADComputer {
    [CmdletBinding(DefaultParameterSetName = 'Filter')]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline, ParameterSetName = 'Identity')]$Identity,
        [Parameter(Mandatory, ParameterSetName = 'Filter')][string]$Filter, [string[]]$Properties)
    process { Select-Row $PSCmdlet computers computer $Identity $Filter $Properties }
}
function Get-ADGroup {
    [CmdletBinding(DefaultParameterSetName = 'Filter')]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline, ParameterSetName = 'Identity')]$Identity,
        [Parameter(Mandatory, ParameterSetName = 'Filter')][string]$Filter, [string[]]$Properties)
    process { Select-Row $PSCmdlet groups group $Identity $Filter $Properties }
}

function Get-ADGroupMember {
    [CmdletBinding()]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline)]$Identity, [switch]$Recursive)
    process {
        $groups = Read-Table groups; $users = Read-Table users; $members = Read-Table members
        $first = Find-Row $groups $Identity
        if (-not $first) { Stop-NotFound $PSCmdlet $Identity }
        $todo = [Collections.Generic.Queue[string]]::new(); $todo.Enqueue($first.SamAccountName); $seen = @{}
        while ($todo.Count) {
            $group = $todo.Dequeue()
            foreach ($m in $members | Where-Object Group -eq $group) {
                if ($seen["$($m.Kind) $($m.Member)"]) { continue }
                $seen["$($m.Kind) $($m.Member)"] = $true
                # With -Recursive, the groups open and only what is inside comes out
                if ($Recursive -and $m.Kind -eq 'group') { $todo.Enqueue($m.Member); continue }
                $row = Find-Row ($(if ($m.Kind -eq 'group') { $groups } else { $users })) $m.Member
                [pscustomobject][ordered]@{ distinguishedName = Get-Dn $row; name = $row.Name; objectClass = $m.Kind; SamAccountName = $row.SamAccountName; SID = $row.SID }
            }
        }
    }
}

function Set-Member($cmdlet, $identity, $names, [bool]$add) {
    $groups = Read-Table groups; $users = Read-Table users
    $group = Find-Row $groups $identity
    if (-not $group) { Stop-NotFound $cmdlet $identity }
    # First look for all of them: a wrong name must not leave the work half done
    $found = foreach ($n in $names) {
        $u = Find-Row $users $n; $g = Find-Row $groups $n
        if (-not $u -and -not $g) { Stop-NotFound $cmdlet $n }
        [pscustomobject]@{ Name = ($u ?? $g).SamAccountName; Kind = $u ? 'user' : 'group' }
    }
    if (-not $cmdlet.ShouldProcess((Get-Dn $group), 'Set')) { return }
    $members = Read-Table members
    foreach ($f in $found) {
        $there = $members | Where-Object { $_.Group -eq $group.SamAccountName -and $_.Member -eq $f.Name }
        if ($add -and $there) { throw "The specified account name is already a member of the group" }
        if (-not $add -and -not $there) { throw "The specified account name is not a member of the group" }
        $members = if ($add) { @($members) + [pscustomobject]@{ Group = $group.SamAccountName; Member = $f.Name; Kind = $f.Kind } }
        else { @($members | Where-Object { -not ($_.Group -eq $group.SamAccountName -and $_.Member -eq $f.Name) }) }
    }
    Save-Table members $members
}
function Add-ADGroupMember {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory, Position = 0)]$Identity, [Parameter(Mandatory, Position = 1)][object[]]$Members)
    Set-Member $PSCmdlet $Identity $Members $true
}
function Remove-ADGroupMember {
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param([Parameter(Mandatory, Position = 0)]$Identity, [Parameter(Mandatory, Position = 1)][object[]]$Members)
    Set-Member $PSCmdlet $Identity $Members $false
}

function Set-Enabled($cmdlet, $identity, $value) {
    foreach ($table in 'users', 'computers') {
        $rows = Read-Table $table; $row = Find-Row $rows $identity
        if (-not $row) { continue }
        if ($cmdlet.ShouldProcess((Get-Dn $row), 'Set')) { $row.Enabled = $value; Save-Table $table $rows }
        return
    }
    Stop-NotFound $cmdlet $identity
}
function Disable-ADAccount {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline)]$Identity)
    process { Set-Enabled $PSCmdlet $Identity 'False' }
}
function Enable-ADAccount {
    [CmdletBinding(SupportsShouldProcess)]
    param([Parameter(Mandatory, Position = 0, ValueFromPipeline)]$Identity)
    process { Set-Enabled $PSCmdlet $Identity 'True' }
}
Export-ModuleMember -Function Get-ADUser, Get-ADComputer, Get-ADGroup, Get-ADGroupMember, Add-ADGroupMember, Remove-ADGroupMember, Disable-ADAccount, Enable-ADAccount
