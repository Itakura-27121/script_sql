--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [dbo].[VS_‰ïŒv˜AŒgƒAƒCƒr[IF_‘¼Š¨’è]
--****** XV—š—ð     : Rev 14.2.1  V‹Kì¬ ŽR‘º
--****** XV—š—ð     : Rev 15.12.17  •”–åCD‚ÌŒo”ïÌŽd“ü‘Î‰ž ŽR‘º
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_‰ïŒv˜AŒgƒAƒCƒr[IF_‘¼Š¨’è') and sysstat & 0xf = 2)
	drop view VS_‰ïŒv˜AŒgƒAƒCƒr[IF_‘¼Š¨’è
GO


CREATE VIEW [dbo].[VS_‰ïŒv˜AŒgƒAƒCƒr[IF_‘¼Š¨’è]

AS

SELECT
	S_U‘Ö“`•[MF_HÞ.Šé‹ÆCD,
    Convert(Varchar, DateAdd(d, -1, DateAdd(m, 1, Convert(Datetime, Left(S_U‘Ö“`•[HF.U‘Ö“ú, 8) + '01'))), 112) AS “`•[“ú•t,
	S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†,
	TBL_HÞ‰È–Ú.‰È–ÚCD,
	CASE WHEN TBL_æ‰È–Ú.Œo”ï‹æ•ª=1 THEN
    		CASE WHEN IsNull(M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD ELSE M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END 
		ELSE
    		CASE WHEN IsNull(M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD ELSE M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END 
		END AS Žd“üŽ©ŽÐŠÇ—“X•ÜCD,
	S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD AS “X•ÜCD1,
	S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD,
	S_U‘Ö“`•[HF.U‘ÖŒ³‰È–ÚCD,
	TBL_Œ³‰È–Ú.‰È–ÚCD AS •ÏŠ·ŒãU‘ÖŒ³‰È–ÚCD,
	TBL_Œ³‰È–Ú.Œo”ï‹æ•ª AS U‘ÖŒ³Œo”ï‹æ•ª,
	CASE WHEN TBL_æ‰È–Ú.Œo”ï‹æ•ª=1 THEN
    		CASE WHEN IsNull(M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD ELSE M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END 
		ELSE
    		CASE WHEN IsNull(M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD ELSE M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END 
		END AS Œo”ïŽ©ŽÐŠÇ—“X•ÜCD,
	S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD AS “X•ÜCD2,
	S_U‘Ö“`•[HF.U‘Öæ•”–åCD,
	S_U‘Ö“`•[HF.U‘Öæ‰È–ÚCD,
	TBL_æ‰È–Ú.‰È–ÚCD AS •ÏŠ·ŒãU‘Öæ‰È–ÚCD,
	TBL_æ‰È–Ú.Œo”ï‹æ•ª AS U‘ÖæŒo”ï‹æ•ª,
	CASE WHEN TBL_æ‰È–Ú.Œo”ï‹æ•ª=1 THEN TBL_æ‰È–Ú.‰È–ÚCD ELSE TBL_Œ³‰È–Ú.‰È–ÚCD END AS SMILEŒvã‰È–ÚCD,
	S_U‘Ö“`•[MF_HÞ.U‘Ö‹àŠz,
	S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD AS “X•ÜCD,
	S_U‘Ö“`•[HF.U‘Ö“ú AS ¸ŽZŽd“ü“ú,
	CASE WHEN TBL_æ‰È–Ú.Œo”ï‹æ•ª=1 THEN
    		S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD  
		ELSE
    		S_U‘Ö“`•[HF.U‘Öæ•”–åCD  
		END AS Žd“ü•”–åCD,
	CASE WHEN TBL_æ‰È–Ú.Œo”ï‹æ•ª=1 THEN
    		S_U‘Ö“`•[HF.U‘Öæ•”–åCD  
		ELSE
    		S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD  
		END AS Œo”ï•”–åCD


FROM S_U‘Ö“`•[MF_HÞ

LEFT JOIN S_U‘Ö“`•[HF
	ON S_U‘Ö“`•[MF_HÞ.Šé‹ÆCD=S_U‘Ö“`•[HF.Šé‹ÆCD
	AND S_U‘Ö“`•[MF_HÞ.U‘Ö“`•[”Ô†=S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†

LEFT JOIN M_Šé‹ÆHÞ
	ON S_U‘Ö“`•[MF_HÞ.Šé‹ÆCD=M_Šé‹ÆHÞ.Šé‹ÆCD
	AND S_U‘Ö“`•[MF_HÞ.Šé‹ÆHÞCD=M_Šé‹ÆHÞ.Šé‹ÆHÞCD

LEFT JOIN M_‘å•ª—Þ AS TBL_HÞ‰È–Ú
	ON M_Šé‹ÆHÞ.Šé‹ÆCD = TBL_HÞ‰È–Ú.Šé‹ÆCD
   AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = TBL_HÞ‰È–Ú.‘å•ª—ÞCD

--U‘ÖŒ³‰È–Ú•ÏŠ·--STA
LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_Œ³‰È–Ú•ÏŠ·A
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_Œ³‰È–Ú•ÏŠ·A.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD = M_Œ³‰È–Ú•ÏŠ·A.“X•ÜCD
	AND S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD = M_Œ³‰È–Ú•ÏŠ·A.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_Œ³‰È–Ú•ÏŠ·A.‘å•ª—ÞCD
	AND M_Šé‹ÆHÞ.’†•ª—ÞCD = M_Œ³‰È–Ú•ÏŠ·A.’†•ª—ÞCD

LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_Œ³‰È–Ú•ÏŠ·B
	ON S_U‘Ö“`•[HF.Šé‹ÆCD  = M_Œ³‰È–Ú•ÏŠ·B.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD = M_Œ³‰È–Ú•ÏŠ·B.“X•ÜCD
	AND S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD = M_Œ³‰È–Ú•ÏŠ·B.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_Œ³‰È–Ú•ÏŠ·B.‘å•ª—ÞCD
	AND M_Œ³‰È–Ú•ÏŠ·B.’†•ª—ÞCD = 0

LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_Œ³‰È–Ú•ÏŠ·C
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_Œ³‰È–Ú•ÏŠ·C.Šé‹ÆCD
	AND M_Œ³‰È–Ú•ÏŠ·C.“X•ÜCD = 0
	AND S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD = M_Œ³‰È–Ú•ÏŠ·C.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_Œ³‰È–Ú•ÏŠ·C.‘å•ª—ÞCD
	AND M_Šé‹ÆHÞ.’†•ª—ÞCD = M_Œ³‰È–Ú•ÏŠ·C.’†•ª—ÞCD

LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_Œ³‰È–Ú•ÏŠ·D
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_Œ³‰È–Ú•ÏŠ·D.Šé‹ÆCD
	AND M_Œ³‰È–Ú•ÏŠ·D.“X•ÜCD = 0
	AND S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD = M_Œ³‰È–Ú•ÏŠ·D.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_Œ³‰È–Ú•ÏŠ·D.‘å•ª—ÞCD
	AND M_Œ³‰È–Ú•ÏŠ·D.’†•ª—ÞCD = 0

LEFT JOIN M_‰È–Ú AS TBL_Œ³‰È–Ú
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = TBL_Œ³‰È–Ú.Šé‹ÆCD
	AND CASE WHEN S_U‘Ö“`•[HF.U‘ÖŒ³‰È–ÚCD = 0
		THEN IsNull(M_Œ³‰È–Ú•ÏŠ·A.•ÏŠ·Œã‰È–ÚCD, IsNull(M_Œ³‰È–Ú•ÏŠ·B.•ÏŠ·Œã‰È–ÚCD, IsNull(M_Œ³‰È–Ú•ÏŠ·C.•ÏŠ·Œã‰È–ÚCD, IsNull(M_Œ³‰È–Ú•ÏŠ·D.•ÏŠ·Œã‰È–ÚCD, TBL_HÞ‰È–Ú.‰È–ÚCD))))
		ELSE S_U‘Ö“`•[HF.U‘ÖŒ³‰È–ÚCD
		END = TBL_Œ³‰È–Ú.‰È–ÚCD
--U‘ÖŒ³‰È–Ú•ÏŠ·--END



--U‘Öæ‰È–Ú•ÏŠ·--STA
LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_æ‰È–Ú•ÏŠ·A
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_æ‰È–Ú•ÏŠ·A.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD = M_æ‰È–Ú•ÏŠ·A.“X•ÜCD
	AND S_U‘Ö“`•[HF.U‘Öæ•”–åCD = M_æ‰È–Ú•ÏŠ·A.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_æ‰È–Ú•ÏŠ·A.‘å•ª—ÞCD
	AND M_Šé‹ÆHÞ.’†•ª—ÞCD = M_æ‰È–Ú•ÏŠ·A.’†•ª—ÞCD

LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_æ‰È–Ú•ÏŠ·B
	ON S_U‘Ö“`•[HF.Šé‹ÆCD  = M_æ‰È–Ú•ÏŠ·B.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD = M_æ‰È–Ú•ÏŠ·B.“X•ÜCD
	AND S_U‘Ö“`•[HF.U‘Öæ•”–åCD = M_æ‰È–Ú•ÏŠ·B.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_æ‰È–Ú•ÏŠ·B.‘å•ª—ÞCD
	AND M_æ‰È–Ú•ÏŠ·B.’†•ª—ÞCD = 0

LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_æ‰È–Ú•ÏŠ·C
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_æ‰È–Ú•ÏŠ·C.Šé‹ÆCD
	AND M_æ‰È–Ú•ÏŠ·C.“X•ÜCD = 0
	AND S_U‘Ö“`•[HF.U‘Öæ•”–åCD = M_æ‰È–Ú•ÏŠ·C.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_æ‰È–Ú•ÏŠ·C.‘å•ª—ÞCD
	AND M_Šé‹ÆHÞ.’†•ª—ÞCD = M_æ‰È–Ú•ÏŠ·C.’†•ª—ÞCD

LEFT JOIN M_‰È–Ú•ÏŠ·Ý’è M_æ‰È–Ú•ÏŠ·D
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_æ‰È–Ú•ÏŠ·D.Šé‹ÆCD
	AND M_æ‰È–Ú•ÏŠ·D.“X•ÜCD = 0
	AND S_U‘Ö“`•[HF.U‘Öæ•”–åCD = M_æ‰È–Ú•ÏŠ·D.•”–åCD
	AND M_Šé‹ÆHÞ.‘å•ª—ÞCD = M_æ‰È–Ú•ÏŠ·D.‘å•ª—ÞCD
	AND M_æ‰È–Ú•ÏŠ·D.’†•ª—ÞCD = 0

LEFT JOIN M_‰È–Ú AS TBL_æ‰È–Ú
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = TBL_æ‰È–Ú.Šé‹ÆCD
	AND CASE WHEN S_U‘Ö“`•[HF.U‘Öæ‰È–ÚCD = 0
		THEN IsNull(M_æ‰È–Ú•ÏŠ·A.•ÏŠ·Œã‰È–ÚCD, IsNull(M_æ‰È–Ú•ÏŠ·B.•ÏŠ·Œã‰È–ÚCD, IsNull(M_æ‰È–Ú•ÏŠ·C.•ÏŠ·Œã‰È–ÚCD, IsNull(M_æ‰È–Ú•ÏŠ·D.•ÏŠ·Œã‰È–ÚCD, TBL_HÞ‰È–Ú.‰È–ÚCD))))
		ELSE S_U‘Ö“`•[HF.U‘Öæ‰È–ÚCD
		END = TBL_æ‰È–Ú.‰È–ÚCD
--U‘Öæ‰È–Ú•ÏŠ·--END


LEFT JOIN M_“X•ÜÚ× M_U‘ÖŒ³“X•ÜÚ×
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_U‘ÖŒ³“X•ÜÚ×.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD = M_U‘ÖŒ³“X•ÜÚ×.“X•ÜCD


LEFT JOIN M_“X•ÜÚ× M_U‘Öæ“X•ÜÚ×
	ON S_U‘Ö“`•[HF.Šé‹ÆCD = M_U‘Öæ“X•ÜÚ×.Šé‹ÆCD
	AND S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD = M_U‘Öæ“X•ÜÚ×.“X•ÜCD


WHERE TBL_Œ³‰È–Ú.Œo”ï‹æ•ª<>TBL_æ‰È–Ú.Œo”ï‹æ•ª
AND S_U‘Ö“`•[MF_HÞ.U‘Ö‹àŠz<>0


GO


