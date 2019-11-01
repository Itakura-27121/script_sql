--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [dbo].[VS_‰ïŒv˜AŒgƒAƒCƒr[IF_U‘Ö]
--****** XV—š—ð     : Rev 13.7.4  V‹Kì¬ —é–Ø
--******              : Rev 14.2.4  Œo”ï•ª‚ðœŠO ŽR‘º
--******              : Rev 15.9.16 ƒrƒ…[‚Ì‚‘¬‰»iƒ[ƒN‚ðŽ–‘O‚Éì¬j —é–Ø
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_‰ïŒv˜AŒgƒAƒCƒr[IF_U‘Ö') and sysstat & 0xf = 2)
	drop view VS_‰ïŒv˜AŒgƒAƒCƒr[IF_U‘Ö
GO

CREATE VIEW VS_‰ïŒv˜AŒgƒAƒCƒr[IF_U‘Ö

AS

SELECT WK_MAIN.Šé‹ÆCD
     , Convert(Varchar, DateAdd(d, -1, DateAdd(m, 1, Convert(Datetime, Left(U‘Ö“ú, 8) + '01'))), 112) AS “`•[“ú•t
     , Right(Left(Replace(U‘Ö“ú, '/', ''), 6), 4) + '01' AS “`•[”Ô†
     , 1 AS “üoŒÉ‹æ•ª_“üŒÉ
     , 2 AS “üoŒÉ‹æ•ª_oŒÉ
     , CASE WHEN IsNull(M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN WK_MAIN.U‘ÖŒ³“X•ÜCD ELSE M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END AS U‘ÖŒ³Ž©ŽÐŠÇ—“X•ÜCD
     , CASE WHEN IsNull(M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN WK_MAIN.U‘Öæ“X•ÜCD ELSE M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END AS U‘ÖæŽ©ŽÐŠÇ—“X•ÜCD
     , WK_MAIN.U‘ÖŒ³“X•ÜCD AS “X•ÜCD1
     , WK_MAIN.U‘Öæ“X•ÜCD AS “X•ÜCD2
     , Convert(Varchar, ¤•iCD—p•”–åCD1) + ’¼ÚŠÔÚ‹æ•ª AS ¤•iCD1
     , Convert(Varchar, ¤•iCD—p•”–åCD2) + ’¼ÚŠÔÚ‹æ•ª AS ¤•iCD2
     , Convert(Numeric, SUM(ROUND(U‘Ö‹àŠz, 0))) AS U‘Ö‹àŠz
     , Convert(Datetime, Left(U‘Ö“ú, 8) + '01') AS U‘Ö“ú
     , WK_MAIN.U‘Öæ“X•ÜCD AS “X•ÜCD
  FROM WS_‰ïŒv˜AŒgƒAƒCƒr[IF_U‘Ö WK_MAIN
  LEFT JOIN M_“X•Ü M_U‘ÖŒ³“X•Ü
    ON M_U‘ÖŒ³“X•Ü.Šé‹ÆCD = WK_MAIN.Šé‹ÆCD
   AND M_U‘ÖŒ³“X•Ü.“X•ÜCD = WK_MAIN.U‘ÖŒ³“X•ÜCD
  LEFT JOIN M_“X•ÜÚ× M_U‘ÖŒ³“X•ÜÚ×
    ON M_U‘ÖŒ³“X•ÜÚ×.Šé‹ÆCD = WK_MAIN.Šé‹ÆCD
   AND M_U‘ÖŒ³“X•ÜÚ×.“X•ÜCD = WK_MAIN.U‘ÖŒ³“X•ÜCD
  LEFT JOIN M_“X•Ü M_U‘Öæ“X•Ü
    ON M_U‘Öæ“X•Ü.Šé‹ÆCD = WK_MAIN.Šé‹ÆCD
   AND M_U‘Öæ“X•Ü.“X•ÜCD = WK_MAIN.U‘Öæ“X•ÜCD
  LEFT JOIN M_“X•ÜÚ× M_U‘Öæ“X•ÜÚ×
    ON M_U‘Öæ“X•ÜÚ×.Šé‹ÆCD = WK_MAIN.Šé‹ÆCD
   AND M_U‘Öæ“X•ÜÚ×.“X•ÜCD = WK_MAIN.U‘Öæ“X•ÜCD

 GROUP BY
	   WK_MAIN.Šé‹ÆCD
     , Convert(Varchar, DateAdd(d, -1, DateAdd(m, 1, Convert(Datetime, Left(U‘Ö“ú, 8) + '01'))), 112) 
     , Right(Left(Replace(U‘Ö“ú, '/', ''), 6), 4) + '01'
     , CASE WHEN IsNull(M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN WK_MAIN.U‘ÖŒ³“X•ÜCD ELSE M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END 
     , CASE WHEN IsNull(M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD, 0) = 0 THEN WK_MAIN.U‘Öæ“X•ÜCD ELSE M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD END 
     , WK_MAIN.U‘ÖŒ³“X•ÜCD 
     , WK_MAIN.U‘Öæ“X•ÜCD 
     , Convert(Varchar, ¤•iCD—p•”–åCD1) + ’¼ÚŠÔÚ‹æ•ª 
     , Convert(Varchar, ¤•iCD—p•”–åCD2) + ’¼ÚŠÔÚ‹æ•ª 
     , WK_MAIN.U‘Öæ“X•ÜCD 
     , Convert(Datetime, Left(U‘Ö“ú, 8) + '01')

GO

