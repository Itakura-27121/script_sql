if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_タイムプロ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_タイムプロ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_タイムプロ]
 *  備考        : VTB_給与連携DL_ﾀｲﾑﾌﾟﾛの勤怠DB版
 *              : [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018]がメインのView
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : 
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_タイムプロ
    
    AS
    
    SELECT
         [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[企業CD]
        ,[M_社員].[表示用社員CD] AS 社員CD
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[年月日]
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻日時]
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻区分]
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[入力店舗CD]
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[まるめ時刻]
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[カウント数]
        ,[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[処理ステータス]
        -- 以下、タイムプロ勤怠データ連携用項目
        ,LEFT(REPLACE(REPLACE(REPLACE([B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻日時],'/',''),':',''),' ',''),12) AS タイムプロ_打刻日時
        ,REPLACE(LEFT([B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻日時],10),'/','') AS タイムプロ_打刻日
        ,REPLACE(SUBSTRING([B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻日時],12, 5),':','') AS タイムプロ_打刻時刻
        ,CASE [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻区分]
         WHEN 1 THEN '01'
         WHEN 2 THEN '02'
         WHEN 3 THEN '04'
         WHEN 4 THEN '03'
         WHEN 5 THEN '03'
         WHEN 6 THEN '04'
         END AS タイムプロ_出退区分
        -- 以下、バッチ用必須項目
        ,ISNULL([M_社員].[氏名], '') AS 氏名
        ,[M_社員].[社員区分] AS 社員区分
        ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
        ,ISNULL(所属店舗.[店舗CD], 0) AS 店舗CD
        ,ISNULL(所属店舗.[店舗名称], '') AS 店舗名称
        ,ISNULL(所属店舗.[店舗CD], 0) AS 所属店舗CD
        ,ISNULL(所属店舗.[店舗名称], '') AS 所属店舗名称
        ,ISNULL(所属部署.[部署CD], 0) AS 部署CD
        ,ISNULL(所属部署.[部署名称], '') AS 部署名称
        ,ISNULL(所属部署.[部署CD], 0) AS 所属部署CD
        ,ISNULL(所属部署.[部署名称], '') AS 所属部署名称
        ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
        ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
        ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
        ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
        ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
        ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
    FROM [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018] WITH(NOLOCK)
    LEFT JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[企業CD] 
    LEFT JOIN [M_社員] WITH(NOLOCK)
      ON [M_社員].[企業CD] = [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[企業CD]
     AND [M_社員].[社員CD] = [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[社員CD]
    LEFT JOIN [M_店舗]
      AS 所属店舗 WITH(NOLOCK)
      ON 所属店舗.[企業CD] = [M_社員].[企業CD] 
     AND 所属店舗.[店舗CD] = CASE WHEN [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
    LEFT JOIN [M_部署]
      AS 所属部署 WITH(NOLOCK)
      ON 所属部署.[企業CD] = [M_社員].[企業CD] 
     AND 所属部署.[部署CD] = CASE WHEN [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
    LEFT JOIN [M_管理区分]
      AS 管理区分1 WITH(NOLOCK)
      ON 管理区分1.[企業CD] = [M_社員].[企業CD] 
     AND 管理区分1.[管理区分CD] = [M_社員].[管理区分] 
    LEFT JOIN [M_管理区分]
      AS 管理区分2 WITH(NOLOCK)
      ON 管理区分2.[企業CD] = [M_社員].[企業CD] 
     AND 管理区分2.[管理区分CD] = [M_社員].[管理区分2] 
    LEFT JOIN [M_管理区分]
      AS 管理区分3 WITH(NOLOCK)
      ON 管理区分3.[企業CD] = [M_社員].[企業CD] 
     AND 管理区分3.[管理区分CD] = [M_社員].[管理区分3]
    WHERE [B_ﾀｲﾑﾚｺｰﾀﾞｰF2018].[打刻区分] IN (1, 2, 3, 4, 5, 6)

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

