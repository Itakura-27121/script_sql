--*************************************************************
--****** オブジェクト : ビュー [[VB_日別実働時間_月給]
--****** 更新履歴 　　: 2012/10/12 Rev 12.10.12 新規作成 高木
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_日別実働時間_月給]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_日別実働時間_月給]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE    VIEW VB_日別実働時間_月給

AS

SELECT VB_日別実働時間_月給加算.企業CD
     , VB_日別実働時間_月給加算.店舗CD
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
  FROM VB_日別実働時間_月給加算
  LEFT JOIN
       A_日別売上F
    ON VB_日別実働時間_月給加算.企業CD=A_日別売上F.企業CD 
   AND VB_日別実働時間_月給加算.店舗CD=A_日別売上F.店舗CD 
   AND VB_日別実働時間_月給加算.年月日=A_日別売上F.売上日 
  LEFT JOIN
       A_日別売上予算F
    ON VB_日別実働時間_月給加算.企業CD=A_日別売上予算F.企業CD 
   AND VB_日別実働時間_月給加算.店舗CD=A_日別売上予算F.店舗CD 
   AND VB_日別実働時間_月給加算.年月日=A_日別売上予算F.売上日 
 GROUP BY
       VB_日別実働時間_月給加算.企業CD,VB_日別実働時間_月給加算.店舗CD,年月日,A_日別売上F.純売上,A_日別売上F.総売上,A_日別売上予算F.金額

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

