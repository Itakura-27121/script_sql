--*************************************************************
--****** オブジェクト : View [VM_顧客分析個別設定]
--****** 更新履歴 　　: 2008/02/03 新規作成 By 山村
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_顧客分析個別設定') and sysstat & 0xf = 2)
	drop view VM_顧客分析個別設定
GO

CREATE VIEW VM_顧客分析個別設定

AS

SELECT
 
	 M_宅配ｼｽﾃﾑ管理.企業CD
	,M_宅配ｼｽﾃﾑ管理.店舗CD
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.設定番号 ELSE M_顧客分析個別設定.設定番号 END 設定番号
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.分析設定名称 ELSE M_顧客分析個別設定.分析設定名称 END 分析設定名称
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.R数値 ELSE M_顧客分析個別設定.R数値 END R数値
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.R区分 ELSE M_顧客分析個別設定.R区分 END R区分
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.F数値 ELSE M_顧客分析個別設定.F数値 END F数値
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.F区分 ELSE M_顧客分析個別設定.F区分 END F区分
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.M数値 ELSE M_顧客分析個別設定.M数値 END M数値
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.M区分 ELSE M_顧客分析個別設定.M区分 END M区分
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.ﾕｰｻﾞID ELSE M_顧客分析個別設定.ﾕｰｻﾞID END ﾕｰｻﾞID
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.更新日付 ELSE M_顧客分析個別設定.更新日付 END 更新日付
	
FROM M_宅配ｼｽﾃﾑ管理
LEFT JOIN M_顧客分析設定
  ON M_宅配ｼｽﾃﾑ管理.企業CD=M_顧客分析設定.企業CD
 AND  M_宅配ｼｽﾃﾑ管理.店舗CD=M_顧客分析設定.店舗CD
LEFT JOIN (SELECT M_顧客分析設定.* 
		   FROM M_顧客分析設定
		   INNER JOIN (SELECT 企業CD,MIN(店舗CD) 本部CD FROM M_店舗 WHERE 店舗区分=1 GROUP BY 企業CD) M_標準
		     ON M_顧客分析設定.企業CD=M_標準.企業CD
		    AND M_顧客分析設定.店舗CD=M_標準.本部CD) M_顧客分析標準設定
  ON M_宅配ｼｽﾃﾑ管理.企業CD=M_顧客分析標準設定.企業CD
LEFT JOIN M_顧客分析個別設定
  ON M_顧客分析設定.企業CD=M_顧客分析個別設定.企業CD
 AND M_顧客分析設定.店舗CD=M_顧客分析個別設定.店舗CD
LEFT JOIN M_顧客分析個別設定 M_顧客分析標準個別設定
  ON M_顧客分析標準設定.企業CD=M_顧客分析標準個別設定.企業CD
 AND M_顧客分析標準設定.店舗CD=M_顧客分析標準個別設定.店舗CD

WHERE     (CASE WHEN M_顧客分析設定.店舗CD IS NULL 
                            THEN M_顧客分析標準個別設定.設定番号 ELSE M_顧客分析個別設定.設定番号 END IS NOT NULL)


GROUP BY
	 M_宅配ｼｽﾃﾑ管理.企業CD
	,M_宅配ｼｽﾃﾑ管理.店舗CD
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.設定番号 ELSE M_顧客分析個別設定.設定番号 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.分析設定名称 ELSE M_顧客分析個別設定.分析設定名称 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.R数値 ELSE M_顧客分析個別設定.R数値 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.R区分 ELSE M_顧客分析個別設定.R区分 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.F数値 ELSE M_顧客分析個別設定.F数値 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.F区分 ELSE M_顧客分析個別設定.F区分 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.M数値 ELSE M_顧客分析個別設定.M数値 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.M区分 ELSE M_顧客分析個別設定.M区分 END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.ﾕｰｻﾞID ELSE M_顧客分析個別設定.ﾕｰｻﾞID END 
	,CASE WHEN M_顧客分析設定.店舗CD Is Null THEN M_顧客分析標準個別設定.更新日付 ELSE M_顧客分析個別設定.更新日付 END 

	
	
GO



