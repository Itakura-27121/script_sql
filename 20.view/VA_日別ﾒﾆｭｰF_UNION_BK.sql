IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VA_日別ﾒﾆｭｰF_UNION_BK]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[View_Name]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VA_日別ﾒﾆｭｰF_UNION_BK]
AS
/************************************************************************
 *  オブジェクト: [VA_日別ﾒﾆｭｰF_UNION_BK]
 *  備考        : [A_日別ﾒﾆｭｰF]と[BK_A_日別ﾒﾆｭｰF]をUNION ALL結合したビュー
 *              : 他のテーブルは結合しない
 *  更新履歴    : Rev 25.6.26  V2A9-1036 「ASPIT」売上管理システム　データ出力用API公開の件（s-1325） by 川﨑
 ************************************************************************/
    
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
      ,[ﾕｰｻﾞID]
      ,[更新日付]
  FROM [dbo].[A_日別ﾒﾆｭｰF] WITH(NOLOCK)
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
      ,[ﾕｰｻﾞID]
      ,[更新日付]
  FROM [dbo].[BK_A_日別ﾒﾆｭｰF] WITH(NOLOCK)
  WHERE NOT EXISTS 
   (SELECT * FROM [A_日別ﾒﾆｭｰF] WITH(NOLOCK)
    WHERE [A_日別ﾒﾆｭｰF].[企業CD] = [BK_A_日別ﾒﾆｭｰF].[企業CD]
      AND [A_日別ﾒﾆｭｰF].[店舗CD] = [BK_A_日別ﾒﾆｭｰF].[店舗CD]
      AND [A_日別ﾒﾆｭｰF].[売上日] = [BK_A_日別ﾒﾆｭｰF].[売上日]
   )
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

