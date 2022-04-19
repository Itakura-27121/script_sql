if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_スマレジ_日次締情報_その他支払いリスト]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_スマレジ_日次締情報_その他支払いリスト]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_スマレジ_日次締情報_その他支払いリスト]
 *  備考        : 
 *  更新履歴    : Rev 13.7.29  No.353 スマレジ売上データエラーについて(登録件数制御の対応)(help-7667) 新規作成 井上
 ************************************************************************/

CREATE VIEW VA_スマレジ_日次締情報_その他支払いリスト

AS

SELECT
     [契約ID]
    ,[締め日]
    ,[店舗ID]
    ,[その他支払方法ID]
    ,SUM(ISNULL([金額], 0)) AS [金額]
 FROM
        [A_スマレジ_日次締情報_その他支払いリスト] WITH(NOLOCK)
 GROUP BY 
        [契約ID],[締め日],[店舗ID],[その他支払方法ID]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

