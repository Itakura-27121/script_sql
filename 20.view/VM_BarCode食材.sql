--*************************************************************
--****** オブジェクト : View [VM_BarCode食材]
--****** 更新履歴 　　: 2008/04/30 新規作成 By 山村
--****** 備考	　　　：バーコード印刷用
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_BarCode食材]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_BarCode食材]
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


CREATE  VIEW VM_BarCode食材

AS

SELECT 
	VM_企業店舗食材.企業CD,
	VM_企業店舗食材.店舗CD,
 	VM_企業店舗食材.企業食材CD,
 	VM_企業店舗食材.企業食材名称

FROM 
	VM_企業店舗食材 

WHERE	(VM_企業店舗食材.新仕入先開始日>=LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10)
		AND VM_企業店舗食材.取扱終了日>=LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10))
	OR (VM_企業店舗食材.新仕入先開始日<LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10)
		AND VM_企業店舗食材.新取扱終了日>=LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10))

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

