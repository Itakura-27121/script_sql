if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_スマレジ_日次締情報]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_スマレジ_日次締情報]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_スマレジ_日次締情報]
 *  備考        : 
 *  更新履歴    : Rev 22.3.25  No.353 スマレジ売上データエラーについて(登録件数制御の対応)(help-7667) 新規作成 井上
 ************************************************************************/

CREATE VIEW VA_スマレジ_日次締情報

AS

SELECT
     [契約ID]
    ,[締め日]
    ,[店舗ID]
    ,SUM(ISNULL([総売上], 0)) AS [総売上]
    ,SUM(ISNULL([純売上(税抜)], 0)) AS [純売上(税抜)]
    ,SUM(ISNULL([内税対象額], 0)) AS [内税対象額]
    ,SUM(ISNULL([内税額], 0)) AS [内税額]
    ,SUM(ISNULL([外税対象額], 0)) AS [外税対象額]
    ,SUM(ISNULL([外税額], 0)) AS [外税額]
    ,SUM(ISNULL([消費税合計], 0)) AS [消費税合計]
    ,SUM(ISNULL([非課税対象額], 0)) AS [非課税対象額]
    ,SUM(ISNULL([通常取引数], 0)) AS [通常取引数]
    ,SUM(ISNULL([釣銭準備金], 0)) AS [釣銭準備金]
    ,SUM(ISNULL([入金], 0)) AS [入金]
    ,SUM(ISNULL([出金], 0)) AS [出金]
    ,SUM(ISNULL([計算現金残高], 0)) AS [計算現金残高]
    ,SUM(ISNULL([現金過不足], 0)) AS [現金過不足]
    ,SUM(ISNULL([銀行預入金], 0)) AS [銀行預入金]
    ,SUM(ISNULL([繰越準備金], 0)) AS [繰越準備金]
    ,SUM(ISNULL([1万円札], 0)) AS [1万円札]
    ,SUM(ISNULL([5千円札], 0)) AS [5千円札]
    ,SUM(ISNULL([2千円札], 0)) AS [2千円札]
    ,SUM(ISNULL([千円札], 0)) AS [千円札]
    ,SUM(ISNULL([500円玉], 0)) AS [500円玉]
    ,SUM(ISNULL([100円玉], 0)) AS [100円玉]
    ,SUM(ISNULL([50円玉], 0)) AS [50円玉]
    ,SUM(ISNULL([10円玉], 0)) AS [10円玉]
    ,SUM(ISNULL([5円玉], 0)) AS [5円玉]
    ,SUM(ISNULL([1円玉], 0)) AS [1円玉]
 FROM
        [A_スマレジ_日次締情報] WITH(NOLOCK)
 GROUP BY 
        [契約ID],[締め日],[店舗ID]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

