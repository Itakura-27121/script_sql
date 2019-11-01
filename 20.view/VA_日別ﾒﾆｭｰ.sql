--*************************************************************
--****** オブジェクト : ビュー [toho].[VA_日別ﾒﾆｭｰ]
--****** 更新履歴 　　: 2002/11/29 新規作成 yamamura.
--****** 更新履歴 　　: 2003/05/19 Rev 3.5.19 条件変更 yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_日別ﾒﾆｭｰ') and sysstat & 0xf = 2)
	drop view VA_日別ﾒﾆｭｰ
GO

CREATE VIEW VA_日別ﾒﾆｭｰ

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
	ROUND(CASE WHEN 数量=0 THEN 0 ELSE 売価金額 / 数量 END,0) AS 売価,
	原価,
	売価金額,
	原価金額,
	更新日付
FROM A_日別ﾒﾆｭｰF
WHERE 数量<>0 or 売価金額<>0

GO



