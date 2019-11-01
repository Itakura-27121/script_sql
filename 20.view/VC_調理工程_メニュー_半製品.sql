if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VC_調理工程_メニュー_半製品]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VC_調理工程_メニュー_半製品]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VC_調理工程_メニュー_半製品]
 *  備考        : 新旧区分は、0:旧(共通)、2:新
 *  更新履歴    : Rev 17.1.7   No.16_059 レシピPJ(調理工程表) 新規作成 吉村
 ************************************************************************/

CREATE VIEW VC_調理工程_メニュー_半製品

AS

SELECT
     0 AS 新旧区分
    ,[M_企業食材].[企業CD]
    ,[M_企業食材].[企業食材CD]
    ,[M_企業食材].[企業食材CD] AS メニューCD
    ,[M_企業食材].[企業食材名称] AS メニュー名称
    ,ISNULL([M_企業食材].[半製品取扱開始日],'0000/00/00') AS 開始日
    ,ISNULL(CASE WHEN ISDATE([M_企業食材].[新半製品開始日]) = 1
     THEN CONVERT(VARCHAR, DATEADD(DAY, -1, [M_企業食材].[新半製品開始日]), 111)
     ELSE [M_企業食材].[半製品取扱終了日]
     END,'9999/99/99') AS 終了日
    ,NULL AS 売価
    ,[M_企業食材].[半製品原価] AS 原価
    ,NULL AS 原価率
FROM [M_企業食材] WITH(NOLOCK)

UNION ALL 

SELECT
     2 AS 新旧区分
    ,[M_企業食材].[企業CD]
    ,[M_企業食材].[企業食材CD]
    ,[M_企業食材].[企業食材CD] AS メニューCD
    ,[M_企業食材].[企業食材名称] AS メニュー名称
    ,ISNULL([M_企業食材].[新半製品開始日],'0000/00/00') AS 開始日
    ,ISNULL([M_企業食材].[半製品取扱終了日],'9999/99/99') AS 終了日
    ,NULL AS 売価
    ,[M_企業食材].[新半製品原価] AS 原価
    ,NULL AS 原価率
FROM [M_企業食材] WITH(NOLOCK)
WHERE ISDATE([M_企業食材].[新半製品開始日]) = 1



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

