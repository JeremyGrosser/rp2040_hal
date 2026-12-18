--
--  Copyright (C) 2026 Jeremy Grosser <jeremy@synack.me>
--
--  SPDX-License-Identifier: BSD-3-Clause
--
with HAL; use HAL;
with System;

package RP.Sysinfo
   with Preelaborate
is
   type CHIP_ID_Register is record
      REVISION     : UInt4;
      PART         : UInt16;
      MANUFACTURER : UInt12;
   end record
      with Volatile_Full_Access,
           Object_Size => 32;
   for CHIP_ID_Register use record
      REVISION     at 0 range 28 .. 31;
      PART         at 0 range 12 .. 27;
      MANUFACTURER at 0 range 0 .. 11;
   end record;

   SYSINFO_Base : constant := 16#4000_0000#;

   CHIP_ID : CHIP_ID_Register
      with Import, Address => System'To_Address (SYSINFO_Base);
end RP.Sysinfo;
