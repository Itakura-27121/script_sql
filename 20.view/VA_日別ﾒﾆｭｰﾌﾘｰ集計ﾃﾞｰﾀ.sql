if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_日別ﾒﾆｭｰﾌﾘｰ集計ﾃﾞｰﾀ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_日別ﾒﾆｭｰﾌﾘｰ集計ﾃﾞｰﾀ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_日別ﾒﾆｭｰﾌﾘｰ集計ﾃﾞｰﾀ]
 *  備考        : 
 *  更新履歴    : Rev 18.8.8  No.18_034  売上データダウンロード項目追加の件②(s-853) 新規作成 by 藤本
 ************************************************************************/

CREATE VIEW VA_日別ﾒﾆｭｰﾌﾘｰ集計ﾃﾞｰﾀ

AS

SELECT
	 [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[企業CD]
	,[M_企業].[企業名称] AS 企業名
	,[M_店舗].[業態CD]
	,[M_業態].[業態名称]
	,[M_店舗].[地区CD]
	,[M_地区].[地区名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[店舗CD] AS ASPIT店舗CD
	,CASE WHEN [M_店舗詳細].[自社管理店舗CD] = 0 THEN [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[店舗CD] ELSE [M_店舗詳細].[自社管理店舗CD] END 自社店舗CD
	,[M_店舗].[店舗名称] AS 店舗名
	,ISNULL([M_部門別売上設定].[部門CD], 0) AS 部門CD
	,ISNULL([M_部門].[部門名称], '') AS 部門名称
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[売上日]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰ部門CD]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰCD]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾌﾘｰ1集計CD]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾌﾘｰ2集計CD]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾌﾘｰ3集計CD]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰ部門名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰ名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾌﾘｰ1集計名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾌﾘｰ2集計名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾌﾘｰ3集計名称]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[数量]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[売価]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[原価]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[売価金額]
	,[A_日別ﾒﾆｭｰﾌﾘｰ集計F].[原価金額]
	,ISNULL([Z_年月日].[曜日区分],0) AS 曜日区分
	,ISNULL([Z_年月日].[休日区分],0) AS 休日区分
	,ISNULL([Z_年月日].[休日前区分],0) AS 休日前区分
 FROM [A_日別ﾒﾆｭｰﾌﾘｰ集計F] WITH(NOLOCK)
 INNER JOIN
		[M_企業] WITH(NOLOCK)
	 ON [M_企業].[企業CD] = [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[企業CD]
 INNER JOIN
		[M_店舗] WITH(NOLOCK)
	 ON [M_店舗].[企業CD] = [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[企業CD]
	AND [M_店舗].[店舗CD] = [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[店舗CD]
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
	AND [M_部門別売上設定].[ﾒﾆｭｰ部門CD] = [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[ﾒﾆｭｰ部門CD]
 LEFT JOIN
		[M_部門] WITH(NOLOCK)
	 ON [M_部門].[企業CD] = [M_店舗].[企業CD]
	AND [M_部門].[店舗CD] = [M_店舗].[店舗CD]
	AND [M_部門].[部門CD] = [M_部門別売上設定].[部門CD]
 LEFT JOIN
        [Z_年月日] WITH(NOLOCK)
     ON [Z_年月日].[年月日] = [A_日別ﾒﾆｭｰﾌﾘｰ集計F].[売上日]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
