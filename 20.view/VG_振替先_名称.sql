--*************************************************************
--****** オブジェクト : View [VG_振替先_名称]
--****** 更新履歴 　　: 2011/12/08 新規作成 By 酒匂
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_振替先_名称') and sysstat & 0xf = 2)
	drop view VG_振替先_名称
GO

CREATE VIEW VG_振替先_名称

AS

SELECT 
	G_振替F.企業CD,
	振替先店舗CD AS 店舗CD,
	振替元店舗CD,
	振替元部門CD,
	振替先店舗CD,
	振替先部門CD,
	科目CD,
	振替日,
	納品日,
	振替区分,
	G_振替F.企業食材CD,
	M_企業食材.企業食材名称,
	確定日時,
	伝票発行区分,
	発注日,
	発注数量,
	振替数量,
	振替金額,
	G_振替F.振替単価,
	G_振替F.更新日付

FROM 
	G_振替F

LEFT JOIN M_企業食材
	ON  G_振替F.企業CD = M_企業食材.企業CD 
	AND G_振替F.企業食材CD = M_企業食材.企業食材CD 


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO



 