/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of ACPI/SSDT-BTIF.aml, Wed Dec 16 17:23:29 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x000000C3 (195)
 *     Revision         0x02
 *     Checksum         0x1F
 *     OEM ID           "Lynx  "
 *     OEM Table ID     "BAT_INFO"
 *     OEM Revision     0x00000000 (0)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200925 (538970405)
 */
DefinitionBlock ("", "SSDT", 2, "Lynx  ", "BAT_INFO", 0x00000000)
{
    External (_SB_.PCI0.LPC0.EC0_, DeviceObj)
    External (_SB_.PCI0.LPC0.EC0_.BATT, DeviceObj)

    Scope (\_SB.PCI0.LPC0.EC0)
    {
        OperationRegion (ECBI, SystemMemory, 0xFEFF0400, 0x01FF)
        Field (ECBI, ByteAcc, Lock, Preserve)
        {
            Offset (0x128), 
            BTMF,   88, 
            Offset (0x137), 
            BTNM,   120, 
            Offset (0x190), 
            BTSN,   256
        }
    }

    Scope (\_SB.PCI0.LPC0.EC0.BATT)
    {
        Name (_PCL, Package (0x01)  // _PCL: Power Consumer List
        {
            _SB
        })
    }
}

