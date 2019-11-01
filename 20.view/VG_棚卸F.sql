--*************************************************************
--****** オブジェクト : View [VG_棚卸F]
--****** 更新履歴     : 2009/07/16 Rev.9.7.16 新規作成 by M.Iiduka
--****** 更新履歴     : 2010/02/12 Rev.10.2.12 「地区CD,業態CD,大分類CD」追加 by M.Iiduka
--******
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_棚卸F') and sysstat & 0xf = 2)
	drop view VG_棚卸F
GO

CREATE VIEW VG_棚卸F

AS

SELECT 
	G_棚卸F.企業CD,
	M_店舗.地区CD,
	M_店舗.業態CD,
	G_棚卸F.店舗CD,
	G_棚卸F.部門CD,
	G_棚卸F.年月日,
	M_企業食材.大分類CD,
	G_棚卸F.企業食材CD,
	M_企業食材.企業食材名称,
	G_棚卸F.棚卸数,
	G_棚卸F.棚卸金額,
	G_棚卸F.棚卸単価,
	G_棚卸F.ﾕｰｻﾞID,
	G_棚卸F.更新日付
FROM G_棚卸F

LEFT JOIN M_企業食材
	ON  G_棚卸F.企業CD = M_企業食材.企業CD 
	AND G_棚卸F.企業食材CD = M_企業食材.企業食材CD 
	
LEFT JOIN M_店舗
	ON  G_棚卸F.企業CD = M_店舗.企業CD 
	AND G_棚卸F.店舗CD = M_店舗.店舗CD 
	
	
GO
