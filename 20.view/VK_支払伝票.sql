--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [toho].[VK_Žx•¥“`•[]
--****** XV—š—ð @@: 2001/05/22 V‹Kì¬ yamamura.
--****** XV—š—ð @@: 2002/09/13 Ž©ŽÐŽd“üæCD’Ç‰Á  by miyagi
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VK_Žx•¥“`•[') and sysstat & 0xf = 2)
	drop view VK_Žx•¥“`•[
GO

CREATE VIEW VK_Žx•¥“`•[

AS

SELECT 
	K_Žx•¥“`•[HF.Šé‹ÆCD,
	K_Žx•¥“`•[HF.“`•[”Ô†,
	K_Žx•¥“`•[HF.Žd“üæCD,
	M_Šé‹ÆŽd“üæ.Ž©ŽÐŽd“üæCD,
	M_Žd“üæ.Žd“üæ—ªÌ, 
	K_Žx•¥“`•[HF.Žx•¥“ú,
	K_Žx•¥“`•[HF.“`•[‡Œv‹àŠz,
	K_Žx•¥“`•[MF.s”Ô†,
	K_Žx•¥“`•[MF.Žx•¥•û–@,
	K_Žx•¥“`•[MF.Žx•¥‹àŠz,
	K_Žx•¥“`•[MF.ŽèŒ`”Ô†,
	K_Žx•¥“`•[MF.ŽèŒ`–žŠú“ú
FROM (((K_Žx•¥“`•[HF LEFT JOIN K_Žx•¥“`•[MF
ON 	K_Žx•¥“`•[HF.Šé‹ÆCD=K_Žx•¥“`•[MF.Šé‹ÆCD 
AND K_Žx•¥“`•[HF.“`•[”Ô†=K_Žx•¥“`•[MF.“`•[”Ô†)
LEFT JOIN M_Žd“üæ ON K_Žx•¥“`•[HF.Žd“üæCD = M_Žd“üæ.Žd“üæCD)
LEFT JOIN M_Šé‹ÆŽd“üæ 
ON K_Žx•¥“`•[HF.Žd“üæCD = M_Šé‹ÆŽd“üæ.Žd“üæCD
AND K_Žx•¥“`•[HF.Šé‹ÆCD=M_Šé‹ÆŽd“üæ.Šé‹ÆCD )
GO



