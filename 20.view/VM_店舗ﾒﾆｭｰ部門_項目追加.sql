IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VM_店舗ﾒﾆｭｰ部門_項目追加]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VM_店舗ﾒﾆｭｰ部門_項目追加]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VM_店舗ﾒﾆｭｰ部門_項目追加]
AS
/************************************************************************
 *  オブジェクト: [VM_店舗ﾒﾆｭｰ部門_項目追加]
 *  備考        : 主キーは[M_店舗ﾒﾆｭｰ部門]と同じで別テーブルの項目を追加
 *  更新履歴    : Rev 22.12.15 V2A9-293 販売チャネル別利益管理機能の作成について（s-1135） by 吉村
 ************************************************************************/
    
    SELECT
         [M_店舗ﾒﾆｭｰ部門].[企業CD]
        ,[M_店舗ﾒﾆｭｰ部門].[店舗CD]
        ,[M_店舗ﾒﾆｭｰ部門].[ﾒﾆｭｰ部門CD]
        ,[M_店舗ﾒﾆｭｰ部門].[ﾒﾆｭｰ部門名称]
        ,[M_店舗ﾒﾆｭｰ部門].[ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
        ,[M_店舗ﾒﾆｭｰ部門].[ﾕｰｻﾞID]
        ,[M_店舗ﾒﾆｭｰ部門].[更新日付]
        ,[M_店舗ﾒﾆｭｰ部門_販売チャネル].[販売チャネルCD]
     FROM [M_店舗ﾒﾆｭｰ部門] WITH(NOLOCK)
     LEFT JOIN [M_店舗ﾒﾆｭｰ部門_販売チャネル] WITH(NOLOCK)
       ON [M_店舗ﾒﾆｭｰ部門_販売チャネル].[企業CD] = [M_店舗ﾒﾆｭｰ部門].[企業CD]
      AND [M_店舗ﾒﾆｭｰ部門_販売チャネル].[店舗CD] = [M_店舗ﾒﾆｭｰ部門].[店舗CD]
      AND [M_店舗ﾒﾆｭｰ部門_販売チャネル].[ﾒﾆｭｰ部門CD] = [M_店舗ﾒﾆｭｰ部門].[ﾒﾆｭｰ部門CD]
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

