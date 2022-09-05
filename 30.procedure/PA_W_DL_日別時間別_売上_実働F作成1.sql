if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_日別時間別_売上_実働F作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PA_W_DL_日別時間別_売上_実働F作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE PA_W_DL_日別時間別_売上_実働F作成1
     @varSessionId              varchar(20)
    ,@varCreateDate             varchar(19)
    ,@varServerName             varchar(20)
    ,@varTargetDateF            varchar(10)
    ,@varTargetDateT            varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_日別時間別_売上_実働F作成1]
 *  機能概要    : マスタデータ等を[W_DL_抽出対象企業店舗年月日時刻]へ設定
 *  引数        : @varSessionId             : SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate            : 作成日時
 *              : @varServerName            : サーバー名
 *              : @varTargetDateF           : 対象期間From
 *              : @varTargetDateT           : 対象期間To
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : 
 *  更新履歴    : Rev 18.9.7   No.18_034  売上データダウンロード項目追加の件②(s-853)・新規作成 by 吉村 
 *  更新履歴    : Rev 22.9.5   V2A9-429   【保守対応】売上データダウンロード：時間別集計データ（労働時間付）レスポンス対応 by 西野  
 ************************************************************************/
    
    -- 事前削除
    DELETE FROM [W_DL_抽出対象企業店舗年月日時刻]
     WHERE [作成日時] = @varCreateDate
       AND [SESSIONID] = @varSessionId
       AND [サーバー名] = @varServerName
    
    -- SQL発行
    -- [W_DL_抽出対象企業店舗年月日時刻] に登録
    INSERT INTO [W_DL_抽出対象企業店舗年月日時刻]
    (
         [作成日時]
        ,[SESSIONID]
        ,[サーバー名]
        ,[パターンCD]
        ,[企業CD]
        ,[店舗CD]
        ,[年月日]
        ,[時間]
        ,[分]
        ,[企業名称]
        ,[自社管理店舗CD]
        ,[店舗名称]
        ,[業態CD]
        ,[業態名称]
        ,[地区CD]
        ,[地区名称]
        ,[曜日区分]
        ,[休日区分]
        ,[休日前区分]
    )
    SELECT
         @varCreateDate AS 作成日時
        ,@varSessionId AS SESSIONID
        ,@varServerName AS サーバー名
        ,0 AS [パターンCD]
        ,[M_店舗].[企業CD]
        ,[M_店舗].[店舗CD]
        ,[Z_年月日].[年月日]
        ,CONVERT(numeric(2,0), LEFT([Z_時間].[時間], 2)) AS 時間
        ,CONVERT(numeric(2,0), RIGHT([Z_時間].[時間], 2)) AS 分
        ,[M_企業].[企業名称]
        ,CASE WHEN ISNULL([M_店舗詳細].[自社管理店舗CD],0) = 0 THEN [M_店舗].[店舗CD] ELSE [M_店舗詳細].[自社管理店舗CD] END AS 自社管理店舗CD
        ,[M_店舗].[店舗名称]
        ,[M_店舗].[業態CD]
        ,[M_業態].[業態名称]
        ,[M_店舗].[地区CD]
        ,[M_地区].[地区名称]
        ,[Z_年月日].[曜日区分]
        ,[Z_年月日].[休日区分]
        ,[Z_年月日].[休日前区分]
     FROM [M_店舗] WITH(NOLOCK)
    CROSS JOIN [Z_年月日] WITH(NOLOCK)
    CROSS JOIN [Z_時間] WITH(NOLOCK)
    INNER JOIN [M_企業] WITH(NOLOCK)
       ON [M_企業].[企業CD] = [M_店舗].[企業CD]
    INNER JOIN [M_業態] WITH(NOLOCK)
       ON [M_業態].[企業CD] = [M_店舗].[企業CD]
      AND [M_業態].[業態CD] = [M_店舗].[業態CD]
    INNER JOIN [M_地区] WITH(NOLOCK)
       ON [M_地区].[企業CD] = [M_店舗].[企業CD]
      AND [M_地区].[地区CD] = [M_店舗].[地区CD]
     LEFT JOIN [M_売上基本] WITH(NOLOCK)
       ON [M_売上基本].[企業CD] = [M_店舗].[企業CD]
     LEFT JOIN [M_売上業態基本] WITH(NOLOCK)
       ON [M_売上業態基本].[企業CD] = [M_店舗].[企業CD]
      AND [M_売上業態基本].[業態CD] = [M_店舗].[業態CD]
     LEFT JOIN [M_店舗詳細] WITH(NOLOCK)
       ON [M_店舗詳細].[企業CD] = [M_店舗].[企業CD]
      AND [M_店舗詳細].[店舗CD] = [M_店舗].[店舗CD]
     WHERE EXISTS
           (SELECT * FROM [WA_売上ﾃﾞｰﾀDL選択店舗] WITH(NOLOCK)
             WHERE [WA_売上ﾃﾞｰﾀDL選択店舗].[SESSIONID] = @varSessionId
               AND [WA_売上ﾃﾞｰﾀDL選択店舗].[作成日時] = @varCreateDate
               AND [WA_売上ﾃﾞｰﾀDL選択店舗].[サーバー名] = @varServerName
               AND [WA_売上ﾃﾞｰﾀDL選択店舗].[選択企業CD] = [M_店舗].[企業CD]
               AND [WA_売上ﾃﾞｰﾀDL選択店舗].[選択店舗CD] = [M_店舗].[店舗CD]
           )
       AND (EXISTS
               (SELECT * FROM [A_日別時間売上F] WITH(NOLOCK)
                 WHERE [A_日別時間売上F].[企業CD] = [M_店舗].[企業CD]
                   AND [A_日別時間売上F].[店舗CD] = [M_店舗].[店舗CD]
                   AND [A_日別時間売上F].[売上日] = [Z_年月日].[年月日]
               )
           OR
           EXISTS
               (SELECT * FROM [B_日別時間別実働時間F] WITH(NOLOCK)
                 WHERE [B_日別時間別実働時間F].[企業CD] = [M_店舗].[企業CD]
                   AND [B_日別時間別実働時間F].[店舗CD] = [M_店舗].[店舗CD]
                   AND [B_日別時間別実働時間F].[年月日] = [Z_年月日].[年月日]
               )
           )
       AND 
       (
           -- 開始時間 ＝ 終了時間 ならば、 24時間全体
           (
               ISNULL([M_売上業態基本].[開始時間], ISNULL([M_売上基本].[開始時間], '')) = ISNULL([M_売上業態基本].[終了時間], ISNULL([M_売上基本].[終了時間], ''))
           )
           OR
           -- 開始時間 ＜ 終了時間 ならば、 開始時間 ≦ 時間 AND 終了時間 ＞ 時間
           (
               ISNULL([M_売上業態基本].[開始時間], [M_売上基本].[開始時間]) < ISNULL([M_売上業態基本].[終了時間], [M_売上基本].[終了時間])
               AND
               ISNULL([M_売上業態基本].[開始時間], [M_売上基本].[開始時間]) <= [Z_時間].[時間]
               AND
               ISNULL([M_売上業態基本].[終了時間], [M_売上基本].[終了時間]) > [Z_時間].[時間]
           )
           OR
           -- 開始時間 ＞ 終了時間 ならば、 開始時間 ≦ 時間 OR 終了時間 ＞ 時間
           (
               ISNULL([M_売上業態基本].[開始時間], [M_売上基本].[開始時間]) > ISNULL([M_売上業態基本].[終了時間], [M_売上基本].[終了時間])
               AND
               (
                   ISNULL([M_売上業態基本].[開始時間], [M_売上基本].[開始時間]) <= [Z_時間].[時間]
                   OR
                   ISNULL([M_売上業態基本].[終了時間], [M_売上基本].[終了時間]) > [Z_時間].[時間]
               )
           )
       )
       AND (RIGHT([Z_時間].[時間], 2) = '00' OR ISNULL([M_売上業態基本].[分析時間単位], ISNULL([M_売上基本].[分析時間単位], 0)) = 1)
       AND [Z_年月日].[年月日]>=@varTargetDateF AND [Z_年月日].[年月日]<=@varTargetDateT
    
    IF @@error = 0
    BEGIN
        RETURN 0
    END
    ELSE
    BEGIN
        RETURN -1
    END
    
END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
