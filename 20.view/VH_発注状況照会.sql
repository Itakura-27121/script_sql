if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VH_発注状況照会]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VH_発注状況照会]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  VIEW VH_発注状況照会

AS

SELECT 

	M_企業.企業CD,
	M_地区.地区CD, 
	M_地区.地区名称, 
	M_店舗.店舗CD, 
	M_店舗.店舗名称, 
	M_店舗.店舗区分

FROM
	
	 (M_企業 

	LEFT JOIN M_地区 ON
	M_企業.企業CD = M_地区.企業CD)
 
	LEFT JOIN M_店舗 ON 
	(M_地区.企業CD = M_店舗.企業CD) AND
	(M_地区.地区CD = M_店舗.地区CD)


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO