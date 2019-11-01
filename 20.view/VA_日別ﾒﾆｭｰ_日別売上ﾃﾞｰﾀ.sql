if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ]
 *  備考        : [VA_日別ﾒﾆｭｰﾃﾞｰﾀ]に[A_日別売上F]を追加
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *				: Rev 18.3.7 【保守対応】 過去分参照のため、BKテーブルを追加 by 末永
 *              : Rev 18.6.19  No.18_019  売上データダウンロード項目追加の件(s-843) by 藤本
 *              : Rev 19.9.9   No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 白水
 ************************************************************************/

CREATE VIEW VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ

AS

SELECT
     [A_日別ﾒﾆｭｰF].[企業CD]
    ,[M_企業].[企業名称] AS 企業名
    ,[M_店舗].[業態CD]
    ,[M_業態].[業態名称]
    ,[M_店舗].[地区CD]
    ,[M_地区].[地区名称]
    ,[A_日別ﾒﾆｭｰF].[店舗CD] AS ASPIT店舗CD
    ,CASE WHEN [M_店舗詳細].[自社管理店舗CD] = 0 THEN [A_日別ﾒﾆｭｰF].[店舗CD] ELSE [M_店舗詳細].[自社管理店舗CD] END 自社店舗CD
    ,[M_店舗].[店舗名称] AS 店舗名
    ,ISNULL([M_部門別売上設定].[部門CD], 0) AS 部門CD
    ,ISNULL([M_部門].[部門名称], '') AS 部門名称
    ,[A_日別ﾒﾆｭｰF].[売上日]
    ,[A_日別ﾒﾆｭｰF].[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
    ,[A_日別ﾒﾆｭｰF].[ﾒﾆｭｰ部門CD]
    ,[A_日別ﾒﾆｭｰF].[ﾒﾆｭｰCD]
    ,[A_日別ﾒﾆｭｰF].[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]
    ,[A_日別ﾒﾆｭｰF].[ﾒﾆｭｰ部門名称]
    ,[A_日別ﾒﾆｭｰF].[ﾒﾆｭｰ名称]
    ,[A_日別ﾒﾆｭｰF].[数量]
    ,[A_日別ﾒﾆｭｰF].[売価]
    ,[A_日別ﾒﾆｭｰF].[原価]
    ,[A_日別ﾒﾆｭｰF].[売価金額]
    ,[A_日別ﾒﾆｭｰF].[原価金額]
    ,ISNULL([A_日別売上F].[総売上], 0) AS 総売上
    ,ISNULL([A_日別売上F].[割引件数], 0) AS 割引件数
    ,ISNULL([A_日別売上F].[割引金額], 0) AS 割引金額
    ,ISNULL([A_日別売上F].[値引件数], 0) AS 値引件数
    ,ISNULL([A_日別売上F].[値引金額], 0) AS 値引金額
    ,ISNULL([A_日別売上F].[販促券件数], 0) AS 販促券件数
    ,ISNULL([A_日別売上F].[販促券金額], 0) AS 販促券金額
    ,ISNULL([A_日別売上F].[ｻｰﾋﾞｽ料], 0) AS ｻｰﾋﾞｽ料
    ,ISNULL([A_日別売上F].[純売上], 0) AS 純売上
    ,ISNULL([A_日別売上F].[外税対象売上], 0) AS 外税対象売上
    ,ISNULL([A_日別売上F].[外税対象売上_標準税率分], 0) AS 外税対象売上_標準税率分
    ,ISNULL([A_日別売上F].[外税対象売上_軽減税率分], 0) AS 外税対象売上_軽減税率分
    ,ISNULL([A_日別売上F].[内税対象売上], 0) AS 内税対象売上
    ,ISNULL([A_日別売上F].[内税対象売上_標準税率分], 0) AS 内税対象売上_標準税率分
    ,ISNULL([A_日別売上F].[内税対象売上_軽減税率分], 0) AS 内税対象売上_軽減税率分
    ,ISNULL([A_日別売上F].[非課税対象売上], 0) AS 非課税対象売上
    ,ISNULL([A_日別売上F].[消費税], 0) AS 消費税
    ,ISNULL([A_日別売上F].[消費税_標準税率分], 0) AS 消費税_標準税率分
    ,ISNULL([A_日別売上F].[消費税_軽減税率分], 0) AS 消費税_軽減税率分
    ,ISNULL([A_日別売上F].[内税消費税], 0) AS 内税消費税
    ,ISNULL([A_日別売上F].[内税消費税_標準税率分], 0) AS 内税消費税_標準税率分
    ,ISNULL([A_日別売上F].[内税消費税_軽減税率分], 0) AS 内税消費税_軽減税率分
    ,ISNULL([A_日別売上F].[組数], 0) AS 組数
    ,ISNULL([A_日別売上F].[客数], 0) AS 客数
    ,ISNULL([A_日別売上F].[値割引税], 0) AS 値割引税
    ,ISNULL([Z_年月日].[曜日区分],0) AS 曜日区分
    ,ISNULL([Z_年月日].[休日区分],0) AS 休日区分
    ,ISNULL([Z_年月日].[休日前区分],0) AS 休日前区分
 FROM
		(SELECT 
			[企業CD]
			,[店舗CD]
			,[売上日]
			,[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
			,[ﾒﾆｭｰ部門CD]
			,[ﾒﾆｭｰCD]
			,[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]
			,[ﾒﾆｭｰ部門名称]
			,[ﾒﾆｭｰ名称]
			,[数量]
			,[売価]
			,[原価]
			,[売価金額]
			,[原価金額]
		 FROM[A_日別ﾒﾆｭｰF] WITH(NOLOCK)
		 UNION ALL
		 SELECT 
			[企業CD]
			,[店舗CD]
			,[売上日]
			,[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
			,[ﾒﾆｭｰ部門CD]
			,[ﾒﾆｭｰCD]
			,[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]
			,[ﾒﾆｭｰ部門名称]
			,[ﾒﾆｭｰ名称]
			,[数量]
			,[売価]
			,[原価]
			,[売価金額]
			,[原価金額]			
		 FROM[BK_A_日別ﾒﾆｭｰF] WITH(NOLOCK)
		 ) A_日別ﾒﾆｭｰF
 INNER JOIN
        [M_企業] WITH(NOLOCK)
     ON [M_企業].[企業CD] = [A_日別ﾒﾆｭｰF].[企業CD]
 INNER JOIN
        [M_店舗] WITH(NOLOCK)
     ON [M_店舗].[企業CD] = [A_日別ﾒﾆｭｰF].[企業CD]
    AND [M_店舗].[店舗CD] = [A_日別ﾒﾆｭｰF].[店舗CD]
 INNER JOIN
        [M_業態] WITH(NOLOCK)
     ON [M_業態].[企業CD] = [M_店舗].[企業CD]
    AND [M_業態].[業態CD] = [M_店舗].[業態CD]
 INNER JOIN
        [M_地区] WITH(NOLOCK)
     ON [M_地区].[企業CD] = [M_店舗].[企業CD]
    AND [M_地区].[地区CD] = [M_店舗].[地区CD]
 LEFT JOIN
        [M_店舗詳細] WITH(NOLOCK)
     ON [M_店舗詳細].[企業CD] = [M_店舗].[企業CD]
    AND [M_店舗詳細].[店舗CD] = [M_店舗].[店舗CD]
 LEFT JOIN
        [M_部門別売上設定] WITH(NOLOCK)
     ON [M_部門別売上設定].[企業CD] = [M_店舗].[企業CD]
    AND [M_部門別売上設定].[業態CD] = [M_店舗].[業態CD]
    AND [M_部門別売上設定].[ﾒﾆｭｰ部門CD] = [A_日別ﾒﾆｭｰF].[ﾒﾆｭｰ部門CD]
 LEFT JOIN
        [M_部門] WITH(NOLOCK)
     ON [M_部門].[企業CD] = [M_店舗].[企業CD]
    AND [M_部門].[店舗CD] = [M_店舗].[店舗CD]
    AND [M_部門].[部門CD] = [M_部門別売上設定].[部門CD]
 LEFT JOIN
        [A_日別売上F] WITH(NOLOCK)
     ON [A_日別売上F].[企業CD] = [A_日別ﾒﾆｭｰF].[企業CD]
    AND [A_日別売上F].[店舗CD] = [A_日別ﾒﾆｭｰF].[店舗CD]
    AND [A_日別売上F].[売上日] = [A_日別ﾒﾆｭｰF].[売上日]
 LEFT JOIN
        [Z_年月日] WITH(NOLOCK)
     ON [Z_年月日].[年月日] = [A_日別ﾒﾆｭｰF].[売上日]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

