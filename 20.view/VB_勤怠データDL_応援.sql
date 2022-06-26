if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_応援]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_応援]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_応援]
 *  備考        : VTB_給与連携DL_応援の勤怠DB版
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : Rev 22.6.23 V2A9-396 勤怠データダウンロードの祝日区分に「祝前日」を追加(help-8020 )  by 川上 
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_応援
    
    AS
    
    SELECT
         [B_応援実績F].[企業CD]
        ,[M_企業].[企業名称]
        ,[M_社員].[表示用社員CD] AS 社員CD
        ,ISNULL([M_社員].[氏名], '') AS 氏名
        ,[M_社員].[社員区分] AS 社員区分
        ,CASE [M_社員].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
        ,ISNULL([M_社員].[入社年月日], '') AS 入社年月日
        ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
        ,[B_応援実績F].[年月日]
        ,((DATEPART(w, CAST([B_応援実績F].[年月日] AS DATETIME)) - 1) % 7) AS 曜日区分
        ,LEFT(DATENAME(w, CAST([B_応援実績F].[年月日] AS DATETIME)), 1) AS 曜日
        ,CASE WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_応援実績F].[年月日]) THEN 1 
              ELSE CASE WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE CONVERT(VARCHAR,dateadd(day,-1,[M_祝祭日].[年月日]),111) = [B_応援実績F].[年月日]) THEN 2 
              ELSE 0 END END AS 祝日区分
        ,[B_応援実績F].[店舗CD]
        ,ISNULL([M_店舗].[店舗名称], '') AS 店舗名称
        ,[B_応援実績F].[部署CD]
        ,ISNULL([M_部署].[部署名称], '') AS 部署名称
        ,[B_応援実績F].[打刻応援開始時間]
        ,[B_応援実績F].[打刻応援終了時間]
        ,[B_応援実績F].[応援開始時間]
        ,[B_応援実績F].[応援終了時間]
        ,[B_応援実績F].[実労働時間]
        ,[B_応援実績F].[単価1時間]
        ,[B_応援実績F].[単価2時間]
        ,[B_応援実績F].[単価3時間]
        ,[B_応援実績F].[単価4時間]
        ,[B_応援実績F].[残業時間]
        ,[B_応援実績F].[人件費]
        ,[B_応援実績F].[更新日付]
        ,[B_応援実績F].[ｶｳﾝﾄ1]
        ,[B_応援実績F].[ｶｳﾝﾄ2]
        ,[B_応援実績F].[ｶｳﾝﾄ3]
        ,[B_応援実績F].[ｶｳﾝﾄ4]
        ,[B_応援実績F].[ｶｳﾝﾄ5]
        ,[B_応援実績F].[ｶｳﾝﾄ金額1]
        ,[B_応援実績F].[ｶｳﾝﾄ金額2]
        ,[B_応援実績F].[ｶｳﾝﾄ金額3]
        ,[B_応援実績F].[ｶｳﾝﾄ金額4]
        ,[B_応援実績F].[ｶｳﾝﾄ金額5]
        ,CASE [B_応援実績F].[交通費支払元] WHEN 1 THEN [B_応援実績F].[応援交通費] ELSE 0 END AS 応援先交通費
        ,CASE [B_応援実績F].[交通費支払元] WHEN 0 THEN [B_応援実績F].[応援交通費] ELSE 0 END AS 応援元交通費
        ,ISNULL(応援元店舗.[店舗CD], 0) AS 応援元店舗CD
        ,ISNULL(応援元店舗.[店舗名称], '') AS 応援元店舗名称
        ,ISNULL(所属店舗.[店舗CD], 0) AS 所属店舗CD
        ,ISNULL(所属店舗.[店舗名称], '') AS 所属店舗名称
        ,ISNULL(所属店舗.[地区CD], 0) AS 地区CD
        ,ISNULL([M_地区].[地区名称], '') AS 地区名称
        ,ISNULL(所属店舗.[業態CD], 0) AS 業態CD
        ,ISNULL([M_業態].[業態名称], '') AS 業態名称
        ,ISNULL(所属部署.[部署CD], 0) AS 所属部署CD
        ,ISNULL(所属部署.[部署名称], '') AS 所属部署名称
        ,[M_社員].[給与区分]
        ,CASE [M_社員].[給与区分] WHEN 0 THEN '月給' WHEN 1 THEN '日給' WHEN 2 THEN '時給' ELSE '' END AS 給与区分名
        ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
        ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
        ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
        ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
        ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
        ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
    FROM [B_応援実績F] WITH(NOLOCK)
    LEFT JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = [B_応援実績F].[企業CD]
    LEFT JOIN [M_社員] WITH(NOLOCK)
      ON [M_社員].[企業CD] = [B_応援実績F].[企業CD]
     AND [M_社員].[社員CD] = [B_応援実績F].[社員CD]
    LEFT JOIN [M_店舗] WITH(NOLOCK)
      ON [M_店舗].[企業CD] = [B_応援実績F].[企業CD]
     AND [M_店舗].[店舗CD] = [B_応援実績F].[店舗CD]
    LEFT JOIN [M_部署] WITH(NOLOCK)
      ON [M_部署].[企業CD] = [B_応援実績F].[企業CD]
     AND [M_部署].[部署CD] = [B_応援実績F].[部署CD]
    LEFT JOIN [M_店舗]
      AS 応援元店舗 WITH(NOLOCK)
      ON 応援元店舗.[企業CD] = [B_応援実績F].[企業CD]
     AND 応援元店舗.[店舗CD] = (SELECT [店舗CD] FROM [B_勤怠実績F] WHERE [B_勤怠実績F].[企業CD] = [B_応援実績F].[企業CD] AND [B_勤怠実績F].[社員CD] = [B_応援実績F].[社員CD] AND [B_勤怠実績F].[年月日] = [B_応援実績F].[年月日])
    LEFT JOIN [M_店舗]
      AS 所属店舗 WITH(NOLOCK)
      ON 所属店舗.[企業CD] = [M_社員].[企業CD]
     AND 所属店舗.[店舗CD] = CASE WHEN [B_応援実績F].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
    LEFT JOIN [M_部署]
      AS 所属部署 WITH(NOLOCK)
      ON 所属部署.[企業CD] = [M_社員].[企業CD]
     AND 所属部署.[部署CD] = CASE WHEN [B_応援実績F].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
    LEFT JOIN [M_地区] WITH(NOLOCK)
      ON [M_地区].[企業CD] = 所属店舗.[企業CD]
     AND [M_地区].[地区CD] = 所属店舗.[地区CD]
    LEFT JOIN [M_業態] WITH(NOLOCK)
      ON [M_業態].[企業CD] = 所属店舗.[企業CD]
     AND [M_業態].[業態CD] = 所属店舗.[業態CD]
    LEFT JOIN [M_管理区分]
      AS 管理区分1 WITH(NOLOCK)
      ON 管理区分1.[企業CD]     = [M_社員].[企業CD]
     AND 管理区分1.[管理区分CD] = [M_社員].[管理区分]
    LEFT JOIN [M_管理区分]
      AS 管理区分2 WITH(NOLOCK)
      ON 管理区分2.[企業CD]     = [M_社員].[企業CD]
     AND 管理区分2.[管理区分CD] = [M_社員].[管理区分2]
    LEFT JOIN [M_管理区分]
      AS 管理区分3 WITH(NOLOCK)
      ON 管理区分3.[企業CD]     = [M_社員].[企業CD]
     AND 管理区分3.[管理区分CD] = [M_社員].[管理区分3]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

