--*************************************************************
--****** オブジェクト : ビュー [toho].[VA_月別時間別ﾒﾆｭｰ]
--****** 更新履歴 　　: 2003/09/01 Rev 3.9.1 yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_月別時間別ﾒﾆｭｰ') and sysstat & 0xf = 2)
	drop view VA_月別時間別ﾒﾆｭｰ
GO

CREATE VIEW VA_月別時間別ﾒﾆｭｰ

AS

SELECT 
	企業CD,
	店舗CD,
	売上年月,
	売上年度,
	売上時,
	売上分,
	ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
	ﾒﾆｭｰ部門CD,
	ﾒﾆｭｰCD,
	ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
	ﾒﾆｭｰ部門名称,
	ﾒﾆｭｰ名称,
	原価,
	ROUND(CASE WHEN O数量=0 THEN 0 ELSE O売価金額 / O数量 END,0) AS O売価,
	O数量,
	O売価金額,
	O原価金額,
	ROUND(CASE WHEN S数量=0 THEN 0 ELSE S売価金額 / S数量 END,0) AS S売価,
	S数量,
	S売価金額,
	S原価金額,
	売上件数,
	更新日付
FROM A_月別時間別ﾒﾆｭｰF
WHERE O数量<>0 or O売価金額<>0 or S数量<>0 or S売価金額<>0

GO



