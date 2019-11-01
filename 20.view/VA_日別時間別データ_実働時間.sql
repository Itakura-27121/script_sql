if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_日別時間別データ_実働時間]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_日別時間別データ_実働時間]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_日別時間別データ_実働時間]
 *  備考        : VA_日別時間別ﾃﾞｰﾀに「作成日時」「SESSIONID」「サーバー名」「労働時間Ｈ」「社員労働時間Ｈ」「ＰＡ労働時間Ｈ」「人数」を追加したビュー
 *  更新履歴    : Rev 18.9.7   No.18_034  売上データダウンロード項目追加の件②(s-853)・新規作成 by 吉村
 ************************************************************************/


CREATE VIEW VA_日別時間別データ_実働時間

AS

SELECT
     抽出対象.[作成日時]
    ,抽出対象.[SESSIONID]
    ,抽出対象.[サーバー名]
    ,抽出対象.[企業CD]
    ,抽出対象.[企業名称] AS 企業名
    ,抽出対象.[業態CD]
    ,抽出対象.[業態名称]
    ,抽出対象.[地区CD]
    ,抽出対象.[地区名称]
    ,抽出対象.[店舗CD] AS ASPIT店舗CD
    ,抽出対象.[自社管理店舗CD] AS 自社店舗CD
    ,抽出対象.[店舗名称] AS 店舗名
    ,抽出対象.[年月日] AS 売上日
    ,抽出対象.[時間]
    ,抽出対象.[分]
    ,ISNULL([A_日別時間売上F].[O組数], 0) AS O組数
    ,ISNULL([A_日別時間売上F].[O客数], 0) AS O客数
    ,ISNULL([A_日別時間売上F].[O金額], 0) AS O金額
    ,ISNULL([A_日別時間売上F].[S組数], 0) AS S組数
    ,ISNULL([A_日別時間売上F].[S客数], 0) AS S客数
    ,ISNULL([A_日別時間売上F].[S金額], 0) AS S金額
    ,ISNULL(日別時間別実働時間.[実労働時間], 0) AS 労働時間Ｈ
    ,ISNULL(日別時間別実働時間.[社員実労H], 0) AS 社員労働時間Ｈ
    ,ISNULL(日別時間別実働時間.[PA実労H], 0) AS ＰＡ労働時間Ｈ
    ,CONVERT(numeric(8, 0), ISNULL(日別時間別実働時間.[人数], 0)) AS 人数
    ,抽出対象.[曜日区分]
    ,抽出対象.[休日区分]
    ,抽出対象.[休日前区分]
 FROM [W_DL_抽出対象企業店舗年月日時刻] AS 抽出対象 WITH(NOLOCK)
 LEFT JOIN [A_日別時間売上F] WITH(NOLOCK)
   ON [A_日別時間売上F].[企業CD] = 抽出対象.[企業CD]
  AND [A_日別時間売上F].[店舗CD] = 抽出対象.[店舗CD]
  AND [A_日別時間売上F].[売上日] = 抽出対象.[年月日]
  AND [A_日別時間売上F].[時間] = 抽出対象.[時間]
  AND [A_日別時間売上F].[分] = 抽出対象.[分]
 LEFT JOIN
 (
    SELECT
         [企業CD]
        ,[店舗CD]
        ,[年月日]
        ,[時間]
        ,[分]
        ,SUM([実労働時間]) AS 実労働時間
        ,SUM([社員実労H]) AS 社員実労H
        ,SUM([PA実労H]) AS PA実労H
        ,SUM([人数]) AS 人数
     FROM [B_日別時間別実働時間F] WITH (NOLOCK) 
    GROUP BY
         [企業CD]
        ,[店舗CD]
        ,[年月日]
        ,[時間]
        ,[分]
 ) AS 日別時間別実働時間
   ON 日別時間別実働時間.[企業CD] = 抽出対象.[企業CD] 
  AND 日別時間別実働時間.[店舗CD] = 抽出対象.[店舗CD] 
  AND 日別時間別実働時間.[年月日] = 抽出対象.[年月日] 
  AND 日別時間別実働時間.[時間] = 抽出対象.[時間] 
  AND 日別時間別実働時間.[分] = 抽出対象.[分]



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

