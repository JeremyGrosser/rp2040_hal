--
--  Copyright (C) 2022 Jeremy Grosser <jeremy@synack.me>
--
--  SPDX-License-Identifier: BSD-3-Clause
--
with AUnit.Assertions;
with RP.Clock;
with RP;
with RP2350_SVD.CLOCKS;

package body Clock_Tests is

   procedure Test_Enable
      (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      use AUnit.Assertions;
   begin
      RP.Clock.Enable_PERI;
      Assert (RP.Clock.Frequency (RP.Clock.PERI) = 150_000_000,
         "clk_peri is not running at 150 MHz");
      RP.Clock.Enable_ADC;
      Assert (RP.Clock.Frequency (RP.Clock.ADC) = 48_000_000,
         "clk_adc is not running at 48 MHz");
   end Test_Enable;

   procedure Test_Counter
      (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      use AUnit.Assertions;
   begin
      Assert (RP.Clock.Frequency (RP.Clock.SYS) = 150_000_000, "Unexpected clk_sys value");
      Assert (RP.Clock.Frequency
         (RP.Clock.SYS,
          Rounded  => False,
          Accuracy => 15)
          in (150_000_000 - 64) .. (150_000_000 + 64),
          "Fractional clk_sys out of range");
      Assert (RP.Clock.Frequency
         (RP.Clock.SYS,
          Rounded => False,
          Accuracy => 5)
          in (150_000_000 - 65535) .. (150_000_000 + 65535),
          "Low accuracy clk_sys out of range");
   end Test_Counter;

   procedure Test_GP_Source
      (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      use AUnit.Assertions;
      use RP2350_SVD.CLOCKS;
      Expected : constant array (RP.Clock.GP_Source) of CLK_GPOUT0_CTRL_AUXSRC_Field :=
         (RP.Clock.PLL_SYS => clksrc_pll_sys,
          RP.Clock.GPIN0 => clksrc_gpin0,
          RP.Clock.GPIN1 => clksrc_gpin1,
          RP.Clock.PLL_USB => clksrc_pll_usb,
          RP.Clock.PLL_USB_REF_OPCG => clksrc_pll_usb_primary_ref_opcg,
          RP.Clock.ROSC => rosc_clksrc,
          RP.Clock.XOSC => xosc_clksrc,
          RP.Clock.LPOSC => lposc_clksrc,
          RP.Clock.SYS => clk_sys,
          RP.Clock.USB => clk_usb,
          RP.Clock.ADC => clk_adc,
          RP.Clock.REF => clk_ref,
          RP.Clock.PERI => clk_peri,
          RP.Clock.HSTX => clk_hstx,
          RP.Clock.CLK2FC => otp_clk2fc);
   begin
      RP.Clock.Disable (RP.Clock.GPOUT0);
      for Source in Expected'Range loop
         RP.Clock.Set_Source (RP.Clock.GPOUT0, Source);
         Assert (CLOCKS_Periph.CLK_GPOUT0_CTRL.AUXSRC = Expected (Source),
            "Wrong AUXSRC for " & Source'Image);
      end loop;
      RP.Clock.Set_Source (RP.Clock.GPOUT0, RP.Clock.PLL_SYS);
   end Test_GP_Source;

   overriding
   procedure Register_Tests
      (T : in out Clock_Test)
   is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Test_Enable'Access, "Enable");
      Register_Routine (T, Test_Counter'Access, "Counter");
      Register_Routine (T, Test_GP_Source'Access, "GP_Source");
   end Register_Tests;

   overriding
   function Name
      (T : Clock_Test)
      return AUnit.Message_String
   is (AUnit.Format ("RP.Clock"));

end Clock_Tests;
