if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_“ú•Ê‹q‘wÃÞ°À]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_“ú•Ê‹q‘wÃÞ°À]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*************************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VA_“ú•Ê‹q‘wÃÞ°À]
 *  ”õl        : ƒe[ƒuƒ‹[A_“ú•Ê‹q‘wF]‚ðƒƒCƒ“‚Æ‚µAƒ}ƒXƒ^î•ñ‚ð’Ç‰Á
 *  XV—š—ð    : Rev 17.3.21   No.16_083 TECPOS ‹q‘w•Ê”„ãWM‘Î‰ž V‹Kì¬ ]è
 *              : Rev 18.6.19   No.18_019  ”„ãƒf[ƒ^ƒ_ƒEƒ“ƒ[ƒh€–Ú’Ç‰Á‚ÌŒ(s-843) by “¡–{
 *************************************************************************************/

CREATE VIEW VA_“ú•Ê‹q‘wÃÞ°À

AS

SELECT
       [A_“ú•Ê‹q‘wF].[Šé‹ÆCD]
      ,[M_Šé‹Æ].[Šé‹Æ–¼Ì] AS Šé‹Æ–¼
      ,[M_“X•Ü].[‹Æ‘ÔCD]
      ,[M_‹Æ‘Ô].[‹Æ‘Ô–¼Ì]
      ,[M_“X•Ü].[’n‹æCD]
      ,[M_’n‹æ].[’n‹æ–¼Ì]
      ,[A_“ú•Ê‹q‘wF].[“X•ÜCD] AS ASPIT“X•ÜCD
      ,CASE WHEN [M_“X•ÜÚ×].[Ž©ŽÐŠÇ—“X•ÜCD] = 0 THEN [A_“ú•Ê‹q‘wF].[“X•ÜCD] ELSE [M_“X•ÜÚ×].[Ž©ŽÐŠÇ—“X•ÜCD] END AS Ž©ŽÐ“X•ÜCD
      ,[M_“X•Ü].[“X•Ü–¼Ì] AS “X•Ü–¼
      ,[A_“ú•Ê‹q‘wF].[”„ã“ú]
      ,[A_“ú•Ê‹q‘wF].[‹q‘wCD]
      ,CASE WHEN [M_‹q‘w].[‹q‘w–¼Ì] IS NULL THEN '' ELSE [M_‹q‘w].[‹q‘w–¼Ì] END AS ‹q‘w–¼Ì
      ,[A_“ú•Ê‹q‘wF].[‘g”]
      ,[A_“ú•Ê‹q‘wF].[‹q”]
      ,[A_“ú•Ê‹q‘wF].[‹àŠz]
      ,ISNULL([Z_”NŒŽ“ú].[—j“ú‹æ•ª],0) AS —j“ú‹æ•ª
      ,ISNULL([Z_”NŒŽ“ú].[‹x“ú‹æ•ª],0) AS ‹x“ú‹æ•ª
      ,ISNULL([Z_”NŒŽ“ú].[‹x“ú‘O‹æ•ª],0) AS ‹x“ú‘O‹æ•ª
 FROM
       [A_“ú•Ê‹q‘wF] WITH(NOLOCK)
 INNER JOIN
       [M_Šé‹Æ] WITH(NOLOCK)
    ON [M_Šé‹Æ].[Šé‹ÆCD] = [A_“ú•Ê‹q‘wF].[Šé‹ÆCD]
 INNER JOIN
       [M_“X•Ü] WITH(NOLOCK)
    ON [M_“X•Ü].[Šé‹ÆCD] = [A_“ú•Ê‹q‘wF].[Šé‹ÆCD]
   AND [M_“X•Ü].[“X•ÜCD] = [A_“ú•Ê‹q‘wF].[“X•ÜCD]
 INNER JOIN
       [M_‹Æ‘Ô] WITH(NOLOCK)
    ON [M_‹Æ‘Ô].[Šé‹ÆCD] = [M_“X•Ü].[Šé‹ÆCD]
   AND [M_‹Æ‘Ô].[‹Æ‘ÔCD] = [M_“X•Ü].[‹Æ‘ÔCD]
 INNER JOIN
       [M_’n‹æ] WITH(NOLOCK)
    ON [M_’n‹æ].[Šé‹ÆCD] = [M_“X•Ü].[Šé‹ÆCD]
   AND [M_’n‹æ].[’n‹æCD] = [M_“X•Ü].[’n‹æCD]
  LEFT JOIN
       [M_“X•ÜÚ×] WITH(NOLOCK)
    ON [M_“X•ÜÚ×].[Šé‹ÆCD] = [M_“X•Ü].[Šé‹ÆCD]
   AND [M_“X•ÜÚ×].[“X•ÜCD] = [M_“X•Ü].[“X•ÜCD]
  LEFT JOIN
       [M_‹q‘w] WITH(NOLOCK)
    ON [M_‹q‘w].[Šé‹ÆCD] = [A_“ú•Ê‹q‘wF].[Šé‹ÆCD]
   AND [M_‹q‘w].[‹q‘wCD] = [A_“ú•Ê‹q‘wF].[‹q‘wCD]
 LEFT JOIN
        [Z_”NŒŽ“ú] WITH(NOLOCK)
     ON [Z_”NŒŽ“ú].[”NŒŽ“ú] = [A_“ú•Ê‹q‘wF].[”„ã“ú]


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

