--*************************************************************
--****** オブジェクト : ビュー [VS_分類別仕入実績一覧]
--****** 更新履歴 　　: Rev.1.0.0 2002/03/07 新規作成 J.Y
--*************************************************************

if exists (select * from sysobjects where id = object_id('VS_分類別仕入実績一覧') and sysstat & 0xf = 2)
	drop view VS_分類別仕入実績一覧
GO

CREATE VIEW VS_分類別仕入実績一覧 

AS

SELECT 
	SESSIONID,
	作成日時,
	地区CD,
	店舗CD,
	SUM(合計金額) AS 店舗合計金額
FROM WS_分類別仕入実績一覧 
GROUP BY 
	SESSIONID,
	作成日時,
	地区CD,
	店舗CD
UNION ALL
SELECT 
	SESSIONID,
	作成日時,
	地区CD,
	9999 AS 店舗CD,
	SUM(合計金額) AS 店舗合計金額
FROM WS_分類別仕入実績一覧 
GROUP BY 
	SESSIONID,
	作成日時,
	地区CD,
	店舗CD
UNION ALL
SELECT 
	SESSIONID,
	作成日時,
	9999 AS 地区CD,
	9999 AS 店舗CD,
	SUM(合計金額) AS 店舗合計金額
FROM WS_分類別仕入実績一覧 
GROUP BY 
	SESSIONID,
	作成日時,
	地区CD,
	店舗CD