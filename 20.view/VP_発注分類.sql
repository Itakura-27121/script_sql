--*************************************************************
--****** オブジェクト : View [VP_発注分類]
--****** 更新履歴 　　: 2007/10/01 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VP_発注分類') and sysstat & 0xf = 2)
	drop view VP_発注分類
GO

CREATE VIEW VP_発注分類

AS

SELECT 
	M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	M_発注分類.発注分類CD,
	M_発注分類.発注分類名称,
	'1' AS 使用区分,
	M_発注分類.ﾕｰｻﾞID,
	M_発注分類.更新日付

FROM M_宅配ｼｽﾃﾑ管理

INNER JOIN M_発注分類
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_発注分類.企業CD
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_発注分類.店舗CD

UNION

SELECT 
	M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	10000 + M_業態発注分類.発注分類CD AS 発注分類CD,
	M_業態発注分類.発注分類名称,
	'1' AS 使用区分,
	M_業態発注分類.ﾕｰｻﾞID,
	M_業態発注分類.更新日付

FROM M_宅配ｼｽﾃﾑ管理

LEFT JOIN M_店舗 
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗.店舗CD

INNER JOIN M_業態発注分類
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_業態発注分類.企業CD
	AND M_店舗.業態CD = M_業態発注分類.業態CD

GO



