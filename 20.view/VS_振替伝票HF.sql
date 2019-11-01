--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [dbo].[VS_U‘Ö“`•[HF]
--****** XV—š—ð     : Rev 14.4.30  V‹Kì¬ ŽR‘º
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_U‘Ö“`•[HF') and sysstat & 0xf = 2)
	drop view VS_U‘Ö“`•[HF
GO


CREATE VIEW [dbo].[VS_U‘Ö“`•[HF]

AS

SELECT
	S_U‘Ö“`•[HF.Šé‹ÆCD,
    	S_U‘Ö“`•[HF.U‘Ö“ú,
	S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†,
	S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD,
	M_U‘ÖŒ³“X•Ü.“X•Ü–¼Ì AS U‘ÖŒ³“X•Ü–¼Ì,
	S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD,
	S_U‘Ö“`•[HF.U‘ÖŒ³‰È–ÚCD,
	S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD,
	M_U‘Öæ“X•Ü.“X•Ü–¼Ì AS U‘Öæ“X•Ü–¼Ì,
	S_U‘Ö“`•[HF.U‘Öæ•”–åCD,
	S_U‘Ö“`•[HF.U‘Öæ‰È–ÚCD,
	S_U‘Ö“`•[HF.U‘Ö‹àŠz,
	S_U‘Ö“`•[HF.XV“ú•t

FROM S_U‘Ö“`•[HF


--U‘Ö

LEFT JOIN M_“X•Ü M_U‘ÖŒ³“X•Ü
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_U‘ÖŒ³“X•Ü.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD = M_U‘ÖŒ³“X•Ü.“X•ÜCD


LEFT JOIN M_“X•Ü M_U‘Öæ“X•Ü
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_U‘Öæ“X•Ü.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD = M_U‘Öæ“X•Ü.“X•ÜCD


GO


