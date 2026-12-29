Write-FormatView -TypeName Color.RGBA -Property Red, Green, Blue, Alpha, Hex, Preview -VirtualProperty @{
    Preview = {
        $_.Preview -replace ' ', (' '  * "Preview".Length )
    }
} -AutoSize
