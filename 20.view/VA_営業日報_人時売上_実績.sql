if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_営業日報_人時売上_実績]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VA_営業日報_人時売上_実績]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** オブジェクト   : ビュー [VA_営業日報_人時売上_実績]
--****** 更新履歴       : Rev 15.3.4 新規作成 by tamura
--**************************************************************


CREATE    VIEW [dbo].[VA_営業日報_人時売上_実績]

AS

SELECT M_店舗.企業CD
     , M_店舗.店舗CD
     , Z_年月日.年月日 AS 売上日
,(CASE 分析金額
     WHEN 0 THEN ISNULL(総売上,0) + ISNULL(消費税,0)
     WHEN 1 THEN ISNULL(総売上,0)
     WHEN 2 THEN ISNULL(純売上,0) + ISNULL(消費税,0)
     WHEN 3 THEN ISNULL(純売上,0)
     ELSE 0 END) AS 売上実績
     , SUM(VB_日別実働時間_月給加算.人数) AS 人数_実績
     , SUM(VB_日別実働時間_月給加算.実労働時間) AS 実労働時間_実績
     , SUM(VB_日別実働時間_月給加算.人件費) AS 人件費_実績
FROM 
M_店舗
CROSS JOIN Z_年月日
LEFT JOIN
  A_日別売上F
ON M_店舗.企業CD=A_日別売上F.企業CD 
AND M_店舗.店舗CD=A_日別売上F.店舗CD 
AND A_日別売上F.売上日=Z_年月日.年月日 
  LEFT JOIN
       VB_日別実働時間_月給加算
    ON VB_日別実働時間_月給加算.企業CD=M_店舗.企業CD 
   AND VB_日別実働時間_月給加算.店舗CD=M_店舗.店舗CD 
   AND VB_日別実働時間_月給加算.年月日=Z_年月日.年月日 
   
LEFT JOIN M_売上基本
ON M_店舗.企業CD = M_売上基本.企業CD
   
   
GROUP BY M_店舗.企業CD
     , M_店舗.店舗CD
     , Z_年月日.年月日
     , (CASE 分析金額
     WHEN 0 THEN ISNULL(総売上,0) + ISNULL(消費税,0)
     WHEN 1 THEN ISNULL(総売上,0)
     WHEN 2 THEN ISNULL(純売上,0) + ISNULL(消費税,0)
     WHEN 3 THEN ISNULL(純売上,0)
     ELSE 0 END)


GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

