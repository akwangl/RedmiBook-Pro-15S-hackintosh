/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20200925 (64-bit version)
 * Copyright (c) 2000 - 2020 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of /Volumes/EFI/EFI/OC/ACPI/SSDT-LID0.aml, Sun Sep 27 17:05:22 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x000001DB (475)
 *     Revision         0x02
 *     Checksum         0xE0
 *     OEM ID           "QHUYD"
 *     OEM Table ID     "LID0"
 *     OEM Revision     0x00000000 (0)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200925 (538970405)
 */
DefinitionBlock ("", "SSDT", 2, "QHUYD", "LID0", 0x00000000)
{
    External (_SB_.PCI0.LPC0.EC0_, DeviceObj)
    External (_SB_.PCI0.LPC0.EC0_.ALBH, MethodObj)    // 2 Arguments
    External (_SB_.PCI0.LPC0.EC0_.ECRD, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPC0.EC0_.FPPT, FieldUnitObj)
    External (_SB_.PCI0.LPC0.EC0_.HSPL, FieldUnitObj)
    External (_SB_.PCI0.LPC0.EC0_.LSTE, FieldUnitObj)
    External (_SB_.PCI0.LPC0.EC0_.PTPL, FieldUnitObj)
    External (_SB_.PCI0.LPC0.EC0_.SPPT, FieldUnitObj)
    External (_SB_.PCI0.LPC0.EC0_.STTC, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC0.LID0, DeviceObj)
    External (LIDS, FieldUnitObj)

    Method (\_SB.PCI0.LPC0.EC0.HPTL, 0, NotSerialized)
    {
        If ((PTPL > Zero))
        {
            ALBH (0x06, (FPPT * 0x03E8))
            ALBH (0x07, (SPPT * 0x03E8))
            ALBH (0x05, (HSPL * 0x03E8))
            Return (One)
        }

        Return (Zero)
    }

    Method (\_SB.PCI0.LPC0.EC0._Q80, 0, NotSerialized)  // _Qxx: EC Query, xx=0x00-0xFF
    {
        If ((LSTE == Zero))
        {
            ALBH (0x06, 0x4E20)
            ALBH (0x07, 0x4E20)
            ALBH (0x05, 0x00051C98)
        }
        Else
        {
            STTC ()
        }

        LIDS = ECRD (RefOf (LSTE))
        Notify (LID0, 0x80) // Status Change
    }
}

