--*************************************************************
--****** オブジェクト : ビュー [VE_人員配置]
--****** 更新履歴 　　: 2012/09/05 Rev 12.9.5 新規作成 西野
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VE_人員配置]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VE_人員配置]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW VE_人員配置

AS

SELECT	
        ｼﾌﾄTBL.企業CD AS 企業CD
      , ｼﾌﾄTBL.店舗CD AS 店舗CD
      , ｼﾌﾄTBL.年月日 AS 年月日
      , ｼﾌﾄ人件費
      , CASE WHEN A_日別売上予算F.金額 IS NULL OR A_日別売上予算F.金額 = 0 THEN 0 ELSE ｼﾌﾄ人件費 / A_日別売上予算F.金額 END AS ｼﾌﾄ人件費率予算
      , CASE WHEN A_日別売上F.純売上 IS NULL OR A_日別売上F.純売上 = 0 THEN 0 ELSE ｼﾌﾄ人件費 / A_日別売上F.純売上 END AS ｼﾌﾄ人件費率純売
      , CASE WHEN A_日別売上F.総売上 IS NULL OR A_日別売上F.総売上 = 0 THEN 0 ELSE ｼﾌﾄ人件費 / A_日別売上F.総売上 END AS ｼﾌﾄ人件費率総売    
      , ｼﾌﾄ時間 AS 労働時間予定
     , CASE WHEN ｼﾌﾄ時間 = 0 THEN 0 ELSE 勤怠時間 / ｼﾌﾄ時間 * 100 END AS 労働時間予定比	
FROM

	(SELECT 企業CD
		  , 店舗CD
		  , 年月日 
		  , SUM( CASE WHEN 給与区分 = 0 
					  THEN CASE WHEN 合計労働時間 = 0 THEN 人件費 ELSE 人件費 * ｼﾌﾄ時間 / 合計労働時間 END 
					  ELSE 人件費
				 END ) AS ｼﾌﾄ人件費				 
		  , SUM(ｼﾌﾄ時間) AS ｼﾌﾄ時間 
		   FROM ( SELECT E_人員配置F.企業CD 
					   , E_人員配置F.店舗CD 
					   , E_人員配置F.社員CD 
					   , E_人員配置F.年月日 
					   , M_社員.給与区分 
					   , CASE WHEN wk_月末人件費.月度終了日 IS NULL THEN SUM(E_人員配置F.人件費) + ISNULL(wk_日割人件費.日割人件費,0)           
							  WHEN wk_月末人件費.月度終了日 IS NOT NULL THEN SUM(E_人員配置F.人件費) + ISNULL(wk_月末人件費.月末人件費,0) 
						 END AS 人件費
					   , SUM(E_人員配置F.労働時間) AS ｼﾌﾄ時間 
					   , WK_合計ｼﾌﾄ.合計労働時間 
					--E_人員配置F
					FROM E_人員配置F 
	                --月末人件費
					LEFT JOIN E_月給人件費F AS wk_月末人件費 
					  ON E_人員配置F.企業CD = wk_月末人件費.企業CD  
					 AND E_人員配置F.社員CD = wk_月末人件費.社員CD  
					 AND E_人員配置F.年月日 = wk_月末人件費.実績月末日 
	                --日割人件費
					LEFT JOIN E_月給人件費F AS wk_日割人件費 
					  ON E_人員配置F.企業CD = wk_日割人件費.企業CD 
					 AND E_人員配置F.社員CD = wk_日割人件費.社員CD 
					 AND E_人員配置F.年月日 >= wk_日割人件費.月度開始日 
					 AND E_人員配置F.年月日 <= wk_日割人件費.月度終了日 
	                --M_社員
					LEFT JOIN M_社員 
					  ON E_人員配置F.企業CD = M_社員.企業CD 
					 AND E_人員配置F.社員CD = M_社員.社員CD 
	                --VM_勤怠基本勤務区分設定
					--LEFT JOIN VM_勤怠基本勤務区分設定 
					--  ON M_社員.企業CD = VM_勤怠基本勤務区分設定.企業CD 
					-- AND CASE WHEN E_人員配置F.年月日 >= M_社員.新店舗開始日 THEN M_社員.新店舗CD ELSE M_社員.店舗CD END = VM_勤怠基本勤務区分設定.店舗CD 
					-- AND E_人員配置F.勤務区分 = VM_勤怠基本勤務区分設定.区分 
	                --社員・年月日ごとの合計労働時間
					LEFT JOIN (SELECT 企業CD,社員CD,年月日,SUM(労働時間) AS 合計労働時間 
								 FROM E_人員配置F 
								GROUP BY 企業CD,社員CD,年月日) AS WK_合計ｼﾌﾄ 
					  ON E_人員配置F.企業CD = WK_合計ｼﾌﾄ.企業CD 
					 AND E_人員配置F.社員CD = WK_合計ｼﾌﾄ.社員CD 
					 AND E_人員配置F.年月日 = WK_合計ｼﾌﾄ.年月日 
				   --WHERE VM_勤怠基本勤務区分設定.種別 = 0 
				   GROUP BY E_人員配置F.企業CD 
						  , E_人員配置F.店舗CD 
						  , E_人員配置F.社員CD 
						  , E_人員配置F.年月日 
						  , M_社員.給与区分 
						  , wk_日割人件費.日割人件費 
						  , wk_月末人件費.月末人件費 
						  , wk_月末人件費.月度終了日 
						  , WK_合計ｼﾌﾄ.合計労働時間 
				) WK_E_人員配置F 
	GROUP BY 企業CD 
		   , 店舗CD 
		   , 年月日
	)ｼﾌﾄTBL

LEFT JOIN
	(SELECT 企業CD
		  , 店舗CD
		  , 年月日
          ,SUM(実労働時間) AS 勤怠時間
	      FROM B_日別実働時間F
	GROUP BY 企業CD 
		   , 店舗CD 
		   , 年月日
	)勤怠TBL
ON  ｼﾌﾄTBL.企業CD = 勤怠TBL.企業CD
AND ｼﾌﾄTBL.店舗CD = 勤怠TBL.店舗CD
AND ｼﾌﾄTBL.年月日 = 勤怠TBL.年月日

LEFT JOIN
   A_日別売上F
ON  ｼﾌﾄTBL.企業CD=A_日別売上F.企業CD 
AND ｼﾌﾄTBL.店舗CD=A_日別売上F.店舗CD 
AND ｼﾌﾄTBL.年月日=A_日別売上F.売上日
 
LEFT JOIN
   A_日別売上予算F
ON  ｼﾌﾄTBL.企業CD=A_日別売上予算F.企業CD 
AND ｼﾌﾄTBL.店舗CD=A_日別売上予算F.店舗CD 
AND ｼﾌﾄTBL.年月日=A_日別売上予算F.売上日 


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO