--*************************************************************
--****** オブジェクト : テーブル[WM_ｷｬﾝﾍﾟｰﾝ平均]
--****** 更新履歴     : Revision 7.11.7 新規作成 by 田村

--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_ﾒﾆｭｰ構成]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_ﾒﾆｭｰ構成]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE      VIEW [dbo].[VM_ﾒﾆｭｰ構成]

AS


SELECT	M_ﾒﾆｭｰ部門.企業CD,
		M_ﾒﾆｭｰ部門.業態CD,
		M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
		M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.構成区分 ELSE WM_設定CD.構成区分 END AS 構成区分 ,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.設定CD ELSE WM_設定CD.設定CD END AS 設定CD,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.設定名略称 ELSE WM_設定CD.設定名略称 END AS 設定名略称,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD.ｻﾌﾞﾒﾆｭｰ区分 END AS ｻﾌﾞﾒﾆｭｰ区分,
		
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.構成区分 ELSE WM_設定CD2.構成区分 END AS 構成区分2 ,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.設定CD ELSE WM_設定CD2.設定CD END AS 設定CD2,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.設定名略称 ELSE WM_設定CD2.設定名略称 END AS 設定名略称2,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD2.ｻﾌﾞﾒﾆｭｰ区分 END AS ｻﾌﾞﾒﾆｭｰ区分2
FROM		M_ﾒﾆｭｰ部門 

LEFT JOIN
		(SELECT * FROM M_ﾒﾆｭｰ構成 WHERE ﾒﾆｭｰ部門CD<>0 and 構成区分=1)WM_設定CD
		ON M_ﾒﾆｭｰ部門.企業CD=WM_設定CD.企業CD
		AND M_ﾒﾆｭｰ部門.業態CD=WM_設定CD.業態CD
		AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=WM_設定CD.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
		AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD=WM_設定CD.ﾒﾆｭｰ部門CD

LEFT JOIN	(SELECT * FROM M_ﾒﾆｭｰ構成 WHERE ﾒﾆｭｰ部門CD=0 and 構成区分=1)WM_設定CDN
		ON M_ﾒﾆｭｰ部門.企業CD=WM_設定CDN.企業CD
		AND M_ﾒﾆｭｰ部門.業態CD=WM_設定CDN.業態CD
		AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=WM_設定CDN.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
LEFT JOIN
		(SELECT * FROM M_ﾒﾆｭｰ構成 WHERE ﾒﾆｭｰ部門CD<>0 and 構成区分=2)WM_設定CD2
		ON M_ﾒﾆｭｰ部門.企業CD=WM_設定CD2.企業CD
		AND M_ﾒﾆｭｰ部門.業態CD=WM_設定CD2.業態CD
		AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=WM_設定CD2.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
		AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD=WM_設定CD2.ﾒﾆｭｰ部門CD

LEFT JOIN	(SELECT * FROM M_ﾒﾆｭｰ構成 WHERE ﾒﾆｭｰ部門CD=0 and 構成区分=2)WM_設定CDN2
		ON M_ﾒﾆｭｰ部門.企業CD=WM_設定CDN2.企業CD
		AND M_ﾒﾆｭｰ部門.業態CD=WM_設定CDN2.業態CD
		AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=WM_設定CDN2.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD

where ((CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD.ｻﾌﾞﾒﾆｭｰ区分 END=0 or CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD.ｻﾌﾞﾒﾆｭｰ区分 END is null)
and (CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD2.ｻﾌﾞﾒﾆｭｰ区分 END=0 or CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD2.ｻﾌﾞﾒﾆｭｰ区分 END is null)
)

GROUP BY 	M_ﾒﾆｭｰ部門.企業CD,
		M_ﾒﾆｭｰ部門.業態CD,
		M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
		M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.構成区分 ELSE WM_設定CD.構成区分 END ,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.設定CD ELSE WM_設定CD.設定CD END,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.設定名略称 ELSE WM_設定CD.設定名略称 END ,
		CASE WHEN WM_設定CD.企業CD IS NULL THEN WM_設定CDN.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD.ｻﾌﾞﾒﾆｭｰ区分 END,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.構成区分 ELSE WM_設定CD2.構成区分 END  ,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.設定CD ELSE WM_設定CD2.設定CD END,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.設定名略称 ELSE WM_設定CD2.設定名略称 END ,
		CASE WHEN WM_設定CD2.企業CD IS NULL THEN WM_設定CDN2.ｻﾌﾞﾒﾆｭｰ区分 ELSE WM_設定CD2.ｻﾌﾞﾒﾆｭｰ区分 END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

