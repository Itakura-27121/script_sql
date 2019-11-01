if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ—\ŽZ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ—\ŽZ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** ƒIƒuƒWƒFƒNƒg   : ƒrƒ…[ [VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ—\ŽZ]
--****** XV—š—ð       : Rev 15.3.4 V‹Kì¬ by tamura
--******                : Rev 18.8.2 y•ÛŽç‘Î‰žz€–Ú–¼–¾Ž¦ (help-2947)  by tamura
--**************************************************************

CREATE VIEW [dbo].[VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ—\ŽZ]

AS
SELECT
  M_“X•Ü.Šé‹ÆCD
  , M_“X•Ü.“X•ÜCD
  , Z_”NŒŽ“ú.”NŒŽ“ú AS ”„ã“ú 
  , ISNULL(TCD,0) AS TCD
  , ISNULL(VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.—j“ú‹æ•ª,0) AS —j“ú‹æ•ª
  , ISNULL(VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.‹x“ú‹æ•ª,0) AS ‹x“ú‹æ•ª
  , ISNULL(“VŒó,0) AS “VŒó
  , ISNULL(VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.‘”„ã,0) AS ‘”„ã
  , ISNULL(Š„ˆøŒ”,0) AS Š„ˆøŒ”
  , ISNULL(Š„ˆø‹àŠz,0) AS Š„ˆø‹àŠz
  , ISNULL(’lˆøŒ”,0) AS ’lˆøŒ”
  , ISNULL(VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.’lˆø‹àŠz,0) AS ’lˆø‹àŠz
  , ISNULL(”Ì‘£Œ”Œ”,0) AS ”Ì‘£Œ”Œ”
  , ISNULL(”Ì‘£Œ”‹àŠz,0) AS ”Ì‘£Œ”‹àŠz
  , ISNULL(»°ËÞ½—¿,0) AS »°ËÞ½—¿
  , ISNULL(VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.ƒ”„ã,0) AS ƒ”„ã
  , ISNULL(ŠOÅ‘ÎÛ”„ã,0) AS ŠOÅ‘ÎÛ”„ã
  , ISNULL(“àÅ‘ÎÛ”„ã,0) AS “àÅ‘ÎÛ”„ã
  , ISNULL(”ñ‰ÛÅ‘ÎÛ”„ã,0) AS ”ñ‰ÛÅ‘ÎÛ”„ã
  , ISNULL(Á”ïÅ,0) AS Á”ïÅ
  , ISNULL(“àÅÁ”ïÅ,0) AS “àÅÁ”ïÅ
  , ISNULL(‘g”,0) AS ‘g”
  , ISNULL(VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.‹q”,0) AS ‹q”
  , ISNULL(Œ»‹à”„ãŒ”,0) AS Œ»‹à”„ãŒ”
  , ISNULL(Œ»‹à”„ã‹àŠz,0) AS Œ»‹à”„ã‹àŠz
  , ISNULL(¸Ú¼Þ¯Ä”„ãŒ”,0) AS ¸Ú¼Þ¯Ä”„ãŒ”
  , ISNULL(¸Ú¼Þ¯Ä”„ã‹àŠz,0) AS ¸Ú¼Þ¯Ä”„ã‹àŠz
  , ISNULL(‹àŒ””„ãŒ”,0) AS ‹àŒ””„ãŒ”
  , ISNULL(‹àŒ””„ã‹àŠz,0) AS ‹àŒ””„ã‹àŠz
  , ISNULL(¸°ÎßÝ”„ã’Þ‘K‚ ‚èŒ”,0) AS ¸°ÎßÝ”„ã’Þ‘K‚ ‚èŒ”
  , ISNULL(¸°ÎßÝ”„ã’Þ‘K‚ ‚è‹àŠz,0) AS ¸°ÎßÝ”„ã’Þ‘K‚ ‚è‹àŠz
  , ISNULL(¸°ÎßÝ”„ã’Þ‘K‚È‚µŒ”,0) AS ¸°ÎßÝ”„ã’Þ‘K‚È‚µŒ”
  , ISNULL(¸°ÎßÝ”„ã’Þ‘K‚È‚µ‹àŠz,0) AS ¸°ÎßÝ”„ã’Þ‘K‚È‚µ‹àŠz
  , ISNULL(Š|”„”„ãŒ”,0) AS Š|”„”„ãŒ”
  , ISNULL(Š|”„”„ã‹àŠz,0) AS Š|”„”„ã‹àŠz
  , ISNULL(’[”’lˆøŒ”,0) AS ’[”’lˆøŒ”
  , ISNULL(’[”’lˆø‹àŠz,0) AS ’[”’lˆø‹àŠz
  , ISNULL(–ß‚µŒ”,0) AS –ß‚µŒ”
  , ISNULL(–ß‚µ‹àŠz,0) AS –ß‚µ‹àŠz
  , ISNULL(’ù³Œ”,0) AS ’ù³Œ”
  , ISNULL(’ù³‹àŠz,0) AS ’ù³‹àŠz
  , ISNULL(€”õ‹à,0) AS €”õ‹à
  , ISNULL(“ü‹àŒ”,0) AS “ü‹àŒ”
  , ISNULL(“ü‹à‹àŠz,0) AS “ü‹à‹àŠz
  , ISNULL(o‹àŒ”,0) AS o‹àŒ”
  , ISNULL(o‹à‹àŠz,0) AS o‹à‹àŠz
  , ISNULL(•Ô‹àŒ”,0) AS •Ô‹àŒ”
  , ISNULL(•Ô‹à‹àŠz,0) AS •Ô‹à‹àŠz
  , ISNULL(Ú¼ÞŽc‚,0) AS Ú¼ÞŽc‚
  , ISNULL(‹âs“ü‹àŠz,0) AS ‹âs“ü‹àŠz
  , ISNULL(’Þ‘K‰ñŽûŠz,0) AS ’Þ‘K‰ñŽûŠz
  , ISNULL(‰ß•s‘«,0) AS ‰ß•s‘«
  , ISNULL(Žd“ü€”õ‹à,0) AS Žd“ü€”õ‹à
  , ISNULL(Žd“ü‹àŠz,0) AS Žd“ü‹àŠz
  , ISNULL(ŒJ‰z€”õ‹à,0) AS ŒJ‰z€”õ‹à
  , ISNULL(“ü‹àŒã‰ß•s‘«,0) AS “ü‹àŒã‰ß•s‘«
  , ISNULL(‹àŽí10000,0) AS ‹àŽí10000
  , ISNULL(‹àŽí5000,0) AS ‹àŽí5000
  , ISNULL(‹àŽí2000,0) AS ‹àŽí2000
  , ISNULL(‹àŽí1000,0) AS ‹àŽí1000
  , ISNULL(‹àŽí500,0) AS ‹àŽí500
  , ISNULL(‹àŽí100,0) AS ‹àŽí100
  , ISNULL(‹àŽí50,0) AS ‹àŽí50
  , ISNULL(‹àŽí10,0) AS ‹àŽí10
  , ISNULL(‹àŽí5,0) AS ‹àŽí5
  , ISNULL(‹àŽí1,0) AS ‹àŽí1
  , ISNULL(’lŠ„ˆøÅ,0) AS ’lŠ„ˆøÅ
  , ISNULL(‘”„ãÅ”²,0) AS ‘”„ãÅ”²
  , ISNULL(ƒ”„ãÅ”²,0) AS ƒ”„ãÅ”²
  , ISNULL(‘”„ãÅž,0) AS ‘”„ãÅž
  , ISNULL(ƒ”„ãÅž,0) AS ƒ”„ãÅž
  , ISNULL(”„ãŽÀÑ,0) AS ”„ãŽÀÑ
  , ISNULL(•ªÍ‹àŠz,0) AS •ªÍ‹àŠz
  , ISNULL(ŠÛ‚ß‹æ•ª,0) AS ŠÛ‚ß‹æ•ª
  , ISNULL(“úŽŸ‹æ•ª,0) AS “úŽŸ‹æ•ª
  ,ISNULL(A_“ú•Ê”„ã—\ŽZF.[‹q”],0) AS ‹q”—\ŽZ
  ,ISNULL(A_“ú•Ê”„ã—\ŽZF.[‹àŠz],0) AS —\ŽZ
  ,ISNULL(A_“ú•Ê”„ã—\ŽZF.[’lˆø‹àŠz],0) AS ’lˆø‹àŠz—\ŽZ
      
      
FROM
M_“X•Ü
CROSS JOIN Z_”NŒŽ“ú
LEFT JOIN
  VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ
ON VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD
AND VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.“X•ÜCD = M_“X•Ü.“X•ÜCD
AND VA_‰c‹Æ“ú•ñ_”„ãŽÀÑ.”„ã“ú = Z_”NŒŽ“ú.”NŒŽ“ú

LEFT JOIN A_“ú•Ê”„ã—\ŽZF
ON M_“X•Ü.Šé‹ÆCD = A_“ú•Ê”„ã—\ŽZF.Šé‹ÆCD
AND M_“X•Ü.“X•ÜCD = A_“ú•Ê”„ã—\ŽZF.“X•ÜCD
AND Z_”NŒŽ“ú.”NŒŽ“ú = A_“ú•Ê”„ã—\ŽZF.”„ã“ú




GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

