<#
.SYNOPSIS
    Color logo
.DESCRIPTION
    The Logo for Color is colorful.
.NOTES
    Perhaps unsurprisingly, the logo for Color is just colors.
    
    The unanimated variant should show Red, Green, and Blue Posh Chevrons.

    The animated variant should spread Red Green and Blue and repeat
.EXAMPLE
    .\Color.svg.ps1 -Variant Animated > .\ColorAnimated.svg
.EXAMPLE
    .\Color.svg.ps1 > .\Color.svg
#>
param(
# The variant of the design.
$Variant = '',

# The rate of the animation 
# in beats per minute.
# This should be low.
# We do not want the logo to be _too_ distracting.
[double]
$BPM = 8,

# The height of the chevron
[double]
$Height = 80
)

$psChevron = '<symbol id="psChevron" viewBox="0 0 100 100">
    <polygon points="40,20 45,20 60,50 35,80 32.5,80 55,50"/>
</symbol>'

$h = $height

$redChevron = "height='$h%' fill='#ff4444' class='red-fill' opacity='0.9'"
$greenChevron = "height='$h%' fill='#228844' class='green-fill' opacity='0.9'"
$blueChevron = "height='$h%' fill='#4488ff' class='blue-fill' opacity='0.9'"

$redX = "$($h/-4)%"
$blueX = "$($h/4)%"

$Y = "$(50.0 - $h/2)%"

$ebb = 
    "<animate attributeName='opacity' values='$(
        1,0.5, 1 -join ';'
    )' repeatCount='indefinite' dur='$(60/$bpm)s' attributeType='XML' />"            


$tricolor = @(

    if ($variant -match 'animated') {        
        "<use href='#psChevron' x='$redX' y='$Y' $redChevron>"
            $steps = "0%", "$redX", "0%"
         
            "<animate attributeName='x' values='$(
                $steps -join ';'
            )' repeatCount='indefinite' dur='$(60/$bpm)s' attributeType='XML' />"
            $ebb
            
        "</use>"

        "<use href='#psChevron' x='0%' y='$Y' $greenChevron>"
            $ebb
        "</use>"

        "<use href='#psChevron' x='$blueX' y='$Y' $blueChevron>"
            $steps = "0%", "$blueX", "0%"
         
            "<animate attributeName='x' values='$(
                $steps -join ';'
            )' repeatCount='indefinite' dur='$(60/$bpm)s' attributeType='XML' />"            
            $ebb
        "</use>"
        
    } else {
        "<use href='#psChevron' x='$redX' y='$Y' $redChevron />"    
        "<use href='#psChevron' x='0%' y='$Y' $greenChevron />"
        "<use href='#psChevron' x='$blueX' y='$Y' $blueChevron />"
    }   
    
)

@"
<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 1080 1080'>
$psChevron

$tricolor

</svg>
"@
