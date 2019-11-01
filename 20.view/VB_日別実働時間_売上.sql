--*************************************************************
--****** オブジェクト : ビュー [VB_日別実働時間_売上]
--****** 更新履歴 　　: 2011/08/12 Rev 11.8.12 新規作成 橋本
--****** 更新履歴 　　: 2012/09/05 Rev 12.9.5  「人件費率予算」「人時売上純売」「人時売上総売」追加 西野
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_日別実働時間_売上]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_日別実働時間_売上]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW VB_日別実働時間_売上

AS

SELECT B_日別実働時間F.企業CD
     , B_日別実働時間F.店舗CD
     , 年月日 AS 売上日
     , SUM(人数) AS 人数
     , SUM(実労働時間) AS 実労働時間
     , SUM(応援時間IN) AS 応援時間IN
     , SUM(応援時間OUT) AS 応援時間OUT
     , SUM(人件費) AS 人件費
     , SUM(社員実労H) AS 社員実労H
     , SUM(PA実労H) AS PA実労H
     , SUM(社員人件費) AS 社員人件費
     , SUM(PA人件費) AS PA人件費
     , CASE WHEN A_日別売上F.純売上 IS NULL OR A_日別売上F.純売上 = 0 THEN 0 ELSE SUM(人件費) / A_日別売上F.純売上 END AS 人件費率純売
     , CASE WHEN A_日別売上F.総売上 IS NULL OR A_日別売上F.総売上 = 0 THEN 0 ELSE SUM(人件費) / A_日別売上F.総売上 END AS 人件費率総売
     , CASE WHEN A_日別売上F.純売上 IS NULL OR A_日別売上F.純売上 = 0 THEN 0 ELSE SUM(人件費) END AS 人件費率純売_分子
     , CASE WHEN A_日別売上F.純売上 IS NULL OR A_日別売上F.純売上 = 0 THEN 0 ELSE A_日別売上F.純売上 END AS 人件費率純売_分母
     , CASE WHEN A_日別売上F.総売上 IS NULL OR A_日別売上F.総売上 = 0 THEN 0 ELSE SUM(人件費) END AS 人件費率総売_分子
     , CASE WHEN A_日別売上F.総売上 IS NULL OR A_日別売上F.総売上 = 0 THEN 0 ELSE A_日別売上F.総売上 END AS 人件費率総売_分母
     , CASE WHEN A_日別売上予算F.金額 IS NULL OR A_日別売上予算F.金額 = 0 THEN 0 ELSE SUM(人件費) / A_日別売上予算F.金額 END AS 人件費率予算
     , CASE WHEN SUM(実労働時間) = 0 THEN 0 ELSE A_日別売上F.純売上 / SUM(実労働時間) END AS 人時売上純売
     , CASE WHEN SUM(実労働時間) = 0 THEN 0 ELSE A_日別売上F.総売上 / SUM(実労働時間) END AS 人時売上総売
  FROM B_日別実働時間F
  LEFT JOIN
       A_日別売上F
    ON B_日別実働時間F.企業CD=A_日別売上F.企業CD 
   AND B_日別実働時間F.店舗CD=A_日別売上F.店舗CD 
   AND B_日別実働時間F.年月日=A_日別売上F.売上日 
  LEFT JOIN
       A_日別売上予算F
    ON B_日別実働時間F.企業CD=A_日別売上予算F.企業CD 
   AND B_日別実働時間F.店舗CD=A_日別売上予算F.店舗CD 
   AND B_日別実働時間F.年月日=A_日別売上予算F.売上日 
 GROUP BY
       B_日別実働時間F.企業CD,B_日別実働時間F.店舗CD,年月日,A_日別売上F.純売上,A_日別売上F.総売上,A_日別売上予算F.金額
 
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO