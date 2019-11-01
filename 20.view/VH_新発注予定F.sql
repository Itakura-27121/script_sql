if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VH_新発注予定F]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VH_新発注予定F]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VH_新発注予定F]
 *  備考        : H_発注FをもとにH_発注予定Fのレイアウト用のView作成
 *  更新履歴    : Rev 16.10.6   新規作成 by 土井
 ************************************************************************/

CREATE VIEW VH_新発注予定F

AS

SELECT
     ID
    ,企業CD
    ,店舗CD
    ,部門CD
    ,仕入先CD
    ,発注日
    ,納品日
    ,企業食材CD
    ,発注数量 AS 発注予定数量
    ,発注金額 AS 発注予定金額
    ,科目CD
    ,営業所CD
    ,本部配送部門CD
    ,配送ﾊﾟﾀｰﾝCD
    ,摘要CD
    ,摘要文言
    ,ﾕｰｻﾞID
    ,更新日付
 FROM
     [H_発注F] WITH(NOLOCK)

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

