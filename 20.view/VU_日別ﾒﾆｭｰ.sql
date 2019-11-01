--*************************************************************
--****** オブジェクト : ビュー [toho].[VU_日別ﾒﾆｭｰF]
--****** 更新履歴 　　: 2003/12/11 新規作成 yamamura.
--****** 更新履歴 　　: 2011/08/17 BK_日別ﾒﾆｭｰF → BK_A_日別ﾒﾆｭｰF yamamura.
--****** 更新履歴     : 2014/07/30 売価に誤ったマスタでの値が入っているケースがあるため、金額から逆算する by yamauchi
--****** 更新履歴     :            （原価は、原価金額が数量によって異なるケースがあるのでそのまま）
--****** 更新履歴     : Rev 14.8.27 計算結果の売価が7桁以上になる場合は「0」に置き換え　by 土井
--****** 更新履歴     : Rev 15.11.4 SELECT項目が同じ場合、集約されて1つのデータとなる不具合対応(UNION→UNION ALL) by tamura
--*************************************************************
if exists (select * from sysobjects where id = object_id('VU_日別ﾒﾆｭｰF') and sysstat & 0xf = 2)
	drop view VU_日別ﾒﾆｭｰF
GO

CREATE VIEW VU_日別ﾒﾆｭｰF

AS

SELECT 
	企業CD,
	店舗CD,
	売上日,
	ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
	ﾒﾆｭｰ部門CD,
	ﾒﾆｭｰCD,
	ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
	ﾒﾆｭｰ部門名称,
	ﾒﾆｭｰ名称,
	数量,
	CASE WHEN (ROUND(CASE WHEN 数量=0 THEN 0 ELSE 売価金額 / 数量 END,0)) < 1000000 THEN ROUND(CASE WHEN 数量=0 THEN 0 ELSE 売価金額 / 数量 END,0) ELSE 0 END AS 売価,
	原価,
	売価金額,
	原価金額
FROM A_日別ﾒﾆｭｰF

UNION ALL

SELECT 
	企業CD,
	店舗CD,
	売上日,
	ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
	ﾒﾆｭｰ部門CD,
	ﾒﾆｭｰCD,
	ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
	ﾒﾆｭｰ部門名称,
	ﾒﾆｭｰ名称,
	数量,
	CASE WHEN (ROUND(CASE WHEN 数量=0 THEN 0 ELSE 売価金額 / 数量 END,0)) < 1000000 THEN ROUND(CASE WHEN 数量=0 THEN 0 ELSE 売価金額 / 数量 END,0) ELSE 0 END AS 売価,
	原価,
	売価金額,
	原価金額
FROM BK_A_日別ﾒﾆｭｰF


GO



