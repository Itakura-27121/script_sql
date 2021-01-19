--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [VS_Žd“ü“`•[_”„ã]
--****** XV—š—ð @@: 2011/08/12 Rev 11.8.12 V‹Kì¬ ‹´–{
--******              : Rev 17.9.5 y•ÛŽç‘Î‰žz(20170810 •Ô•i“`•[‰ÁŽZ’²¸)Žd“ü‹àŠz‚Ì•Ô•i“`•[‰ÁŽZ•s‹ï‡‘Î‰žihelp-1384j by “¡–{
--******              : Rev 21.1.18  No.223 ”„ãƒ‚ƒWƒ…[ƒ‹‚É‚¨‚¯‚éŽd“ü‰¿Ši•\Ž¦‚Ì‰üCis-1097j by —é–Ø
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_Žd“ü“`•[_”„ã]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VS_Žd“ü“`•[_”„ã]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW VS_Žd“ü“`•[_”„ã

AS

SELECT S_Žd“ü“`•[HF.Šé‹ÆCD
     , S_Žd“ü“`•[HF.“X•ÜCD,¸ŽZŽd“ü“ú AS ”„ã“ú
     , SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[‡Œv‹àŠz else “X•Ü“`•[‡Œv‹àŠz end) AS “X•Ü“`•[‡Œv‹àŠz
     , SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz else “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz end) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz
     , SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz else “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz end) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz
     , SUM(case when “`•[‹æ•ª=1 then -“`•[‡Œv‹àŠz else “`•[‡Œv‹àŠz end) AS “`•[‡Œv‹àŠz
     , SUM(case when “`•[‹æ•ª=1 then -“`•[ŠOÅ‘ÎÛ‹àŠz else “`•[ŠOÅ‘ÎÛ‹àŠz end) AS “`•[ŠOÅ‘ÎÛ‹àŠz
     , SUM(case when “`•[‹æ•ª=1 then -“`•[ŠOÅÁ”ïÅ‹àŠz else “`•[ŠOÅÁ”ïÅ‹àŠz end) AS “`•[ŠOÅÁ”ïÅ‹àŠz
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“`•[‡Œv‹àŠz else “`•[‡Œv‹àŠz end) / A_“ú•Ê”„ãF.ƒ”„ã END AS Žd“ü—¦ƒ”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“`•[‡Œv‹àŠz else “`•[‡Œv‹àŠz end) / A_“ú•Ê”„ãF.‘”„ã END AS Žd“ü—¦‘”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“`•[‡Œv‹àŠz else “`•[‡Œv‹àŠz end) END AS Žd“ü—¦ƒ”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.ƒ”„ã END AS Žd“ü—¦ƒ”„_•ª•ê
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“`•[‡Œv‹àŠz else “`•[‡Œv‹àŠz end) END AS Žd“ü—¦‘”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.‘”„ã END AS Žd“ü—¦‘”„_•ª•ê
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[‡Œv‹àŠz else “X•Ü“`•[‡Œv‹àŠz end) / A_“ú•Ê”„ãF.ƒ”„ã END AS “X•ÜŽd“ü—¦ƒ”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[‡Œv‹àŠz else “X•Ü“`•[‡Œv‹àŠz end) / A_“ú•Ê”„ãF.‘”„ã END AS “X•ÜŽd“ü—¦‘”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[‡Œv‹àŠz else “X•Ü“`•[‡Œv‹àŠz end) END AS “X•ÜŽd“ü—¦ƒ”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.ƒ”„ã END AS “X•ÜŽd“ü—¦ƒ”„_•ª•ê
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(case when “`•[‹æ•ª=1 then -“X•Ü“`•[‡Œv‹àŠz else “X•Ü“`•[‡Œv‹àŠz end) END AS “X•ÜŽd“ü—¦‘”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.‘”„ã END AS “X•ÜŽd“ü—¦‘”„_•ª•ê
  FROM S_Žd“ü“`•[HF
  LEFT JOIN
       A_“ú•Ê”„ãF
    ON S_Žd“ü“`•[HF.Šé‹ÆCD=A_“ú•Ê”„ãF.Šé‹ÆCD 
   AND S_Žd“ü“`•[HF.“X•ÜCD=A_“ú•Ê”„ãF.“X•ÜCD 
   AND S_Žd“ü“`•[HF.¸ŽZŽd“ü“ú=A_“ú•Ê”„ãF.”„ã“ú 
 GROUP BY
       S_Žd“ü“`•[HF.Šé‹ÆCD,S_Žd“ü“`•[HF.“X•ÜCD,¸ŽZŽd“ü“ú,A_“ú•Ê”„ãF.ƒ”„ã,A_“ú•Ê”„ãF.‘”„ã
 
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO