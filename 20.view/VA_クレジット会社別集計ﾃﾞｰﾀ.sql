if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_クレジット会社別集計ﾃﾞｰﾀ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VA_クレジット会社別集計ﾃﾞｰﾀ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VA_クレジット会社別集計ﾃﾞｰﾀ]
 *  備考        : A_日別ｸﾚｼﾞｯﾄ売上F をメインとし、マスタ情報を追加したビュー。
 *  更新履歴    : Rev 22.11.24  V2A9-372 クレジット会社別、金券別の売上データダウンロード機能追加（s-1163） by 中間
 ************************************************************************/

CREATE VIEW VA_クレジット会社別集計ﾃﾞｰﾀ

AS

SELECT
    [A_日別ｸﾚｼﾞｯﾄ売上F].[企業CD]
    , [M_企業].[企業名称] AS 企業名
    , [M_店舗].[業態CD]
    , [M_業態].[業態名称]
    , [M_店舗].[地区CD]
    , [M_地区].[地区名称]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[店舗CD] AS ASPIT店舗CD
    , CASE 
        WHEN [M_店舗詳細].[自社管理店舗CD] = 0 
            THEN [A_日別ｸﾚｼﾞｯﾄ売上F].[店舗CD] 
        ELSE [M_店舗詳細].[自社管理店舗CD] 
        END 自社店舗CD
    , [M_店舗].[店舗名称] AS 店舗名
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[売上日]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[ｸﾚｼﾞｯﾄ会社CD]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[ｸﾚｼﾞｯﾄ会社名称]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[件数]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[金額]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[キャンセル件数]
    , [A_日別ｸﾚｼﾞｯﾄ売上F].[キャンセル金額] 
FROM
    [A_日別ｸﾚｼﾞｯﾄ売上F] WITH (NOLOCK) 
    INNER JOIN [M_企業] WITH (NOLOCK) 
        ON [M_企業].[企業CD] = [A_日別ｸﾚｼﾞｯﾄ売上F].[企業CD] 
    INNER JOIN [M_店舗] WITH (NOLOCK) 
        ON [M_店舗].[企業CD] = [A_日別ｸﾚｼﾞｯﾄ売上F].[企業CD] 
        AND [M_店舗].[店舗CD] = [A_日別ｸﾚｼﾞｯﾄ売上F].[店舗CD] 
    INNER JOIN [M_業態] WITH (NOLOCK) 
        ON [M_業態].[企業CD] = [M_店舗].[企業CD] 
        AND [M_業態].[業態CD] = [M_店舗].[業態CD] 
    INNER JOIN [M_地区] WITH (NOLOCK) 
        ON [M_地区].[企業CD] = [M_店舗].[企業CD] 
        AND [M_地区].[地区CD] = [M_店舗].[地区CD] 
    LEFT JOIN [M_店舗詳細] WITH (NOLOCK) 
        ON [M_店舗詳細].[企業CD] = [M_店舗].[企業CD] 
        AND [M_店舗詳細].[店舗CD] = [M_店舗].[店舗CD]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

