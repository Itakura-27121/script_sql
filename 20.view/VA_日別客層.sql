--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : View [VA_“ú•Ê‹q‘w]
--****** XV—š—ð @@: Rev 13.6.13 V‹Kì¬ By ‚–Ø
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_“ú•Ê‹q‘w') and sysstat & 0xf = 2)
	drop view VA_“ú•Ê‹q‘w
GO

CREATE VIEW VA_“ú•Ê‹q‘w

AS


select A_“ú•Ê‹q‘wF.Šé‹ÆCD,
	   A_“ú•Ê‹q‘wF.“X•ÜCD,
	   A_“ú•Ê‹q‘wF.”„ã“ú,
	   A_“ú•Ê‹q‘wF.‹q‘wCD,
	   M_‹q‘w.‹q‘w–¼Ì,
	   A_“ú•Ê‹q‘wF.‘g”,
	   A_“ú•Ê‹q‘wF.‹q”,
	   A_“ú•Ê‹q‘wF.‹àŠz,
	   A_“ú•Ê‹q‘wF.XV“ú•t

from A_“ú•Ê‹q‘wF

left join M_‹q‘w
	on  A_“ú•Ê‹q‘wF.Šé‹ÆCD = M_‹q‘w.Šé‹ÆCD 
	and A_“ú•Ê‹q‘wF.‹q‘wCD = M_‹q‘w.‹q‘wCD
 

GO



 