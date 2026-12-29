#region Compilation
if (-not ('Color.RGBA' -as [type])) {
    $typeDefinition = @(
        & (Join-Path $PSScriptRoot "RGBA.cs.ps1") -Namespace Color
    ) -join [Environment]::NewLine
    Add-Type -TypeDefinition $typeDefinition
}
#endregion Compilation

#region Core Function
function Get-Color {

    [Alias('Color', 
        'Colour', 
        'RGBA', 
        'RGB',
        'Get-Colour'
    )]
    param()    

    $allInput = @($input)
    if ((-not $allInput) -and (-not $args)) {
        [Color.RGBA]::new()
    }
    foreach ($in in @($input)) {
        [Color.RGBA]::new($in)
    }
    
    foreach ($arg in $args) {
        [Color.RGBA]::new($arg)
    }
}
#endregion Core Function

#region TypeData
Update-TypeData -TypeName Color.RGBA -DefaultDisplayPropertySet @(
    'Red', 'Green', 'Blue', 'Alpha', 'EmptyBlock'
) -Force
#endregion TypeData

Export-ModuleMember -Function Get-Color -Alias 'Color', 'Colour', 'RGB', 'RGBA', 'Get-Colour'


