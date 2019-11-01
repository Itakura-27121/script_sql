if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_営業日報_人時売上_予算]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VA_営業日報_人時売上_予算]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** オブジェクト   : ビュー [VA_営業日報_人時売上_予算]
--****** 更新履歴       : Rev 15.3.4 新規作成 by tamura
--**************************************************************


CREATE    VIEW [dbo].[VA_営業日報_人時売上_予算]

AS

SELECT M_店舗.企業CD
     , M_店舗.店舗CD
     , Z_年月日.年月日 AS 売上日
     , CASE WHEN 勤怠予定出力区分 = 0 THEN ISNULL(社員H,0) + ISNULL(PAH,0) ELSE ISNULL(労働時間,0) END AS 労働時間
     , ISNULL(A_日別売上予算F.[金額],0) AS 予算
     , E_人員配置F.人件費 AS 人件費_シフト
     
  FROM M_店舗
  CROSS JOIN Z_年月日 
  LEFT JOIN A_日別売上予算F
  ON M_店舗.企業CD=A_日別売上予算F.企業CD
  AND M_店舗.店舗CD=A_日別売上予算F.店舗CD
  AND Z_年月日.年月日=A_日別売上予算F.売上日
  LEFT JOIN
(
SELECT E_人員配置F.企業CD,E_人員配置F.店舗CD,年月日
,SUM(労働時間) AS 労働時間
,SUM(人件費) AS 人件費
,SUM(交通費) AS 交通費
FROM (
SELECT E_人員配置F.企業CD,E_人員配置F.店舗CD,年月日,SUM(労働時間) AS 労働時間

       ,(
 CASE WHEN VM_店舗別勤怠設定.金額計算端数 = 0 THEN ROUND(
CASE WHEN wk_月末人件費.月度終了日 IS NULL THEN SUM(ISNULL(E_人員配置F.人件費,0)) + ISNULL(wk_日割人件費.日割人件費,0)
 WHEN wk_月末人件費.月度終了日 IS NOT NULL THEN SUM(ISNULL(E_人員配置F.人件費,0)) + ISNULL(wk_月末人件費.月末人件費,0)
 END
  + 0.9,0,1)
  
WHEN VM_店舗別勤怠設定.金額計算端数 = 1 THEN ROUND(
CASE WHEN wk_月末人件費.月度終了日 IS NULL THEN SUM(ISNULL(E_人員配置F.人件費,0)) + ISNULL(wk_日割人件費.日割人件費,0)
 WHEN wk_月末人件費.月度終了日 IS NOT NULL THEN SUM(ISNULL(E_人員配置F.人件費,0)) + ISNULL(wk_月末人件費.月末人件費,0)
 END
,0,1)
  
WHEN VM_店舗別勤怠設定.金額計算端数 = 2 THEN ROUND(
CASE WHEN wk_月末人件費.月度終了日 IS NULL THEN SUM(ISNULL(E_人員配置F.人件費,0)) + ISNULL(wk_日割人件費.日割人件費,0)
 WHEN wk_月末人件費.月度終了日 IS NOT NULL THEN SUM(ISNULL(E_人員配置F.人件費,0)) + ISNULL(wk_月末人件費.月末人件費,0)
 END
,0)

END
       ) AS 人件費,SUM(E_人員配置F.交通費) AS 交通費 FROM E_人員配置F 

LEFT JOIN E_月給人件費F AS wk_月末人件費
  ON E_人員配置F.企業CD = wk_月末人件費.企業CD  
 AND E_人員配置F.社員CD = wk_月末人件費.社員CD  
 AND E_人員配置F.年月日 = wk_月末人件費.実績月末日 
 
LEFT JOIN E_月給人件費F AS wk_日割人件費
  ON E_人員配置F.企業CD = wk_日割人件費.企業CD 
 AND E_人員配置F.社員CD = wk_日割人件費.社員CD 
 AND E_人員配置F.年月日 >= wk_日割人件費.月度開始日 
 AND E_人員配置F.年月日 <= wk_日割人件費.月度終了日 
 
LEFT JOIN M_社員
 ON E_人員配置F.企業CD = M_社員.企業CD
AND E_人員配置F.社員CD = M_社員.社員CD

 LEFT JOIN VM_店舗別勤怠設定
 ON E_人員配置F.企業CD = VM_店舗別勤怠設定.企業CD
 AND CASE WHEN M_社員.新店舗開始日 <= E_人員配置F.年月日 THEN M_社員.新店舗CD ELSE M_社員.店舗CD END = VM_店舗別勤怠設定.店舗CD

      
       GROUP BY E_人員配置F.企業CD,E_人員配置F.店舗CD,年月日
       ,wk_日割人件費.日割人件費
       ,wk_月末人件費.月末人件費
	   ,wk_月末人件費.月度終了日
	   ,VM_店舗別勤怠設定.金額計算端数
) AS E_人員配置F

GROUP BY E_人員配置F.企業CD,E_人員配置F.店舗CD,年月日
) AS E_人員配置F
    ON E_人員配置F.企業CD=M_店舗.企業CD 
   AND E_人員配置F.店舗CD=M_店舗.店舗CD 
   AND E_人員配置F.年月日=Z_年月日.年月日 
  LEFT JOIN
       B_勤怠予定ﾃﾞｰﾀ
    ON B_勤怠予定ﾃﾞｰﾀ.企業CD=M_店舗.企業CD 
   AND B_勤怠予定ﾃﾞｰﾀ.店舗CD=M_店舗.店舗CD 
   AND B_勤怠予定ﾃﾞｰﾀ.年月日=Z_年月日.年月日
  LEFT JOIN
       M_企業修正
    ON M_企業修正.企業CD=M_店舗.企業CD 


GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

