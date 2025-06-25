IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VA_日別時間別客層2017F_UNION_BK]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VA_日別時間別客層2017F_UNION_BK]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VA_日別時間別客層2017F_UNION_BK]
AS
/************************************************************************
 *  オブジェクト: [VA_日別時間別客層2017F_UNION_BK]
 *  備考        : [A_日別時間別客層2017F]と[BK_A_日別時間別客層2017F]をUNION ALL結合したビュー
 *              : 他のテーブルは結合しない
 *  更新履歴    : Rev 25.6.25  V2A9-1036 「ASPIT」売上管理システム　データ出力用API公開の件（s-1325） by 吉村
 *              : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 ************************************************************************/
    
 SELECT
       [企業CD]
      ,[店舗CD]
      ,[売上日]
      ,[時間]
      ,[分]
      ,[客層CD]
      ,[O組数]
      ,[O客数]
      ,[O金額]
      ,[S組数]
      ,[S客数]
      ,[S金額]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
  FROM [A_日別時間別客層2017F] WITH(NOLOCK)
  UNION ALL 
 SELECT
       [企業CD]
      ,[店舗CD]
      ,[売上日]
      ,[時間]
      ,[分]
      ,[客層CD]
      ,[O組数]
      ,[O客数]
      ,[O金額]
      ,[S組数]
      ,[S客数]
      ,[S金額]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
  FROM [BK_A_日別時間別客層2017F] WITH(NOLOCK)
  WHERE NOT EXISTS 
   (SELECT * FROM [A_日別時間別客層2017F] WITH(NOLOCK)
    WHERE [A_日別時間別客層2017F].[企業CD] = [BK_A_日別時間別客層2017F].[企業CD]
      AND [A_日別時間別客層2017F].[店舗CD] = [BK_A_日別時間別客層2017F].[店舗CD]
      AND [A_日別時間別客層2017F].[売上日] = [BK_A_日別時間別客層2017F].[売上日]
      AND [A_日別時間別客層2017F].[時間] = [BK_A_日別時間別客層2017F].[時間]
      AND [A_日別時間別客層2017F].[分] = [BK_A_日別時間別客層2017F].[分]
      AND [A_日別時間別客層2017F].[客層CD] = [BK_A_日別時間別客層2017F].[客層CD]
   )
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

