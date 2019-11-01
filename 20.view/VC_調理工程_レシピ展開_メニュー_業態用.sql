if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VC_調理工程_レシピ展開_メニュー_業態用]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VC_調理工程_レシピ展開_メニュー_業態用]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VC_調理工程_レシピ展開_メニュー_業態用]
 *  備考        : 当日_ＸＸＸＸＸの項目はシステム日付で新旧判定したもの
 *  更新履歴    : Rev 17.1.7   No.16_059 レシピPJ(調理工程表) 新規作成 吉村
 ************************************************************************/

CREATE VIEW VC_調理工程_レシピ展開_メニュー_業態用

AS

SELECT
     [TMP_レシピ展開_メニュー].[企業CD] AS 企業CD
    ,[TMP_レシピ展開_メニュー].[業態CD] AS 業態CD
    ,[TMP_レシピ展開_メニュー].[店舗CD] AS 店舗CD
    ,[TMP_レシピ展開_メニュー].[メニューCD] AS メニューCD
    ,ISNULL([TMP_レシピ展開_メニュー].[階層番号], 0) AS 階層番号
    ,[TMP_レシピ展開_メニュー].[上位半製品CD1] AS 上位半製品CD1
    ,[TMP_レシピ展開_メニュー].[上位半製品CD2] AS 上位半製品CD2
    ,[TMP_レシピ展開_メニュー].[上位半製品CD3] AS 上位半製品CD3
    ,ISNULL([TMP_レシピ展開_メニュー].[上位ロス管理区分], 1) AS 上位ロス管理区分
    ,ISNULL([TMP_レシピ展開_メニュー].[上位配送部門設定区分], 0) AS 上位配送部門設定区分
    ,[TMP_レシピ展開_メニュー].[開始日] AS 開始日
    ,ISNULL([TMP_レシピ展開_メニュー].[終了日], '9999/99/99') AS 終了日
    ,[TMP_レシピ展開_メニュー].[企業食材CD] AS 企業食材CD
    ,ISNULL([TMP_レシピ展開_メニュー].[食材利用量], 0) AS 食材利用量
    ,ISNULL([TMP_レシピ展開_メニュー].[食材調理利用量], 0) AS 食材調理利用量
    ,ISNULL([TMP_レシピ展開_メニュー].[半製品区分], 0) AS 半製品区分
    ,ISNULL([TMP_レシピ展開_メニュー].[配送部門設定区分], 0) AS 配送部門設定区分
    ,ISNULL([TMP_レシピ展開_メニュー].[ロス管理区分], 1) AS ロス管理区分
    ,ISNULL([TMP_レシピ展開_メニュー].[出庫対象フラグ], 0) AS 出庫対象フラグ
    ,ISNULL([TMP_レシピ展開_メニュー].[OB反映対象フラグ], 0) AS OB反映対象フラグ
    ,ISNULL([TMP_レシピ展開_メニュー].[カロリー計算対象フラグ], 0) AS カロリー計算対象フラグ
    ,ISNULL([TMP_レシピ展開_メニュー].[自動生産入庫対象フラグ], 0) AS 自動生産入庫対象フラグ
    ,ISNULL([TMP_レシピ展開_メニュー].[自動生産出庫対象フラグ], 0) AS 自動生産出庫対象フラグ
    ,ISNULL([M_企業食材].[企業食材名称], '') AS 企業食材名称
    ,ISNULL([M_企業食材].[調理倍率], 1) AS 調理倍率
    ,ISNULL([M_企業食材].[廃棄率], 0) AS 食材廃棄率
    ,100 - ISNULL([M_企業食材].[廃棄率], 0) AS 食材歩留率
    ,ISNULL([M_企業食材].[自社管理項目], '') AS 自社管理項目
    ,ISNULL(調理単位.[単位名称], '') AS 食材調理単位
    ,ISNULL([TMP_レシピ展開_メニュー].[食材調理利用量] * [M_企業食材].[調理倍率], 0) AS 食材使用量
    ,ISNULL([M_企業食材].[新半製品開始日], '9999/99/99') AS 新半製品開始日
    ,ISNULL([M_企業食材].[半製品原価], 0) AS 旧半製品原価
    ,ISNULL([M_企業食材].[新半製品原価], 0) AS 新半製品原価
    ,ISNULL([M_企業食材].[新仕入先開始日], '9999/99/99') AS 新仕入先開始日
    ,ISNULL(企業業態食材.旧業者食材CD, '') AS 旧業者食材CD
    ,ISNULL(企業業態食材.新業者食材CD, '') AS 新業者食材CD
    ,ISNULL(企業業態食材.旧仕入先規格, '') AS 旧仕入先規格
    ,ISNULL(企業業態食材.新仕入先規格, '') AS 新仕入先規格
    ,ISNULL(企業業態食材.旧仕入先備考, '') AS 旧仕入先備考
    ,ISNULL(企業業態食材.新仕入先備考, '') AS 新仕入先備考
    ,ISNULL(企業業態食材.旧仕入先CD, 0) AS 旧仕入先CD
    ,ISNULL(企業業態食材.新仕入先CD, 0) AS 新仕入先CD
    ,ISNULL(旧仕入先.[仕入先略称], '') AS 旧仕入先名称
    ,ISNULL(新仕入先.[仕入先略称], '') AS 新仕入先名称
    ,ISNULL(企業業態食材.旧仕入先新単価開始日, '9999/99/99') AS 旧仕入先新単価開始日
    ,ISNULL(企業業態食材.旧仕入先旧売価, 0) AS 旧仕入先旧売価
    ,ISNULL(企業業態食材.旧仕入先新売価, 0) AS 旧仕入先新売価
    ,ISNULL(企業業態食材.新仕入先新単価開始日, '9999/99/99') AS 新仕入先新単価開始日
    ,ISNULL(企業業態食材.新仕入先旧売価, 0) AS 新仕入先旧売価
    ,ISNULL(企業業態食材.新仕入先新売価, 0) AS 新仕入先新売価
    ,ISNULL([M_企業食材].[新振替単価開始日], '9999/99/99') AS 新振替単価開始日
    ,ISNULL(CASE WHEN(CASE WHEN [M_企業食材].[配送区分] = 1 THEN 0 ELSE [M_企業食材].[配送部門CD] END) = 0
     THEN 1
     ELSE (CASE [M_企業食材].[振替単価適用区分] WHEN 0 THEN ((100 + [M_企業食材].[振替単価]) / 100) WHEN 1 THEN 1 WHEN 2 THEN 0 END)
     END, 0) AS 旧振替単価乗算係数
    ,ISNULL(CASE WHEN(CASE WHEN [M_企業食材].[配送区分] = 1 THEN 0 ELSE [M_企業食材].[配送部門CD] END) = 0
     THEN 0
     ELSE (CASE [M_企業食材].[振替単価適用区分] WHEN 0 THEN 0 WHEN 1 THEN [M_企業食材].[振替単価] WHEN 2 THEN [M_企業食材].[振替単価] END)
     END, 0) AS 旧振替単価加算係数
    ,ISNULL(CASE WHEN(CASE WHEN [M_企業食材].[配送区分] = 1 THEN 0 ELSE [M_企業食材].[配送部門CD] END) = 0
     THEN 1
     ELSE (CASE [M_企業食材].[新振替単価適用区分] WHEN 0 THEN ((100 + [M_企業食材].[新振替単価]) / 100) WHEN 1 THEN 1 WHEN 2 THEN 0 END)
     END, 0) AS 新振替単価乗算係数
    ,ISNULL(CASE WHEN(CASE WHEN [M_企業食材].[配送区分] = 1 THEN 0 ELSE [M_企業食材].[配送部門CD] END) = 0
     THEN 0
     ELSE (CASE [M_企業食材].[新振替単価適用区分] WHEN 0 THEN 0 WHEN 1 THEN [M_企業食材].[新振替単価] WHEN 2 THEN [M_企業食材].[新振替単価] END)
     END, 0) AS 新振替単価加算係数
    ,ISNULL(CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日]
     THEN 企業業態食材.新仕入先規格
     ELSE 企業業態食材.旧仕入先規格
     END, '') AS 当日_規格
    ,ISNULL(CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日]
     THEN 企業業態食材.新仕入先備考
     ELSE 企業業態食材.旧仕入先備考
     END, '') AS 当日_食材備考
    ,ISNULL(CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日]
     THEN 企業業態食材.新仕入先CD
     ELSE 企業業態食材.旧仕入先CD
     END, 0) AS 当日_仕入先CD
    ,ISNULL(CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日]
     THEN 新仕入先.[仕入先略称]
     ELSE 旧仕入先.[仕入先略称]
     END, '') AS 当日_仕入先名称
    ,ISNULL(CASE [TMP_レシピ展開_メニュー].[半製品区分]
     WHEN 0 THEN
     CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日]
     THEN CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= 企業業態食材.新仕入先新単価開始日 THEN 企業業態食材.新仕入先新売価 ELSE 企業業態食材.新仕入先旧売価 END
     ELSE CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= 企業業態食材.旧仕入先新単価開始日 THEN 企業業態食材.旧仕入先新売価 ELSE 企業業態食材.旧仕入先旧売価 END
     END
     WHEN 1 THEN
     CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新半製品開始日] THEN [M_企業食材].[新半製品原価] ELSE [M_企業食材].[半製品原価] END
     END,0) AS 当日_食材単価
    ,ISNULL([TMP_レシピ展開_メニュー].[食材調理利用量] * 100 * (CASE [TMP_レシピ展開_メニュー].[半製品区分]
     WHEN 0 THEN
     CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日]
     THEN CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= 企業業態食材.新仕入先新単価開始日 THEN 企業業態食材.新仕入先新売価 ELSE 企業業態食材.新仕入先旧売価 END
     ELSE CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= 企業業態食材.旧仕入先新単価開始日 THEN 企業業態食材.旧仕入先新売価 ELSE 企業業態食材.旧仕入先旧売価 END
     END
     WHEN 1 THEN
     CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新半製品開始日] THEN [M_企業食材].[新半製品原価] ELSE [M_企業食材].[半製品原価] END
     END) / NULLIF([M_企業食材].[調理倍率] * (100 - [M_企業食材].[廃棄率]), 0), 0) AS 当日_食材金額
FROM [TMP_レシピ展開_メニュー] WITH(NOLOCK)
LEFT JOIN
    [M_企業食材] WITH(NOLOCK)
 ON [M_企業食材].[企業CD] = [TMP_レシピ展開_メニュー].[企業CD]
AND [M_企業食材].[企業食材CD] = [TMP_レシピ展開_メニュー].[企業食材CD]
LEFT JOIN [M_単位]
 AS 調理単位 WITH(NOLOCK)
 ON 調理単位.[単位CD] = [M_企業食材].[調理単位CD]
LEFT JOIN (
    SELECT
         業態_企業食材.[企業CD]
        ,業態_企業食材.[業態CD]
        ,業態_企業食材.[企業食材CD]
        ,業態_企業食材.[廃棄率]
        ,旧業者企業食材.[業者食材CD] AS 旧業者食材CD
        ,新業者企業食材.[業者食材CD] AS 新業者食材CD
        ,旧業者企業食材.[規格] AS 旧仕入先規格
        ,新業者企業食材.[規格] AS 新仕入先規格
        ,旧業者企業食材.[備考] AS 旧仕入先備考
        ,新業者企業食材.[備考] AS 新仕入先備考
        ,旧業者企業食材.[業者CD] AS 旧仕入先CD
        ,新業者企業食材.[業者CD] AS 新仕入先CD
        ,旧業者企業食材.[新単価開始日] AS 旧仕入先新単価開始日
        ,CASE 旧業者企業食材.[店舗旧単価適用区分]
         WHEN 0 THEN ROUND(旧業者企業食材.[本部旧売価] * (1+旧業者企業食材.[店舗旧売価]/100)*100,0)/100
         WHEN 1 THEN 旧業者企業食材.[本部旧売価]+旧業者企業食材.[店舗旧売価]
         ELSE 旧業者企業食材.[店舗旧売価]
         END 旧仕入先旧売価
        ,CASE 旧業者企業食材.[店舗新単価適用区分]
         WHEN 0 THEN ROUND(旧業者企業食材.[本部新売価] * (1+旧業者企業食材.[店舗新売価]/100)*100,0)/100
         WHEN 1 THEN 旧業者企業食材.[本部新売価]+旧業者企業食材.[店舗新売価]
         ELSE 旧業者企業食材.[店舗新売価]
         END 旧仕入先新売価
        ,新業者企業食材.[新単価開始日] AS 新仕入先新単価開始日
        ,CASE 新業者企業食材.[店舗旧単価適用区分]
         WHEN 0 THEN ROUND(新業者企業食材.[本部旧売価] * (1+新業者企業食材.[店舗旧売価]/100)*100,0)/100
         WHEN 1 THEN 新業者企業食材.[本部旧売価]+新業者企業食材.[店舗旧売価]
         ELSE 新業者企業食材.[店舗旧売価]
         END 新仕入先旧売価
        ,CASE 新業者企業食材.[店舗新単価適用区分]
         WHEN 0 THEN ROUND(新業者企業食材.[本部新売価] * (1+新業者企業食材.[店舗新売価]/100)*100,0)/100
         WHEN 1 THEN 新業者企業食材.[本部新売価]+新業者企業食材.[店舗新売価]
         ELSE 新業者企業食材.[店舗新売価]
         END 新仕入先新売価
    FROM (
        SELECT
             [M_業態].[企業CD]
            ,[M_業態].[業態CD]
            ,[M_業態].[業態名称]
            ,[M_企業食材].[企業食材CD]
            ,[M_企業食材].[廃棄率]
            ,[M_企業食材].[旧食材ID]
            ,[M_企業食材].[新食材ID]
        FROM [M_業態] WITH(NOLOCK)
        INNER JOIN
             [M_企業食材] WITH(NOLOCK)
          ON [M_企業食材].[企業CD] = [M_業態].[企業CD]
        WHERE EXISTS (
            SELECT * FROM [M_業者企業食材] WITH(NOLOCK)
            WHERE [M_業者企業食材].[企業CD] = [M_業態].[企業CD]
              AND [M_業者企業食材].[企業食材CD] = [M_企業食材].[企業食材CD]
              AND [M_業者企業食材].[食材ID] = (CASE WHEN CONVERT(VARCHAR, GETDATE(), 111) >= [M_企業食材].[新仕入先開始日] THEN [M_企業食材].[新食材ID]  else [M_企業食材].[旧食材ID] END)
          )
        AND NOT EXISTS (
            SELECT * FROM [M_使用食材選択] AS 業態食材 WITH(NOLOCK)
            WHERE 業態食材.[企業CD] = [M_業態].[企業CD]
              AND 業態食材.[KeyCD] = [M_業態].[業態CD]
              AND 業態食材.[区分] = 0
              AND 業態食材.[企業食材CD] = [M_企業食材].[企業食材CD]
          )
        ) AS 業態_企業食材
    LEFT JOIN [M_業者企業食材]
      AS 旧業者企業食材 WITH(NOLOCK)
      ON 旧業者企業食材.食材ID = 業態_企業食材.旧食材ID
    LEFT JOIN [M_業者企業食材]
      AS 新業者企業食材 WITH(NOLOCK)
      ON ISNULL(業態_企業食材.新食材ID, 0) <> 0
     AND 新業者企業食材.食材ID = 業態_企業食材.新食材ID
    WHERE (旧業者企業食材.[業者CD] IS NOT NULL OR 新業者企業食材.[業者CD] IS NOT NULL)
) AS 企業業態食材
 ON 企業業態食材.[企業CD] = [TMP_レシピ展開_メニュー].[企業CD]
AND 企業業態食材.[業態CD] = [TMP_レシピ展開_メニュー].[業態CD]
AND 企業業態食材.[企業食材CD] = [TMP_レシピ展開_メニュー].[企業食材CD]
LEFT JOIN [M_仕入先]
 AS 旧仕入先 WITH(NOLOCK)
 ON 旧仕入先.[仕入先CD] = 企業業態食材.旧仕入先CD
LEFT JOIN [M_仕入先]
 AS 新仕入先 WITH(NOLOCK)
 ON 新仕入先.[仕入先CD] = 企業業態食材.新仕入先CD



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

