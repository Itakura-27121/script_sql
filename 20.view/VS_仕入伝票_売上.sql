--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [VS_Žd“ü“`•[_”„ã]
--****** XV—š—ð @@: 2011/08/12 Rev 11.8.12 V‹Kì¬ ‹´–{
--******              : Rev 17.9.5 y•ÛŽç‘Î‰žz(20170810 •Ô•i“`•[‰ÁŽZ’²¸)Žd“ü‹àŠz‚Ì•Ô•i“`•[‰ÁŽZ•s‹ï‡‘Î‰žihelp-1384j by “¡–{
--******              : Rev 21.1.18  No.223 ”„ãƒ‚ƒWƒ…[ƒ‹‚É‚¨‚¯‚éŽd“ü‰¿Ši•\Ž¦‚Ì‰üCis-1097j by —é–Ø
--******              : Rev 21.5.20  No.175 FC‹@”\‚Ì‹­‰»iFCƒU[‚ÆFCƒW[ŠÔƒf[ƒ^‚Ì‡ŽZ‚Æ‰{——Œ ŒÀÝ’è‚ðÝ‚¯‚éjis-1075j by —é–Ø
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

SELECT WK_“X•Ü.W–ñŠé‹ÆCD AS Šé‹ÆCD
     , WK_“X•Ü.W–ñ“X•ÜCD AS “X•ÜCD
     , S_Žd“ü“`•[HF.¸ŽZŽd“ü“ú AS ”„ã“ú
     , SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[‡Œv‹àŠz      ) AS “X•Ü“`•[‡Œv‹àŠz
     , SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz  ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz
     , SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz
     , SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[‡Œv‹àŠz          ) AS “`•[‡Œv‹àŠz
     , SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[ŠOÅ‘ÎÛ‹àŠz      ) AS “`•[ŠOÅ‘ÎÛ‹àŠz
     , SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[ŠOÅÁ”ïÅ‹àŠz    ) AS “`•[ŠOÅÁ”ïÅ‹àŠz
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[‡Œv‹àŠz) / A_“ú•Ê”„ãF.ƒ”„ã END AS Žd“ü—¦ƒ”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[‡Œv‹àŠz) / A_“ú•Ê”„ãF.‘”„ã END AS Žd“ü—¦‘”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[‡Œv‹àŠz) END AS Žd“ü—¦ƒ”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.ƒ”„ã END AS Žd“ü—¦ƒ”„_•ª•ê
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “`•[‡Œv‹àŠz) END AS Žd“ü—¦‘”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.‘”„ã END AS Žd“ü—¦‘”„_•ª•ê
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[‡Œv‹àŠz) / A_“ú•Ê”„ãF.ƒ”„ã END AS “X•ÜŽd“ü—¦ƒ”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[‡Œv‹àŠz) / A_“ú•Ê”„ãF.‘”„ã END AS “X•ÜŽd“ü—¦‘”„
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[‡Œv‹àŠz) END AS “X•ÜŽd“ü—¦ƒ”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.ƒ”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.ƒ”„ã END AS “X•ÜŽd“ü—¦ƒ”„_•ª•ê
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE SUM(CASE WHEN “`•[‹æ•ª=1 THEN -1 ELSE 1 END * “X•Ü“`•[‡Œv‹àŠz) END AS “X•ÜŽd“ü—¦‘”„_•ªŽq
     , CASE WHEN IsNull(A_“ú•Ê”„ãF.‘”„ã, 0) = 0 THEN 0 ELSE A_“ú•Ê”„ãF.‘”„ã END AS “X•ÜŽd“ü—¦‘”„_•ª•ê
  FROM (SELECT Šé‹ÆCD AS W–ñŠé‹ÆCD
             , “X•ÜCD AS W–ñ“X•ÜCD
             , Šé‹ÆCD AS ‡ŽZŠé‹ÆCD
             , “X•ÜCD AS ‡ŽZ“X•ÜCD
          FROM M_“X•Ü WITH(NOLOCK)
         UNION 
        SELECT W–ñŠé‹ÆCD
             , W–ñ“X•ÜCD
             , ‡ŽZŠé‹ÆCD
             , ‡ŽZ“X•ÜCD
          FROM MNT_Žd“ü“`•[_W–ñŽQÆ_‡ŽZÝ’è WITH(NOLOCK)
       ) WK_“X•Ü
 INNER JOIN
       S_Žd“ü“`•[HF WITH(NOLOCK)
    ON S_Žd“ü“`•[HF.Šé‹ÆCD = WK_“X•Ü.‡ŽZŠé‹ÆCD
   AND S_Žd“ü“`•[HF.“X•ÜCD = WK_“X•Ü.‡ŽZ“X•ÜCD
  LEFT JOIN
       A_“ú•Ê”„ãF WITH(NOLOCK)
    ON A_“ú•Ê”„ãF.Šé‹ÆCD = WK_“X•Ü.W–ñŠé‹ÆCD
   AND A_“ú•Ê”„ãF.“X•ÜCD = WK_“X•Ü.W–ñ“X•ÜCD
   AND A_“ú•Ê”„ãF.”„ã“ú = S_Žd“ü“`•[HF.¸ŽZŽd“ü“ú
 GROUP BY
       WK_“X•Ü.W–ñŠé‹ÆCD
     , WK_“X•Ü.W–ñ“X•ÜCD
     , S_Žd“ü“`•[HF.¸ŽZŽd“ü“ú
     , A_“ú•Ê”„ãF.ƒ”„ã
     , A_“ú•Ê”„ãF.‘”„ã

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO