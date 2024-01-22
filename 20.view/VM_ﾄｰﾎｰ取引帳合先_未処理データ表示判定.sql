IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VM_ﾄｰﾎｰ取引帳合先_未処理データ表示判定]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VM_ﾄｰﾎｰ取引帳合先_未処理データ表示判定]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW VM_ﾄｰﾎｰ取引帳合先_未処理データ表示判定
AS
/************************************************************************
 *  オブジェクト: [VM_ﾄｰﾎｰ取引帳合先_未処理データ表示判定]
 *  備考        : 
 *  更新履歴    : Rev 24.1.22  V2A9-861 トーホー様買掛システム（2次フェーズ）（s-1263） by 鈴木
 ************************************************************************/

SELECT DISTINCT 帳合仕入先CD AS 企業CD
  FROM M_ﾄｰﾎｰ取引帳合先店舗関連


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

