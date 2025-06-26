IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VA_日別時間売上F_UNION_BK]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VA_日別時間売上F_UNION_BK]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VA_日別時間売上F_UNION_BK]
AS
/************************************************************************
 *  オブジェクト: [VA_日別時間売上F_UNION_BK]
 *  備考        : [A_日別時間売上F]と[BK_A_日別時間売上F]をUNION ALL結合したビュー
 *              : 他のテーブルは結合しない
 *  更新履歴    : Rev 25.6.26  V2A9-1036 「ASPIT」売上管理システム　データ出力用API公開の件（s-1325） by 川﨑
 ************************************************************************/
    
    SELECT 
       [企業CD]
      ,[店舗CD]
      ,[売上日]
      ,[時間]
      ,[分]
      ,[O組数]
      ,[O客数]
      ,[O金額]
      ,[S組数]
      ,[S客数]
      ,[S金額]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
  FROM [dbo].[A_日別時間売上F] WITH(NOLOCK)
  UNION ALL
    SELECT 
       [企業CD]
      ,[店舗CD]
      ,[売上日]
      ,[時間]
      ,[分]
      ,[O組数]
      ,[O客数]
      ,[O金額]
      ,[S組数]
      ,[S客数]
      ,[S金額]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
  FROM [dbo].[BK_A_日別時間売上F] WITH(NOLOCK)
  WHERE NOT EXISTS 
   (SELECT * FROM [A_日別時間売上F] WITH(NOLOCK)
    WHERE [A_日別時間売上F].[企業CD] = [BK_A_日別時間売上F].[企業CD]
      AND [A_日別時間売上F].[店舗CD] = [BK_A_日別時間売上F].[店舗CD]
      AND [A_日別時間売上F].[売上日] = [BK_A_日別時間売上F].[売上日]
   )
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

