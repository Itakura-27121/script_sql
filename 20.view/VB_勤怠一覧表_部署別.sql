if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠一覧表_部署別]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_勤怠一覧表_部署別]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO





CREATE    VIEW VB_勤怠一覧表_部署別
AS

SELECT 
M_店舗.店舗名称,
日別実働F.企業CD, 
日別実働F.店舗CD,
日別実働F.年月日,
日別実働F.人数,
日別実働F.実労働時間,
日別実働F.人件費,
日別実働F.ﾎｰﾙ時間,
日別実働F.ﾎｰﾙ人件費,
日別実働F.ｷｯﾁﾝ時間,
日別実働F.ｷｯﾁﾝ人件費,
売上F.純売上 AS 売上,
売上F.客数 AS 客数, 
日別実働F.社員ﾎｰﾙ時間,
日別実働F.社員ﾎｰﾙ人件費,
日別実働F.社員ｷｯﾁﾝ時間,
日別実働F.社員ｷｯﾁﾝ人件費, 
日別実働F.PAﾎｰﾙ時間,
日別実働F.PAﾎｰﾙ人件費,
日別実働F.PAｷｯﾁﾝ時間,
日別実働F.PAｷｯﾁﾝ人件費
---del-sta 2001/11/09 by nishimura
---,売上合計F.純売上 AS 売上合計 
---del-end 2001/11/09 by nishimura
FROM M_店舗 RIGHT JOIN 
          (SELECT B_日別実働時間F.企業CD,
                        B_日別実働時間F.店舗CD,
                        B_日別実働時間F.年月日,
                        SUM(B_日別実働時間F.人数) AS 人数,
                        SUM(B_日別実働時間F.実労働時間) AS 実労働時間,
                        SUM(B_日別実働時間F.人件費) AS 人件費,
                        SUM(case M_部署.部署上位CD 
                                 when 0 then B_日別実働時間F.実労働時間 else 0 end) as ﾎｰﾙ時間,
                        SUM(case M_部署.部署上位CD 
                                 when 0 then B_日別実働時間F.人件費 else 0 end) as ﾎｰﾙ人件費,
                        SUM(case M_部署.部署上位CD 
                                 when 1 then B_日別実働時間F.実労働時間 else 0 end) as ｷｯﾁﾝ時間,
                        SUM(case M_部署.部署上位CD 
                                 when 1 then B_日別実働時間F.人件費 else 0 end) as ｷｯﾁﾝ人件費, 
                        SUM(case M_部署.部署上位CD 
                                 when 0 then B_日別実働時間F.社員実労H else 0 end) as 社員ﾎｰﾙ時間,
                        SUM(case M_部署.部署上位CD 
                                 when 0 then B_日別実働時間F.社員人件費 else 0 end) as 社員ﾎｰﾙ人件費,
                        SUM(case M_部署.部署上位CD 
                                 when 1 then B_日別実働時間F.社員実労H else 0 end) as 社員ｷｯﾁﾝ時間,
                        SUM(case M_部署.部署上位CD 
                                 when 1 then B_日別実働時間F.社員人件費 else 0 end) as 社員ｷｯﾁﾝ人件費, 
                        SUM(case M_部署.部署上位CD 
                                 when 0 then B_日別実働時間F.PA実労H else 0 end) as PAﾎｰﾙ時間,
                        SUM(case M_部署.部署上位CD 
                                 when 0 then B_日別実働時間F.PA人件費 else 0 end) as PAﾎｰﾙ人件費,
                        SUM(case M_部署.部署上位CD 
                                 when 1 then B_日別実働時間F.PA実労H else 0 end) as PAｷｯﾁﾝ時間,
                        SUM(case M_部署.部署上位CD 
                                 when 1 then B_日別実働時間F.PA人件費 else 0 end) as PAｷｯﾁﾝ人件費 
           FROM B_日別実働時間F INNER JOIN 
                                  M_部署 ON 
                  (B_日別実働時間F.企業CD = M_部署.企業CD) 
           AND (B_日別実働時間F.部署CD = M_部署.部署CD) 
           GROUP BY B_日別実働時間F.企業CD,
                            B_日別実働時間F.店舗CD,
                            B_日別実働時間F.年月日) AS 日別実働F ON 
       M_店舗.企業CD = 日別実働F.企業CD 
AND M_店舗.店舗CD = 日別実働F.店舗CD INNER JOIN 
(SELECT 店別実働F.企業CD,
              店別実働F.年月日,
              店別実働F.店舗CD,
              A_日別売上F.純売上,
              A_日別売上F.客数 
FROM A_日別売上F RIGHT JOIN 
         (SELECT B_日別実働時間F.企業CD,
                       B_日別実働時間F.店舗CD,
                       B_日別実働時間F.年月日 
          FROM B_日別実働時間F 
          GROUP BY B_日別実働時間F.企業CD,
                           B_日別実働時間F.店舗CD,
                           B_日別実働時間F.年月日 ) AS 店別実働F ON 
                 (店別実働F.年月日 = A_日別売上F.売上日) 
          AND (店別実働F.店舗CD = A_日別売上F.店舗CD) 
          AND (店別実働F.企業CD = A_日別売上F.企業CD)) AS 売上F ON 
       (売上F.企業CD = 日別実働F.企業CD) 
AND (売上F.店舗CD = 日別実働F.店舗CD) 

---ins-sta 2001/11/09 by nishimura
---AND (売上F.年月日 = 日別実働F.年月日) INNER JOIN 
AND (売上F.年月日 = 日別実働F.年月日)
---(SELECT 店別実働F.企業CD, 
---              店別実働F.店舗CD, 
---              SUM(A_日別売上F.純売上) AS 純売上 
---FROM A_日別売上F RIGHT JOIN 
---(SELECT B_日別実働時間F.企業CD, 
---              B_日別実働時間F.店舗CD, 
---              B_日別実働時間F.年月日 
---FROM B_日別実働時間F 
---GROUP BY B_日別実働時間F.企業CD,
---                B_日別実働時間F.店舗CD, 
---                B_日別実働時間F.年月日 ) AS 店別実働F ON 
---       (店別実働F.年月日 = A_日別売上F.売上日) 
---AND (店別実働F.店舗CD = A_日別売上F.店舗CD) 
---AND (店別実働F.企業CD = A_日別売上F.企業CD) 
---GROUP BY 店別実働F.企業CD, 店別実働F.店舗CD) AS 売上合計F ON 
---       (売上合計F.企業CD = 日別実働F.企業CD) 
---AND (売上合計F.店舗CD = 日別実働F.店舗CD) 
WHERE
(日別実働F.人数 <> 0)
OR (日別実働F.実労働時間 <> 0)
OR (日別実働F.人件費 <> 0)
OR (日別実働F.ﾎｰﾙ時間 <> 0)
OR (日別実働F.ﾎｰﾙ人件費 <> 0) 
OR (日別実働F.ｷｯﾁﾝ時間 <> 0)
OR (日別実働F.ｷｯﾁﾝ人件費 <> 0)
---ins-end 2001/11/09 by nishimura




GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

