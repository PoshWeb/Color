<#
.SYNOPSIS
    RGBA color type
.DESCRIPTION
    Defines a strong type for an RGBA color.

    This is defined as a structure with sequential layout,
    and should occupy four bytes in memory.

    It contains _several_ helper methods and properties to let us manipulate color.

    It also contains many overloads, allowing us to cast the color to a variety of other types.
.NOTES
    Not yet perfect (none of us are).
.EXAMPLE
    [Color.RGBA]::new(0x4488ff)
.EXAMPLE
    [Color.RGBA]::new(0x4488ff) -as [Numerics.Vector4]
.EXAMPLE
    foreach ($y in 1..$host.UI.RawUI.BufferSize.Height) {
        $color = [Color.RGBA]::new(
            (Get-Random -Max 0xffffff)
        )

        @(switch ($y % 3) {
            0 {
                $color.Repeat($host.UI.RawUI.BufferSize.Width).LightShadeBlock
            }
            1 {
                $color.Repeat($host.UI.RawUI.BufferSize.Width).MediumShadeBlock
            }
            2 {
                $color.Repeat($host.UI.RawUI.BufferSize.Width).DarkShadeBlock
            }            
        }) -join ''
    }

.EXAMPLE
    @(foreach ($x in 1..$host.UI.RawUI.BufferSize.Width) {
        foreach ($y in 1..$host.UI.RawUI.BufferSize.Height) {
            $color = [Color.RGBA]::new(
                (Get-Random -Max 0xffffff)
            )
            $color.EmptyBlock
        }        
    }) -join ''    
.EXAMPLE    
    @(foreach ($x in 1..($host.UI.RawUI.BufferSize.Width)) {
        foreach ($y in 1..$host.UI.RawUI.BufferSize.Height) {
            $color = [Color.RGBA]::new(
                (Get-Random -Max 0xffffff)
            )            
            $color.LightShadeBlock
        }        
    }) -join ''
#>
param(
[string]
$TypeName = 'RGBA',

[string]
$Structure = 'struct',

[string]
$Namespace = 'Color',

[string[]]
$Field = @(
@'
        public byte Red = 0;
        public byte Green = 0;
        public byte Blue = 0;
        public byte Alpha = 255;
'@
),

[string[]]
$Constructor = @(
@"
        public $TypeName() {}

        public $TypeName($TypeName rgba) {
            this.Red = rgba.Red;
            this.Green = rgba.Green;
            this.Blue = rgba.Blue;
            this.Alpha = rgba.Alpha;
        }

        public $TypeName(int rgb) {
            if (rgb > 0xffffff) {
                this.Red = (byte)((rgb & 0xff000000) >> 24);
                this.Green = (byte)((rgb & 0x00ff0000) >> 16);
                this.Blue = (byte)((rgb & 0x0000ff00) >> 8);
                this.Alpha = (byte)(rgb & 0x000000ff);
            } else {
                this.Red = (byte)((rgb & 0xff0000) >> 16);
                this.Green = (byte)((rgb & 0x00ff00) >> 8);
                this.Blue = (byte)(rgb & 0x0000ff);
                this.Alpha = 255;
            }            
        }

        public $TypeName(string rgba) {
            if (rgba.Length == 4 || rgba.Length == 5) {
                // #rgb or #rgba            
                this.Red = (byte)(Convert.ToByte(rgba.Substring(1,1), 16) * 16);
                this.Green = (byte)(Convert.ToByte(rgba.Substring(2,1), 16) * 16);
                this.Blue = (byte)(Convert.ToByte(rgba.Substring(3,1), 16) * 16);
                if (rgba.Length == 5) {
                    this.Alpha = (byte)(Convert.ToByte(rgba.Substring(4,1), 16) * 16);
                }
                return;
            }            

            if (rgba.Length == 7 || rgba.Length == 9) {
                // #rrggbb or #rrggbbaa
                this.Red = Convert.ToByte(rgba.Substring(1,2), 16);
                this.Green = Convert.ToByte(rgba.Substring(3,2), 16);
                this.Blue = Convert.ToByte(rgba.Substring(5,2), 16);
                if (rgba.Length == 9) {
                    this.Alpha = Convert.ToByte(rgba.Substring(7,2), 16);
                }
                return;
            }
        }

        public $TypeName(uint rgb) {
            this.Red = (byte)((rgb & 0xff000000) >> 24);
            this.Green = (byte)((rgb & 0x00ff0000) >> 16);
            this.Blue = (byte)((rgb & 0x0000ff00) >> 8);
            this.Alpha = (byte)(rgb & 0x000000ff);
        }

        public $TypeName(byte red = 0, byte green = 0, byte blue = 0, byte alpha = 1) {
            this.Red = red;
            this.Green = green;
            this.Blue = blue;
            this.Alpha = alpha;
        }

        public $TypeName(Vector3 rgb) {
            this.Red = (byte)Math.Round((rgb.X * 255.0) % 256);
            this.Green = (byte)Math.Round((rgb.Y * 255.0) % 256);
            this.Blue = (byte)Math.Round((rgb.Z * 255.0) % 256);
        }

        public $TypeName(Vector4 rgba) {
            this.Red = (byte)Math.Round((rgba.X * 255.0) % 256);
            this.Green = (byte)Math.Round((rgba.Y * 255.0) % 256);
            this.Blue = (byte)Math.Round((rgba.Z * 255.0) % 256);
            this.Alpha = (byte)Math.Round((rgba.W * 255.0) % 256);
        }
        
        public $TypeName(double red, double green, double blue, double alpha) {
            this.Red = (byte)Math.Floor(byte.MaxValue * (red % 1));
            this.Green = (byte)Math.Floor(byte.MaxValue * (green % 1));
            this.Blue = (byte)Math.Floor(byte.MaxValue * (blue % 1));
            this.Alpha = (byte)Math.Floor(byte.MaxValue * (alpha % 1));
        }
"@    
),

[string[]]
$Operator = @(
@"
        public static $TypeName operator +($TypeName left, $TypeName right) {        
            return $TypeName.Add(new $TypeName[] { left, right});
        }

        public static $TypeName operator -($TypeName left, $TypeName right) {        
            return $TypeName.Subtract(new $TypeName[] { left, right});
        }
"@
@"
        public static explicit operator byte[]($TypeName other) {        
            return new byte[] {                
                other.Red, other.Green, other.Blue, other.Alpha
            };
        }

        public static explicit operator Vector3($TypeName other) {
            return new Vector3(
                (float)other.PercentRed,
                (float)other.PercentGreen,
                (float)other.PercentBlue
            );
        }

        public static explicit operator Vector4($TypeName other) {
            return new Vector4(
                (float)other.PercentRed,
                (float)other.PercentGreen,
                (float)other.PercentBlue,
                (float)other.Opacity
            );
        }
            
        public static explicit operator uint($TypeName other) {
            return BitConverter.ToUInt32((byte[])other);
        }            
"@
),

[string[]]
$Property = @(
@"
        public double PercentRed {
            get {
                return ((double)this.Red / (double)byte.MaxValue);
            }
            set {
                this.Red = (byte)Math.Round(
                    (value * (double)byte.MaxValue) % 
                        ((double)(byte.MaxValue) + 1)
                );
            }
        }

        public double PercentGreen {
            get {
                return ((double)this.Green / (double)byte.MaxValue);
            }
            set {
                this.Green = (byte)Math.Round(
                    (value * (double)byte.MaxValue) % 
                        ((double)(byte.MaxValue) + 1)
                );
            }
        }

        public double PercentBlue {
            get {
                return ((double)this.Blue / (double)byte.MaxValue);
            }
            set {
                this.Blue = (byte)Math.Round(
                    (value * (double)byte.MaxValue) % 
                        ((double)(byte.MaxValue) + 1)
                );
            }
        }
            
        public double Opacity {
            get {
                return ((double)this.Alpha / (double)byte.MaxValue);
            }
            set {
                this.Alpha = (byte)Math.Round(
                    (value * (double)byte.MaxValue) % 
                        ((double)(byte.MaxValue) + 1)
                );
            }
        }

        public double Luma {
            get {                            
                return (this.MinChroma + this.MaxChroma) / 2;
            }        
        }

        public double MinChroma {
            get {
                double min = this.PercentRed;
                if (this.PercentBlue < min) { min = this.PercentBlue; }
                if (this.PercentGreen < min) { min = this.PercentGreen; }
                return min;
            }
        }

        public double MaxChroma {
            get {                                
                double max = this.PercentRed;
                if (this.PercentBlue > max) { max = this.PercentBlue; }
                if (this.PercentGreen > max) { max = this.PercentGreen; }
                return max;
            }
        }

        public double Delta {
            get {
                return this.MaxChroma - this.MinChroma;
            }
        }

        public double Saturation {
            get {
                double saturation = this.MaxChroma - this.MinChroma;
                if (saturation == 0) {
                    return 0;
                }
                saturation /= (
                    1.0 - Math.Abs(((2.0 * this.Luma) - 1.0))
                );
                if (saturation == double.NaN) {
                    return 0;
                }
                return saturation;
            }
        }

        public double Hue {
            get {
                double delta = this.MinChroma - this.MaxChroma;
                if (delta == 0) {
                    return 0;
                }

                double pRed = this.PercentRed; 
                double pBlue = this.PercentBlue; 
                double pGreen = this.PercentGreen;

                double maxChroma = this.MaxChroma;

                double hue = 0;
                if (maxChroma == pRed) {
                    hue = ( (pGreen - pBlue)/delta ) % 6;
                } else if (maxChroma == pGreen) {
                    hue = ((pBlue - pRed) / delta ) + 2;
                } else if (maxChroma == pBlue) {
                    hue = ((pRed - pGreen) / delta ) + 4;
                }
                    
                hue *= 60;                
                if (hue < 0) {
                    hue = 360.0 - hue;
                }
                hue %= 360;
                return hue;
            }
        }

        public string Hex {
            get {
                StringBuilder sb = new StringBuilder();
                sb.Append("#");
                sb.Append(String.Format("{0:x2}", this.Red));
                sb.Append(String.Format("{0:x2}", this.Green));
                sb.Append(String.Format("{0:x2}", this.Blue));
                if (this.Alpha != 255) {
                    sb.Append(String.Format("{0:x2}", this.Alpha));
                }
                return sb.ToString();
            }
        }        

        public string CSS {
            get {
                StringBuilder sb = new StringBuilder();
                if (this.Alpha == 255) {
                    sb.Append(this.ToString());
                }
                else {
                    sb.Append("rgba(");
                    sb.Append(this.Red.ToString());
                    sb.Append(", ");
                    sb.Append(this.Green.ToString());
                    sb.Append(", ");
                    sb.Append(this.Blue.ToString());
                    sb.Append(", ");
                    sb.Append(this.Alpha.ToString());
                    sb.Append(")");
                }
                return sb.ToString();
            }
        }

        public string ANSI {
            get {
                StringBuilder sb = new StringBuilder();
                sb.Append(String.Format("{0:x2}", this.Red));
                sb.Append("/");
                sb.Append(String.Format("{0:x2}", this.Green));
                sb.Append("/");
                sb.Append(String.Format("{0:x2}", this.Blue));                
                return sb.ToString();
            }
        }

        public string Preview {
            get {
                StringBuilder sb = new StringBuilder();
                sb.Append($TypeName.SetConsoleForeground(this));
                sb.Append($TypeName.SetConsoleBackground(this));
                sb.Append(" ");
                sb.Append($TypeName.ResetConsoleBackground());
                sb.Append($TypeName.ResetConsoleForeground());
                return sb.ToString();
            }
        }

        public string LightShadeBlock {
            get {return this.ToString("░");}
        }
            
        public string MediumShadeBlock {
            get {return this.ToString("▒");}
        }

        public string DarkShadeBlock {
            get {return this.ToString("▓");}
        }

        public string FullBlock {
            get {return this.ToString("█");}
        }        

        public string[] Shades {
            get {
                return new string[] {
                    this.LightShadeBlock,
                    this.MediumShadeBlock,
                    this.DarkShadeBlock,
                    this.FullBlock       
                };
            }
        }
"@

@"
        public byte[] PixelData {
            get {return (byte[])this;}
        }
        
        public uint UIntRGBA {
            get {return (uint)this;}
        }
"@

@"        
        public byte[] ARGBPixelData {
            get {
                return new byte[] { this.Alpha, this.Red, this.Green, this.Blue };
            }
        }
            
        public uint UIntARGB {
            get {return BitConverter.ToUInt32(this.ARGBPixelData);}
        }
"@
        
@"
        public float[] Vec4 {
            get { 
                return new float[] { (float)this.PercentRed, (float)this.PercentGreen, (float)this.PercentBlue, (float)this.Opacity };
            }
        } 
"@

@"
        public Vector3 Vector3 {
            get { 
                return (Vector3)this;
            }
        }
"@

@"
        public Vector4 Vector4 {
            get { 
                return (Vector4)this;
            }
        }
"@

@"
        public static $TypeName Black {
            get {
                return new $TypeName(0x000000);
            }
        }                

        public static $TypeName White {
            get {
                return new $TypeName(0xffffff);
            }
        }        
"@
),

[string[]]
$Method = @(
@"
        public string ToString(string message) {
            return this.WriteConsole(message);
        }
    
        public override string ToString() {
            return this.Hex;
        }

        /// <summary>
        /// Compares colors
        /// If the color is exactly the same, returns 0
        /// Otherwise, compares the luma, and breaks a tie with the opacity.
        /// </summary>
        public Int32 CompareTo(object other) {
            if (other is $TypeName) {
                $TypeName otherColor = ($TypeName)other;
                if (
                    otherColor.Red == this.Red &&
                    otherColor.Blue == this.Blue &&
                    otherColor.Green == this.Green &&
                    otherColor.Alpha == this.Alpha
                ) {
                    return 0;    
                }
                // If we are not an exact match, compare with lumas
                // If the lumas are the same, compare with opacity
                // scale our comparisons to bytes the maximize the useful information returned
                if (this.Luma == otherColor.Luma) {
                    return (Int32)((this.Opacity - otherColor.Opacity) * 255);
                }
                
                return (Int32)((this.Luma - otherColor.Luma) * 255);
            }

            // If the other is a unit
            if (other is uint) {
                // make ourselves a unit
                // and compare the difference
                return (Int32)(
                    (uint)this - (uint)other
                );
            }            

            return -1;
        }
                
"@

# color movement
@"
        public $TypeName Rotate(double degrees) {
            return $TypeName.FromHSL(
                this.Hue + (degrees % 180.0)
            , this.Saturation, this.Luma);
        }

        public $TypeName Brighten(double amount) {
            return $TypeName.FromHSL(this.Hue, this.Saturation, this.Luma + amount);
        }

        public $TypeName Darken(double amount) {
            return $TypeName.FromHSL(this.Hue, this.Saturation, this.Luma - amount);
        }
"@

@"
        public $TypeName Invert() {
            return new $TypeName(
                (byte)(255 - this.Red),
                (byte)(255 - this.Green),
                (byte)(255 - this.Blue),
                this.Alpha
            );
        }
"@

# primitive graphics
@"
        public $TypeName[] Repeat(int n) {
            $TypeName[] output = new $TypeName[Math.Abs(n)];
            for (int i =0; i < output.Length; i++) {
                output[i] = this;
            }
            return output;
        }
"@

# Console Friendliness
@"
        public static string SetConsoleForeground($TypeName color) {
            StringBuilder sb = new StringBuilder();
            sb.Append((char)27);
            sb.Append("[38;2;");
            sb.Append(color.Red);
            sb.Append(";");
            sb.Append(color.Green);
            sb.Append(";");
            sb.Append(color.Blue);
            sb.Append("m");                
            return sb.ToString();
        }
            
        public static string ResetConsoleForeground() {
            StringBuilder sb = new StringBuilder();
            sb.Append((char)27);
            sb.Append("[39m");
            return sb.ToString();
        }

        public static string SetConsoleBackground($TypeName color) {
            StringBuilder sb = new StringBuilder();
            sb.Append((char)27);
            sb.Append("[48;2;");
            sb.Append(color.Red);
            sb.Append(";");
            sb.Append(color.Green);
            sb.Append(";");
            sb.Append(color.Blue);            
            sb.Append("m");                
            return sb.ToString();
        }

        public static string ResetConsoleBackground() {
            StringBuilder sb = new StringBuilder();
            sb.Append((char)27);
            sb.Append("[49m");
            return sb.ToString();
        }

        public static string SetConsoleColor($TypeName color, int index) {
            index = index % 255;
            if (index < 0) { index = 255 - index; }

            StringBuilder sb = new StringBuilder();
            sb.Append((char)27);
            sb.Append("]4;");
            sb.Append(index);            
            sb.Append(";rgb:");
            sb.Append(color.ANSI);
            sb.Append((char)27);
            sb.Append("\\");
            return sb.ToString();
        }
            
        public string WriteConsole(string message) {
            StringBuilder sb = new StringBuilder();
            sb.Append($TypeName.SetConsoleForeground(this));
            sb.Append(message);
            sb.Append($TypeName.ResetConsoleForeground());
            return sb.ToString();
        }
"@

# CSS Support
@"
        public string SetCssForeground() {
            StringBuilder sb = new StringBuilder();
            sb.Append("color:");
            sb.Append(this.CSS);
            sb.Append(";");
            return sb.ToString();
        }

        public string SetCssBackground() {
            StringBuilder sb = new StringBuilder();
            sb.Append("background-color:");
            sb.Append(this.CSS);
            sb.Append(";");
            return sb.ToString();
        }
"@

@"
        public static $TypeName FromRGB(byte red, byte green, byte blue) {
            return new $TypeName(red, green, blue, 255);
        }
"@

@"
        public static $TypeName FromHSL(double hue = 0, double saturation = 0, double luminance = 0) {
            // Compute the chromiance
            double chromiance = (1.0 - Math.Abs((2.0 * luminance) - 1.0)) * saturation;
            // Determine the sextant of the hue
            // (which slice of 6-sliced-pie)
            double sextant = hue / 60;
            // The sextant is used to determine our distance from an exact angle
            // This is called the "x-factor" (seriously)
            double xfactor = chromiance * (1.0 - Math.Abs(sextant % 2.0 -1.0));

            // Our modulo is how much our luma and chroma differ.
            double modulo  = luminance - (chromiance /2);

            // Zero out our RGB
            double red = 0.0;
            double green = 0.0;
            double blue = 0.0;            
            if (sextant <= 0.0) {
                sextant = 6.0 - (sextant % 6.0);
            }          
                
            sextant = Math.Floor(sextant);

            // Go around the color wheel
            // Sextant 0
            if (sextant < 1.0) {
                red = chromiance;
                green = xfactor;
            } 
            else if (sextant < 2.0) {
                red = xfactor;
                green = chromiance;
            } 
            else if (sextant < 3.0) {
                green = chromiance;
                blue = xfactor;
            } 
            else if (sextant < 4.0) {
                green = xfactor;
                blue = chromiance;
            } 
            else if (sextant < 5.0) {
                red = xfactor;
                blue = chromiance;
            }
            else {
                red = chromiance;
                blue = xfactor;
            }

            red += modulo;
            blue += modulo;
            green += modulo;

            $TypeName output = new $TypeName();
            output.Red = (byte)Math.Round(red * 255);
            output.Blue = (byte)Math.Round(blue * 255);
            output.Green = (byte)Math.Round(green * 255);
            return output;
        }
"@

#region Math
@"
        public static $TypeName Add(params $TypeName[] colors) {
            $TypeName output = new $TypeName();
            foreach ($TypeName color in colors) {
                $(
                    @(foreach ($channel in 'Red', 'Green', 'Blue') {
@"
                if ((int)output.$channel + (int)color.$channel <= 255) {
                    output.$channel += color.$channel;
                } else {
                    output.$channel = 255; 
                }
"@        
                    }) -join [Environment]::NewLine
                )                
            }
            return output;
        }
"@

@"
        public static $TypeName Subtract(params $TypeName[] colors) {
            $TypeName output = new $TypeName(colors[0]);
            int n = 0;
            foreach ($TypeName color in colors) {
                n++;
                if (n == 1) {continue; }
                $(
                    @(foreach ($channel in 'Red', 'Green', 'Blue') {
@"
                if (((int)output.$channel - (int)color.$channel) >= 0) {
                    output.$channel -= color.$channel;
                } else {
                    output.$channel = 0; 
                }
"@        
                    }) -join [Environment]::NewLine
                )
            }
            return output;
        }
"@

@"
        public static $TypeName Multiply(params $TypeName[] colors) {
            $TypeName output = new $TypeName();
            foreach ($TypeName color in colors) {
                $(
                    @(foreach ($channel in 'Red', 'Green', 'Blue', 'Alpha') {
@"
                if (((int)output.$channel * (int)color.$channel) <= 255) {
                    output.$channel *= color.$channel;
                } else {
                    output.$channel = 255;
                }
"@        
                    }) -join [Environment]::NewLine
                )                
            }
            return output;
        }
"@

@"
        public static $TypeName Divide(params $TypeName[] colors) {
            $TypeName output = new $TypeName(colors[0]);
            int n = 0;
            foreach ($TypeName color in colors) {
                n++;
                if (n == 1) {continue; }                
                $(
                    @(foreach ($channel in 'Red', 'Green', 'Blue', 'Alpha') {
@"
                if (((int)output.$channel / (int)color.$channel) >= 0) {
                    output.$channel /= color.$channel;
                } else {
                    output.$channel = 255;
                }
"@        
                    }) -join [Environment]::NewLine
                )                
            }
            return output;
        }
"@
#endregion Math
)
)
@"
namespace $Namespace {

    using System;
    using System.IO;
    using System.Numerics;    
    using System.Runtime.InteropServices;
    using System.Text;

    [StructLayout(LayoutKind.Sequential)]
    public $Structure $TypeName : IComparable {

$(
    $field -join [Environment]::NewLine
)        
$(
    $Constructor -join [Environment]::NewLine
)
$(
    $property -join [Environment]::NewLine
)
$(
    $Operator -join [Environment]::NewLine
)
$(
    $method -Join [Environment]::Newline
)                        
        public $TypeName this[int rgba] {
            get {
                $TypeName other = new $TypeName();
                if (rgba > 0xffffff) {
                    other.Red = (byte)((rgba & 0xff000000) >> 24);
                    other.Green = (byte)((rgba & 0x00ff0000) >> 16);
                    other.Blue = (byte)((rgba & 0x0000ff00) >> 8);
                    other.Alpha = (byte)(rgba & 0x000000ff);
                } else {
                    other.Red = (byte)((rgba & 0xff0000) >> 16);
                    other.Green = (byte)((rgba & 0x00ff00) >> 8);
                    other.Blue = (byte)(rgba & 0x0000ff);
                    other.Alpha = 255;
                }
                return other;
            }
            set {
                if (rgba > 0xffffff) {
                    this.Red = (byte)((rgba & 0xff000000) >> 24);
                    this.Green = (byte)((rgba & 0x00ff0000) >> 16);
                    this.Blue = (byte)((rgba & 0x0000ff00) >> 8);
                    this.Alpha = (byte)(rgba & 0x000000ff);
                } else {
                    this.Red = (byte)((rgba & 0xff0000) >> 16);
                    this.Green = (byte)((rgba & 0x00ff00) >> 8);
                    this.Blue = (byte)(rgba & 0x0000ff);
                    this.Alpha = 255;
                }
            }            
        }        
    }
}
"@ 

