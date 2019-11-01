--**********************************************************************************************************
--****** オブジェクト : ビュー [VG_振替元]
--****** 更新履歴 　　: 2005/08/09 新規作成 Yamamura. (汎用CSVDL用)
--**********************************************************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VG_振替元]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VG_振替元]
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


CREATE  VIEW VG_振替元

AS

SELECT 
	企業CD,
	振替元店舗CD AS 店舗CD,
	振替元店舗CD,
	振替元部門CD,
	振替先店舗CD,
	振替先部門CD,
	科目CD,
	振替日,
	納品日,
	振替区分,
	企業食材CD,
	確定日時,
	伝票発行区分,
	発注日,
	発注数量,
	振替数量,
	振替金額,
	振替単価,
	更新日付

FROM 
	G_振替F


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

