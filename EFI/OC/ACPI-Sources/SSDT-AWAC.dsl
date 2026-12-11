/*
 * Enable the legacy RTC and disable AWAC for Darwin on platforms
 * where firmware provides both clocks selected by root STAS.
 * Prebuilt SSDT-AWAC.aml in ACPI/ comes from Dortania's Getting-Started-With-ACPI.
 */
DefinitionBlock ("", "SSDT", 2, "DRTNIA", "AWAC", 0x00000000)
{
    External (\STAS, IntObj)

    Scope (_SB)
    {
        If (_OSI ("Darwin"))
        {
            \STAS = One
        }
    }
}
