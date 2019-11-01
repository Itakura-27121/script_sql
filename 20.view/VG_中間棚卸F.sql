--*************************************************************
--****** オブジェクト : View [VG_棚卸中間F]
--****** 更新履歴     : 2011/11/05 Rev.11.11.5　新規作成 by 土井
--******
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_中間棚卸F') and sysstat & 0xf = 2)
	drop view VG_中間棚卸F
GO

CREATE VIEW VG_中間棚卸F

AS

SELECT 
	G_中間棚卸F.企業CD,
	M_店舗.地区CD,
	M_店舗.業態CD,
	G_中間棚卸F.店舗CD,
	G_中間棚卸F.部門CD,
	G_中間棚卸F.年月日,
	M_企業食材.大分類CD,
	G_中間棚卸F.企業食材CD,
	M_企業食材.企業食材名称,
	G_中間棚卸F.棚卸数,
	G_中間棚卸F.棚卸金額,
	G_中間棚卸F.棚卸単価,
	G_中間棚卸F.変換倍率,
	G_中間棚卸F.単位CD,
	M_単位.単位名称,
	G_中間棚卸F.ﾕｰｻﾞID,
	G_中間棚卸F.更新日付
FROM G_中間棚卸F

LEFT JOIN M_企業食材
	ON  G_中間棚卸F.企業CD = M_企業食材.企業CD 
	AND G_中間棚卸F.企業食材CD = M_企業食材.企業食材CD 
	
LEFT JOIN M_店舗
	ON  G_中間棚卸F.企業CD = M_店舗.企業CD 
	AND G_中間棚卸F.店舗CD = M_店舗.店舗CD 
	
LEFT JOIN M_単位
	ON  G_中間棚卸F.単位CD = M_単位.単位CD 
	
GO
