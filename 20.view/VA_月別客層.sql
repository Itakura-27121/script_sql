--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : View [VA_ŒŽ•Ê‹q‘w]
--****** XV—š—ð @@: Rev 13.6.13 V‹Kì¬ By ‚–Ø
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_ŒŽ•Ê‹q‘w') and sysstat & 0xf = 2)
	drop view VA_ŒŽ•Ê‹q‘w
GO

CREATE VIEW VA_ŒŽ•Ê‹q‘w

AS


select A_ŒŽ•Ê‹q‘wF.Šé‹ÆCD,
	   A_ŒŽ•Ê‹q‘wF.“X•ÜCD,
	   A_ŒŽ•Ê‹q‘wF.”„ã”NŒŽ,
	   A_ŒŽ•Ê‹q‘wF.”„ã”N“x,
	   A_ŒŽ•Ê‹q‘wF.‹q‘wCD,
	   M_‹q‘w.‹q‘w–¼Ì,
	   A_ŒŽ•Ê‹q‘wF.‘g”,
	   A_ŒŽ•Ê‹q‘wF.‹q”,
	   A_ŒŽ•Ê‹q‘wF.‹àŠz,
	   A_ŒŽ•Ê‹q‘wF.”„ãŒ”,
	   A_ŒŽ•Ê‹q‘wF.XV“ú•t

from A_ŒŽ•Ê‹q‘wF

left join M_‹q‘w
	on  A_ŒŽ•Ê‹q‘wF.Šé‹ÆCD = M_‹q‘w.Šé‹ÆCD 
	and A_ŒŽ•Ê‹q‘wF.‹q‘wCD = M_‹q‘w.‹q‘wCD
 

GO



 