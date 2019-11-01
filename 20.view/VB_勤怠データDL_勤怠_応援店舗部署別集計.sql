if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_勤怠_応援店舗部署別集計]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_勤怠_応援店舗部署別集計]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_勤怠_応援店舗部署別集計]
 *  備考        : VB_勤怠データDL_勤怠_応援店舗別集計に部署を加えたもの
 *              : 適用区分ごとの単価時間の取得用
 *              : 既存互換のため、適用区分は「基本・土曜・日祝・SP1・SP2・SP3」の６個固定。
 *              : 
 *  更新履歴    : Rev 18.11.19 パターン追加対応(help-4565) 新規作成 by 末永
 *              : 
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_勤怠_応援店舗部署別集計
    
    AS
    
    SELECT
         勤怠応援データ.[作成日時]
        ,勤怠応援データ.[AspitID]
        ,勤怠応援データ.[企業CD]
        ,[M_企業].[企業名称]
        ,勤怠応援データ.[年月日]
        ,[M_社員].[表示用社員CD] AS 社員CD
        ,[M_社員].[社員区分]
        ,CASE [M_社員].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
        ,ISNULL([M_社員].[氏名], '') AS 氏名
        ,ISNULL([M_社員].[入社年月日], '') AS 入社年月日
        ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
        ,勤怠応援データ.[店舗CD]
        ,ISNULL([M_店舗].[店舗名称], '') AS 店舗名称
        ,ISNULL(勤怠応援データ.[部署CD], 0) AS 部署CD
        ,ISNULL([M_部署].[部署名称], '') AS 部署名称
        ,ISNULL([M_店舗].[業態CD], 0) AS 業態CD
        ,ISNULL([M_業態].[業態名称], '') AS 業態名称
        ,ISNULL([M_店舗].[地区CD], 0) AS 地区CD
        ,ISNULL([M_地区].[地区名称], '') AS 地区名称
        ,1 AS 出勤日数
        ,SUM(勤怠応援データ.実労働時間) AS 実労働時間
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 0 THEN 勤怠応援データ.単価1時間 ELSE 0 END) AS 単価1時間_基本
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 0 THEN 勤怠応援データ.単価2時間 ELSE 0 END) AS 単価2時間_基本
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 0 THEN 勤怠応援データ.単価3時間 ELSE 0 END) AS 単価3時間_基本
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 0 THEN 勤怠応援データ.単価4時間 ELSE 0 END) AS 単価4時間_基本
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 1 THEN 勤怠応援データ.単価1時間 ELSE 0 END) AS 単価1時間_土曜
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 1 THEN 勤怠応援データ.単価2時間 ELSE 0 END) AS 単価2時間_土曜
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 1 THEN 勤怠応援データ.単価3時間 ELSE 0 END) AS 単価3時間_土曜
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 1 THEN 勤怠応援データ.単価4時間 ELSE 0 END) AS 単価4時間_土曜
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 2 THEN 勤怠応援データ.単価1時間 ELSE 0 END) AS 単価1時間_日祝
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 2 THEN 勤怠応援データ.単価2時間 ELSE 0 END) AS 単価2時間_日祝
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 2 THEN 勤怠応援データ.単価3時間 ELSE 0 END) AS 単価3時間_日祝
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 2 THEN 勤怠応援データ.単価4時間 ELSE 0 END) AS 単価4時間_日祝
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 3 THEN 勤怠応援データ.単価1時間 ELSE 0 END) AS 単価1時間_SP1
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 3 THEN 勤怠応援データ.単価2時間 ELSE 0 END) AS 単価2時間_SP1
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 3 THEN 勤怠応援データ.単価3時間 ELSE 0 END) AS 単価3時間_SP1
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 3 THEN 勤怠応援データ.単価4時間 ELSE 0 END) AS 単価4時間_SP1
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 4 THEN 勤怠応援データ.単価1時間 ELSE 0 END) AS 単価1時間_SP2
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 4 THEN 勤怠応援データ.単価2時間 ELSE 0 END) AS 単価2時間_SP2
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 4 THEN 勤怠応援データ.単価3時間 ELSE 0 END) AS 単価3時間_SP2
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 4 THEN 勤怠応援データ.単価4時間 ELSE 0 END) AS 単価4時間_SP2
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 5 THEN 勤怠応援データ.単価1時間 ELSE 0 END) AS 単価1時間_SP3
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 5 THEN 勤怠応援データ.単価2時間 ELSE 0 END) AS 単価2時間_SP3
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 5 THEN 勤怠応援データ.単価3時間 ELSE 0 END) AS 単価3時間_SP3
        ,SUM(CASE WHEN 勤怠応援データ.適用区分 = 5 THEN 勤怠応援データ.単価4時間 ELSE 0 END) AS 単価4時間_SP3
        ,[M_社員].[給与区分]
        ,CASE [M_社員].[給与区分] WHEN 0 THEN '月給' WHEN 1 THEN '日給' WHEN 2 THEN '時給' ELSE '' END AS 給与区分名
        ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
        ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
        ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
        ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
        ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
        ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
        ,勤怠応援データ.[入力店舗CD]
        ,所属店舗.[店舗CD] AS 所属店舗CD
        ,所属店舗.[店舗名称] AS 所属店舗名称
    FROM (
        -- (勤怠-応援)データ・ここから --
        SELECT
             [W_DL_B_勤怠実績F].[作成日時]
            ,[W_DL_B_勤怠実績F].[AspitID]
            ,[W_DL_B_勤怠実績F].[企業CD]
            ,[W_DL_B_勤怠実績F].[社員CD]
            ,[W_DL_B_勤怠実績F].[年月日]
            ,[W_DL_B_勤怠実績F].[店舗CD]
			,[W_DL_B_勤怠実績F].[部署CD]
            ,[W_DL_B_勤怠実績F].[実労働時間] - ISNULL(応援時間集計.実労働時間, 0) AS 実労働時間
            ,[W_DL_B_勤怠実績F].[単価1時間] - ISNULL(応援時間集計.単価1時間, 0) AS 単価1時間
            ,[W_DL_B_勤怠実績F].[単価2時間] - ISNULL(応援時間集計.単価2時間, 0) AS 単価2時間
            ,[W_DL_B_勤怠実績F].[単価3時間] - ISNULL(応援時間集計.単価3時間, 0) AS 単価3時間
            ,[W_DL_B_勤怠実績F].[単価4時間] - ISNULL(応援時間集計.単価4時間, 0) AS 単価4時間
            ,[W_DL_B_勤怠実績F].[入力店舗CD]
            ,[W_DL_B_勤怠実績F].[適用区分]
        FROM [W_DL_B_勤怠実績F] WITH(NOLOCK)
        LEFT JOIN (
            SELECT
                 [企業CD]
                ,[社員CD]
                ,[年月日]
                ,SUM([実労働時間]) AS 実労働時間
                ,SUM([単価1時間]) AS 単価1時間
                ,SUM([単価2時間]) AS 単価2時間
                ,SUM([単価3時間]) AS 単価3時間
                ,SUM([単価4時間]) AS 単価4時間
            FROM [B_応援実績F] WITH(NOLOCK)
            GROUP BY
                 [企業CD]
                ,[社員CD]
                ,[年月日]
        ) AS 応援時間集計
          ON 応援時間集計.[企業CD] = [W_DL_B_勤怠実績F].[企業CD]
         AND 応援時間集計.[社員CD] = [W_DL_B_勤怠実績F].[社員CD]
         AND 応援時間集計.[年月日] = [W_DL_B_勤怠実績F].[年月日]
        -- (勤怠-応援)データ・ここまで --
        
        UNION ALL
        
        -- 応援全データ・ここから --
        SELECT
             [W_DL_B_勤怠実績F].[作成日時]
            ,[W_DL_B_勤怠実績F].[AspitID]
            ,[B_応援実績F].[企業CD]
            ,[B_応援実績F].[社員CD]
            ,[B_応援実績F].[年月日]
            ,[B_応援実績F].[店舗CD]
			,[B_応援実績F].[部署CD]
            ,SUM([B_応援実績F].[実労働時間]) AS 実労働時間
            ,SUM([B_応援実績F].[単価1時間]) AS 単価1時間
            ,SUM([B_応援実績F].[単価2時間]) AS 単価2時間
            ,SUM([B_応援実績F].[単価3時間]) AS 単価3時間
            ,SUM([B_応援実績F].[単価4時間]) AS 単価4時間
            ,[W_DL_B_勤怠実績F].[入力店舗CD]
            ,CASE [M_勤怠基本].[人件費適用区分]
             WHEN 0 THEN [W_DL_B_勤怠実績F].[適用区分]
             WHEN 1 THEN [B_応援実績F].[適用区分]
             END AS 適用区分
        FROM [B_応援実績F] WITH(NOLOCK)
       INNER JOIN [W_DL_B_勤怠実績F] WITH(NOLOCK)
          ON [W_DL_B_勤怠実績F].[企業CD] = [B_応援実績F].[企業CD]
         AND [W_DL_B_勤怠実績F].[社員CD] = [B_応援実績F].[社員CD]
         AND [W_DL_B_勤怠実績F].[年月日] = [B_応援実績F].[年月日]
        LEFT JOIN [M_店舗] WITH(NOLOCK)
          ON [M_店舗].[企業CD] = [W_DL_B_勤怠実績F].[企業CD]
         AND [M_店舗].[店舗CD] = [W_DL_B_勤怠実績F].[店舗CD]
        LEFT JOIN [M_企業修正]
          AS FC判定用企業修正 WITH(NOLOCK)
          ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
         AND FC判定用企業修正.FC店舗設定 = 1
        LEFT JOIN [M_勤怠基本] WITH(NOLOCK)
          ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠実績F].[企業CD])
        GROUP BY
             [W_DL_B_勤怠実績F].[作成日時]
            ,[W_DL_B_勤怠実績F].[AspitID]
            ,[B_応援実績F].[企業CD]
            ,[B_応援実績F].[社員CD]
            ,[B_応援実績F].[年月日]
            ,[B_応援実績F].[店舗CD]
			,[B_応援実績F].[部署CD]
            ,[W_DL_B_勤怠実績F].[入力店舗CD]
            ,CASE [M_勤怠基本].[人件費適用区分]
             WHEN 0 THEN [W_DL_B_勤怠実績F].[適用区分]
             WHEN 1 THEN [B_応援実績F].[適用区分]
             END
        -- 応援全データ・ここまで --
    ) AS 勤怠応援データ
    LEFT JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = 勤怠応援データ.[企業CD]
    LEFT JOIN [M_社員] WITH(NOLOCK)
      ON [M_社員].[企業CD] = 勤怠応援データ.[企業CD]
     AND [M_社員].[社員CD] = 勤怠応援データ.[社員CD]
    LEFT JOIN [M_店舗] WITH(NOLOCK)
      ON [M_店舗].[企業CD] = 勤怠応援データ.[企業CD]
     AND [M_店舗].[店舗CD] = 勤怠応援データ.[店舗CD]
    LEFT JOIN [M_部署] WITH(NOLOCK)
      ON [M_部署].[企業CD] = 勤怠応援データ.[企業CD]
     AND [M_部署].[部署CD] = 勤怠応援データ.[部署CD]
    LEFT JOIN [M_地区] WITH(NOLOCK)
      ON [M_地区].[企業CD] = [M_店舗].[企業CD]
     AND [M_地区].[地区CD] = [M_店舗].[地区CD]
    LEFT JOIN [M_業態] WITH(NOLOCK)
      ON [M_業態].[企業CD] = [M_店舗].[企業CD]
     AND [M_業態].[業態CD] = [M_店舗].[業態CD]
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
    LEFT JOIN [M_店舗]
      AS 所属店舗 WITH(NOLOCK)
      ON 所属店舗.[企業CD] = [M_社員].[企業CD]
     AND 所属店舗.[店舗CD] = CASE WHEN 勤怠応援データ.[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
    -- 丸一日応援の場合の自店舗レコードを除外
    WHERE 勤怠応援データ.実労働時間 > 0
    GROUP BY
         勤怠応援データ.[作成日時]
        ,勤怠応援データ.[AspitID]
        ,勤怠応援データ.[企業CD]
        ,[M_企業].[企業名称]
        ,勤怠応援データ.[年月日]
        ,勤怠応援データ.[社員CD]
        ,[M_社員].[表示用社員CD]
        ,[M_社員].[社員区分]
        ,ISNULL([M_社員].[氏名], '')
        ,ISNULL([M_社員].[入社年月日], '')
        ,ISNULL([M_社員].[退社年月日], '')
        ,勤怠応援データ.[店舗CD]
        ,ISNULL([M_店舗].[店舗名称], '')
        ,ISNULL(勤怠応援データ.[部署CD], 0)
        ,ISNULL([M_部署].[部署名称], '')
        ,ISNULL([M_店舗].[業態CD], 0)
        ,ISNULL([M_業態].[業態名称], '')
        ,ISNULL([M_店舗].[地区CD], 0)
        ,ISNULL([M_地区].[地区名称], '')
        ,[M_社員].[給与区分]
        ,ISNULL([M_社員].[管理区分], 0)
        ,ISNULL(管理区分1.[管理区分名称], '')
        ,ISNULL([M_社員].[管理区分2], 0)
        ,ISNULL(管理区分2.[管理区分名称], '')
        ,ISNULL([M_社員].[管理区分3], 0)
        ,ISNULL(管理区分3.[管理区分名称], '')
        ,勤怠応援データ.[入力店舗CD]
        ,所属店舗.[店舗CD]
        ,所属店舗.[店舗名称]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

