--*************************************************************
--****** オブジェクト : View [VM_BarCode従業員]
--****** 更新履歴 　　: 2008/04/30 新規作成 By 山村
--****** 備考	　　　：バーコード印刷用
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_BarCode従業員]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_BarCode従業員]
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


CREATE  VIEW VM_BarCode従業員

AS

SELECT 
	M_社員.企業CD,
	M_社員.社員CD,
 	M_社員.氏名,
 	M_社員.ｶﾅ氏名,
	M_社員.入社年月日,
	M_社員.退社年月日,
	M_社員.新店舗開始日,
	M_社員.店舗CD,
	M_社員.部署CD,
	M_社員.新店舗CD,
	M_社員.新部署CD

FROM 
	M_社員 

WHERE	M_社員.退社年月日>=LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

