if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VC_調理工程_レシピ食材_直接入力分]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VC_調理工程_レシピ食材_直接入力分]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VC_調理工程_レシピ食材_直接入力分]
 *  備考        : テーブル[M_ﾚｼﾋﾟ食材_直接入力用]をラップしたもの
 *              : その他の殆どの項目は、食材調理単位を除きNULL
 *  更新履歴    : Rev 17.1.7   No.16_059 レシピPJ(調理工程表) 新規作成 吉村
 ************************************************************************/

CREATE VIEW VC_調理工程_レシピ食材_直接入力分

AS

SELECT
     直接入力用_共通.[企業CD]
    ,直接入力用_共通.[業態CD]
    ,直接入力用_共通.[店舗CD]
    ,直接入力用_共通.[ﾒﾆｭｰ区分]
    ,直接入力用_共通.[ﾒﾆｭｰCD]
    ,0 AS [新旧区分]
    ,直接入力用_共通.[ﾚｼﾋﾟ区分]
    ,直接入力用_共通.[ｻﾌﾞﾒﾆｭｰCD]
    ,直接入力用_共通.[食材名称]
    ,直接入力用_共通.[使用数量]
    ,直接入力用_共通.[ﾚｼﾋﾟ登録数]
    ,直接入力用_共通.[ﾚｼﾋﾟ登録数使用数量]
    ,直接入力用_共通.[調理単位CD]
    ,CONVERT(varchar, '') AS 企業食材CD
    ,直接入力用_共通.[食材名称] AS 企業食材名称
    ,CONVERT(varchar, '') AS 仕入先名称
    ,直接入力用_共通.[使用数量] AS 食材使用量
    ,ISNULL(調理単位.[単位名称], '') AS 食材調理単位
    ,CONVERT(money, 0) AS 食材単価
    ,CONVERT(numeric, 0) AS 食材金額
    ,CONVERT(money, 0) AS 食材廃棄率
    ,CONVERT(money, 100) AS 食材歩留率
    ,CONVERT(varchar, '') AS 規格
    ,CONVERT(varchar, '') AS 自社管理項目
    ,CONVERT(varchar, '') AS 食材備考
FROM [M_ﾚｼﾋﾟ食材_直接入力用] AS 直接入力用_共通 WITH(NOLOCK)
LEFT JOIN [M_単位]
 AS 調理単位 WITH(NOLOCK)
 ON 調理単位.[単位CD] = 直接入力用_共通.[調理単位CD]
WHERE 直接入力用_共通.[新旧区分] = 0

UNION ALL 

SELECT
     直接入力用_新.[企業CD]
    ,直接入力用_新.[業態CD]
    ,直接入力用_新.[店舗CD]
    ,直接入力用_新.[ﾒﾆｭｰ区分]
    ,直接入力用_新.[ﾒﾆｭｰCD]
    ,2 AS [新旧区分]
    ,直接入力用_新.[ﾚｼﾋﾟ区分]
    ,直接入力用_新.[ｻﾌﾞﾒﾆｭｰCD]
    ,直接入力用_新.[食材名称]
    ,直接入力用_新.[使用数量]
    ,直接入力用_新.[ﾚｼﾋﾟ登録数]
    ,直接入力用_新.[ﾚｼﾋﾟ登録数使用数量]
    ,直接入力用_新.[調理単位CD]
    ,CONVERT(varchar, '') AS 企業食材CD
    ,直接入力用_新.[食材名称] AS 企業食材名称
    ,CONVERT(varchar, '') AS 仕入先名称
    ,直接入力用_新.[使用数量] AS 食材使用量
    ,ISNULL(調理単位.[単位名称], '') AS 食材調理単位
    ,CONVERT(money, 0) AS 食材単価
    ,CONVERT(numeric, 0) AS 食材金額
    ,CONVERT(money, 0) AS 食材廃棄率
    ,CONVERT(money, 100) AS 食材歩留率
    ,CONVERT(varchar, '') AS 規格
    ,CONVERT(varchar, '') AS 自社管理項目
    ,CONVERT(varchar, '') AS 食材備考
FROM [M_ﾚｼﾋﾟ食材_直接入力用] AS 直接入力用_新 WITH(NOLOCK)
LEFT JOIN [M_単位]
 AS 調理単位 WITH(NOLOCK)
 ON 調理単位.[単位CD] = 直接入力用_新.[調理単位CD]
WHERE 直接入力用_新.[新旧区分] = 2

UNION ALL 

SELECT
     直接入力用_共通.[企業CD]
    ,直接入力用_共通.[業態CD]
    ,直接入力用_共通.[店舗CD]
    ,直接入力用_共通.[ﾒﾆｭｰ区分]
    ,直接入力用_共通.[ﾒﾆｭｰCD]
    ,2 AS [新旧区分]
    ,直接入力用_共通.[ﾚｼﾋﾟ区分]
    ,直接入力用_共通.[ｻﾌﾞﾒﾆｭｰCD]
    ,直接入力用_共通.[食材名称]
    ,直接入力用_共通.[使用数量]
    ,直接入力用_共通.[ﾚｼﾋﾟ登録数]
    ,直接入力用_共通.[ﾚｼﾋﾟ登録数使用数量]
    ,直接入力用_共通.[調理単位CD]
    ,CONVERT(varchar, '') AS 企業食材CD
    ,直接入力用_共通.[食材名称] AS 企業食材名称
    ,CONVERT(varchar, '') AS 仕入先名称
    ,直接入力用_共通.[使用数量] AS 食材使用量
    ,ISNULL(調理単位.[単位名称], '') AS 食材調理単位
    ,CONVERT(money, 0) AS 食材単価
    ,CONVERT(numeric, 0) AS 食材金額
    ,CONVERT(money, 0) AS 食材廃棄率
    ,CONVERT(money, 100) AS 食材歩留率
    ,CONVERT(varchar, '') AS 規格
    ,CONVERT(varchar, '') AS 自社管理項目
    ,CONVERT(varchar, '') AS 食材備考
FROM [M_ﾚｼﾋﾟ食材_直接入力用] AS 直接入力用_共通 WITH(NOLOCK)
LEFT JOIN [M_単位]
 AS 調理単位 WITH(NOLOCK)
 ON 調理単位.[単位CD] = 直接入力用_共通.[調理単位CD]
WHERE 直接入力用_共通.[新旧区分] = 0
 AND NOT EXISTS 
    (SELECT * FROM [M_ﾚｼﾋﾟ食材_直接入力用] AS 直接入力用_新 WITH(NOLOCK)
     WHERE 直接入力用_新.[新旧区分] = 2
     AND 直接入力用_新.[企業CD] = 直接入力用_共通.[企業CD]
     AND 直接入力用_新.[業態CD] = 直接入力用_共通.[業態CD]
     AND 直接入力用_新.[店舗CD] = 直接入力用_共通.[店舗CD]
     AND 直接入力用_新.[ﾒﾆｭｰ区分] = 直接入力用_共通.[ﾒﾆｭｰ区分]
     AND 直接入力用_新.[ﾒﾆｭｰCD] = 直接入力用_共通.[ﾒﾆｭｰCD]
    )
 AND NOT EXISTS 
    (SELECT * FROM [M_店舗ﾚｼﾋﾟ] AS 店舗レシピ_新 WITH(NOLOCK)
     WHERE 店舗レシピ_新.[新旧区分] = 2
     AND 店舗レシピ_新.[企業CD] = 直接入力用_共通.[企業CD]
     AND 店舗レシピ_新.[店舗CD] = 直接入力用_共通.[店舗CD]
     AND 店舗レシピ_新.[ﾒﾆｭｰ区分] = 直接入力用_共通.[ﾒﾆｭｰ区分]
     AND 店舗レシピ_新.[ﾒﾆｭｰCD] = 直接入力用_共通.[ﾒﾆｭｰCD]
    )
 AND NOT EXISTS 
    (SELECT * FROM [M_ﾚｼﾋﾟ] AS 業態レシピ_新 WITH(NOLOCK)
     WHERE 業態レシピ_新.[新旧区分] = 2
     AND 業態レシピ_新.[企業CD] = 直接入力用_共通.[企業CD]
     AND 業態レシピ_新.[業態CD] = 直接入力用_共通.[業態CD]
     AND 業態レシピ_新.[ﾒﾆｭｰ区分] = 直接入力用_共通.[ﾒﾆｭｰ区分]
     AND 業態レシピ_新.[ﾒﾆｭｰCD] = 直接入力用_共通.[ﾒﾆｭｰCD]
	 AND 直接入力用_共通.[店舗CD] = 0
    )



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

