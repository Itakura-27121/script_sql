if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_スマレジ_日次締情報_税率内訳リスト]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_スマレジ_日次締情報_税率内訳リスト]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_スマレジ_日次締情報_税率内訳リスト]
 *  備考        : 
 *  更新履歴    : Rev 22.3.25  No.353 スマレジ売上データエラーについて(登録件数制御の対応)(help-7667) 新規作成 井上
 ************************************************************************/

CREATE VIEW VA_スマレジ_日次締情報_税率内訳リスト

AS

SELECT
     [契約ID]
    ,[締め日]
    ,[店舗ID]
    ,[税率]
    ,SUM(ISNULL([消費税合計], 0)) AS [消費税合計]
    ,SUM(ISNULL([消費税対象合計], 0)) AS [消費税対象合計]
 FROM
        [A_スマレジ_日次締情報_税率内訳リスト] WITH(NOLOCK)
 GROUP BY 
        [契約ID],[締め日],[店舗ID],[税率]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

