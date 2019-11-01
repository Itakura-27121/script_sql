if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_タイムプロ_出退勤_休憩あり]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_タイムプロ_出退勤_休憩あり]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_タイムプロ_出退勤_休憩あり]
 *  備考        : VTB_給与連携DL_ﾀｲﾑﾌﾟﾛ_出退勤_休憩ありの勤怠DB版
 *              : [VB_勤怠データDL_タイムプロ]の派生
 *              : ・勤怠実績をメインとし、[B_ﾀｲﾑﾚｺｰﾀﾞｰF2018]の参照を削除
 *              : ・打刻区分は、1 ～ 8
 *              : ・タイムレコーダー項目の入力店舗CD、まるめ時刻、カウント数、処理ステータスを削除
 *              : ・修正時刻を追加
 *              : ・勤怠F_店舗CDを追加
 *              : ・タイムプロ_修正日時を追加
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : 
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_タイムプロ_出退勤_休憩あり
    
    AS
    
    SELECT
         勤怠実績.[企業CD]
        ,[M_社員].[表示用社員CD] AS 社員CD
        ,勤怠実績.[年月日]
        ,ISNULL(勤怠実績.[打刻日時], '') AS 打刻日時
        ,勤怠実績.[打刻区分]
        ,勤怠実績.[修正時刻]
        ,勤怠実績.[店舗CD] AS 勤怠F_店舗CD
        -- 以下、タイムプロ勤怠データ連携用項目
        ,LEFT(REPLACE(REPLACE(REPLACE(ISNULL(勤怠実績.[打刻日時], ''),'/',''),':',''),' ',''),12) AS タイムプロ_打刻日時
        ,CASE WHEN LEN(ISNULL(勤怠実績.[打刻日時], '')) > 5
         THEN REPLACE(LEFT(ISNULL(勤怠実績.[打刻日時], ''),10),'/','')
         ELSE ''
         END AS タイムプロ_打刻日
        ,CASE WHEN LEN(ISNULL(勤怠実績.[打刻日時], '')) > 5
         THEN REPLACE(SUBSTRING(ISNULL(勤怠実績.[打刻日時], ''),12, 5),':','')
         ELSE REPLACE(ISNULL(勤怠実績.[打刻日時], ''),':','')
         END AS タイムプロ_打刻時刻
        ,REPLACE(勤怠実績.[年月日],'/','') + REPLACE(勤怠実績.[修正時刻],':','') AS タイムプロ_修正日時
        ,CASE 勤怠実績.[打刻区分]
         WHEN 1 THEN '01'
         WHEN 2 THEN '02'
         WHEN 3 THEN '03'
         WHEN 4 THEN '04'
         WHEN 5 THEN '05'
         WHEN 6 THEN '06'
         WHEN 7 THEN '07'
         WHEN 8 THEN '08'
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
    FROM (
        --◆出勤
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[出勤時間] AS 修正時刻
            ,1 AS 打刻区分
            ,[打刻出勤時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [出勤時間] IS NOT NULL
         AND [出勤時間] <> ''
        
        UNION ALL
        
        --◆退勤
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[退勤時間] AS 修正時刻
            ,2 AS 打刻区分
            ,[打刻退勤時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [退勤時間] IS NOT NULL
         AND [退勤時間] <> ''
        
        UNION ALL
        
        --◆休憩1開始
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[休憩1開始時間] AS 修正時刻
            ,3 AS 打刻区分
            ,[打刻休憩1開始時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [休憩1開始時間] IS NOT NULL
         AND [休憩1開始時間] <> ''
        
        UNION ALL
        
        --◆休憩1終了
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[休憩1終了時間] AS 修正時刻
            ,4 AS 打刻区分
            ,[打刻休憩1終了時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [休憩1終了時間] IS NOT NULL
         AND [休憩1終了時間] <> ''
        
        UNION ALL
        
        --◆休憩2開始
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[休憩2開始時間] AS 修正時刻
            ,5 AS 打刻区分
            ,[打刻休憩2開始時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [休憩2開始時間] IS NOT NULL
         AND [休憩2開始時間] <> ''
        
        UNION ALL
        
        --◆休憩2終了
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[休憩2終了時間] AS 修正時刻
            ,6 AS 打刻区分
            ,[打刻休憩2終了時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [休憩2終了時間] IS NOT NULL
         AND [休憩2終了時間] <> ''
        
        UNION ALL
        
        --◆休憩3開始
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[休憩3開始時間] AS 修正時刻
            ,7 AS 打刻区分
            ,[打刻休憩3開始時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [休憩3開始時間] IS NOT NULL
         AND [休憩3開始時間] <> ''
        
        UNION ALL
        
        --◆休憩3終了
        SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,[店舗CD]
            ,[休憩3終了時間] AS 修正時刻
            ,8 AS 打刻区分
            ,[打刻休憩3終了時間] AS 打刻日時
        FROM [B_勤怠実績F] WITH(NOLOCK)
       WHERE [休憩3終了時間] IS NOT NULL
         AND [休憩3終了時間] <> ''
    ) AS 勤怠実績
    LEFT JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = 勤怠実績.[企業CD] 
    LEFT JOIN [M_社員] WITH(NOLOCK)
      ON [M_社員].[企業CD] = 勤怠実績.[企業CD]
     AND [M_社員].[社員CD] = 勤怠実績.[社員CD]
    LEFT JOIN [M_店舗]
      AS 所属店舗 WITH(NOLOCK)
      ON 所属店舗.[企業CD] = [M_社員].[企業CD] 
     AND 所属店舗.[店舗CD] = CASE WHEN 勤怠実績.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
    LEFT JOIN [M_部署]
      AS 所属部署 WITH(NOLOCK)
      ON 所属部署.[企業CD] = [M_社員].[企業CD] 
     AND 所属部署.[部署CD] = CASE WHEN 勤怠実績.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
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

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

