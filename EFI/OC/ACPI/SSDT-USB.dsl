/*
 * SSDT-USB.dsl - USB port mapping customization for Ryzen 5600H
 *
 * Customizes _UPC (UPC1) values on macOS (_OSI ("Darwin")):
 * - XHC0.RHUB.PRT3 (Webcam): set Connector Type to Internal (0xFF)
 * - XHC0.RHUB.PRT4 (Bluetooth): set PortIsConnectable to Enabled (0xFF)
 * - XHC1.RHUB.PRT3 (Fingerprint): set PortIsConnectable to Disabled (0x00)
 *
 * Note: Disable the global "_UPC PortIsConnectable 0->1" ACPI Patch in config.plist
 * so XHC1.RHUB.PRT2 remains disabled (0x00, 0xFF) as defined in OEM DSDT.
 */
DefinitionBlock ("", "SSDT", 2, "ACDT", "USBMAP", 0x00000000)
{
    External (_OSI, MethodObj)
    External (_SB_.PCI0.GP17.XHC0.RHUB, DeviceObj)
    External (_SB_.PCI0.GP17.XHC0.RHUB.PRT3.UPC1, PkgObj)
    External (_SB_.PCI0.GP17.XHC0.RHUB.PRT4.UPC1, PkgObj)
    External (_SB_.PCI0.GP17.XHC1.RHUB, DeviceObj)
    External (_SB_.PCI0.GP17.XHC1.RHUB.PRT3.UPC1, PkgObj)

    Scope (\_SB.PCI0.GP17.XHC0.RHUB)
    {
        Method (_INI, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                // PRT3: Built-in Webcam -> Internal (0xFF)
                \_SB.PCI0.GP17.XHC0.RHUB.PRT3.UPC1 [One] = 0xFF
                // PRT4: Built-in Bluetooth -> Connectable (0xFF)
                \_SB.PCI0.GP17.XHC0.RHUB.PRT4.UPC1 [Zero] = 0xFF
            }
        }
    }

    Scope (\_SB.PCI0.GP17.XHC1.RHUB)
    {
        Method (_INI, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                // PRT3: ELAN Fingerprint -> Disabled (0x00)
                \_SB.PCI0.GP17.XHC1.RHUB.PRT3.UPC1 [Zero] = Zero
            }
        }
    }
}
