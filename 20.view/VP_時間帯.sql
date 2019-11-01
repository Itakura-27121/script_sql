--*************************************************************
--****** オブジェクト : View [VP_時間帯]
--****** 更新履歴 　　: 2007/10/01 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VP_時間帯') and sysstat & 0xf = 2)
	drop view VP_時間帯
GO

CREATE VIEW VP_時間帯

AS


SELECT 
	M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	isNull(M_時間帯業態.出力順,   M_時間帯.出力順)   as 出力順,
	isNull(M_時間帯業態.開始時間, M_時間帯.開始時間) as 開始時間,
	isNull(M_時間帯業態.終了時間, M_時間帯.終了時間) as 終了時間,
	isNull(M_時間帯業態.開始分,   M_時間帯.開始分)   as 開始分,
	isNull(M_時間帯業態.終了分,	  M_時間帯.終了分)   as 終了分,
	isNull(M_時間帯業態.時間帯名称, M_時間帯.時間帯名称)   as 時間帯名称

FROM M_宅配ｼｽﾃﾑ管理

INNER JOIN M_時間帯
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_時間帯.企業CD

LEFT JOIN M_店舗 
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗.店舗CD

LEFT JOIN M_時間帯業態
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_時間帯業態.企業CD
	AND M_店舗.業態CD = M_時間帯業態.業態CD

group by M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	isNull(M_時間帯業態.出力順,   M_時間帯.出力順),
	isNull(M_時間帯業態.開始時間, M_時間帯.開始時間),
	isNull(M_時間帯業態.終了時間, M_時間帯.終了時間),
	isNull(M_時間帯業態.開始分,   M_時間帯.開始分),
	isNull(M_時間帯業態.終了分,	  M_時間帯.終了分),
	isNull(M_時間帯業態.時間帯名称, M_時間帯.時間帯名称) 
	
	

GO



