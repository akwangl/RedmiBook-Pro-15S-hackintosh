/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of /Volumes/EFI/EFI/OC/ACPI/SSDT-GPRW.aml, Sun Sep 27 17:05:22 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x000000F5 (245)
 *     Revision         0x02
 *     Checksum         0x1E
 *     OEM ID           "OCLT"
 *     OEM Table ID     "GPRW"
 *     OEM Revision     0x00000000 (0)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200925 (538970405)
 */
DefinitionBlock ("", "SSDT", 2, "OCLT", "GPRW", 0x00000000)
{
    External (_SB_.PCI0.GP17, DeviceObj)
    External (_SB_.PCI0.GP17.XHC0._PRW, PkgObj)
    External (_SB_.PCI0.GP17.XHC1._PRW, PkgObj)
    External (XPRW, MethodObj)    // 2 Arguments

    Scope (\)
    {
        Method (GPRW, 2, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                If ((Arg0 == 0x19))
                {
                    Return (Package (0x02)
                    {
                        0x19, 
                        Zero
                    })
                }

                If ((Arg1 == 0x19))
                {
                    Return (Package (0x02)
                    {
                        0x19, 
                        Zero
                    })
                }
            }

            Return (XPRW (Arg0, Arg1))
        }
    }

    Scope (\_SB.PCI0.GP17)
    {
        If (_OSI ("Darwin"))
        {
            Method (_INI, 0, NotSerialized)  // _INI: Initialize
            {
                ^XHC0._PRW [One] = Zero
                ^XHC1._PRW [One] = Zero
            }
        }
    }
}

