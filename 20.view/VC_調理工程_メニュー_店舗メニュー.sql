if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VC_調理工程_メニュー_店舗メニュー]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VC_調理工程_メニュー_店舗メニュー]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VC_調理工程_メニュー_店舗メニュー]
 *  備考        : 新旧区分は、0:旧(共通)、2:新
 *  更新履歴    : Rev 17.1.7   No.16_059 レシピPJ(調理工程表) 新規作成 吉村
 ************************************************************************/

CREATE VIEW VC_調理工程_メニュー_店舗メニュー

AS

SELECT
     0 AS 新旧区分
    ,[M_店舗ﾒﾆｭｰ].[企業CD]
    ,[M_店舗ﾒﾆｭｰ].[店舗CD]
    ,[M_店舗ﾒﾆｭｰ].[ﾒﾆｭｰCD] AS メニューCD
    ,[M_店舗ﾒﾆｭｰ].[ﾒﾆｭｰ名称] AS メニュー名称
    ,ISNULL([M_店舗ﾒﾆｭｰ].[予約日],'0000/00/00') AS 開始日
    ,ISNULL(CASE
	 WHEN ISDATE([M_店舗ﾒﾆｭｰ].[新予約日]) = 1
     THEN CONVERT(VARCHAR, DATEADD(DAY, -1, [M_店舗ﾒﾆｭｰ].[新予約日]), 111)
     ELSE [M_店舗ﾒﾆｭｰ].[終了日]
     END,'9999/99/99') AS 終了日
    ,ISNULL([M_店舗ﾒﾆｭｰ].[売価], 0) AS 売価
    ,ISNULL([M_店舗ﾒﾆｭｰ].[原価], 0) AS 原価
    ,ISNULL([M_店舗ﾒﾆｭｰ].[原価] * 100 / NULLIF([M_店舗ﾒﾆｭｰ].[売価], 0), 0) AS 原価率
FROM [M_店舗ﾒﾆｭｰ] WITH(NOLOCK)

UNION ALL 

SELECT
     2 AS 新旧区分
    ,[M_店舗ﾒﾆｭｰ].[企業CD]
    ,[M_店舗ﾒﾆｭｰ].[店舗CD]
    ,[M_店舗ﾒﾆｭｰ].[ﾒﾆｭｰCD] AS メニューCD
    ,[M_店舗ﾒﾆｭｰ].[新ﾒﾆｭｰ名称] AS メニュー名称
    ,ISNULL([M_店舗ﾒﾆｭｰ].[新予約日],'0000/00/00') AS 開始日
    ,ISNULL([M_店舗ﾒﾆｭｰ].[終了日],'9999/99/99') AS 終了日
    ,ISNULL([M_店舗ﾒﾆｭｰ].[新売価], 0) AS 売価
    ,ISNULL([M_店舗ﾒﾆｭｰ].[新原価], 0) AS 原価
    ,ISNULL([M_店舗ﾒﾆｭｰ].[新原価] * 100 / NULLIF([M_店舗ﾒﾆｭｰ].[新売価], 0), 0) AS 原価率
FROM [M_店舗ﾒﾆｭｰ] WITH(NOLOCK)
WHERE ISDATE([M_店舗ﾒﾆｭｰ].[新予約日]) = 1



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

