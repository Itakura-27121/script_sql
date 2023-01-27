IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_在庫ダウンロード_食材税抜金額]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_在庫ダウンロード_食材税抜金額]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_在庫ダウンロード_食材税抜金額](
     @monTanka                   AS MONEY
    ,@monQuantity                AS MONEY
    ,@numKingaku                 AS NUMERIC(12, 0)
    ,@varDate                    AS VARCHAR(10)
    ,@varNewShiireStartDate      AS VARCHAR(10)
    ,@varOldNewTaxKubunStartDate AS VARCHAR(10)
    ,@varNewNewTaxKubunStartDate AS VARCHAR(10)
    ,@numOldOldTaxKubun          AS NUMERIC(1, 0)
    ,@numOldNewTaxKubun          AS NUMERIC(1, 0)
    ,@numNewOldTaxKubun          AS NUMERIC(1, 0)
    ,@numNewNewTaxKubun          AS NUMERIC(1, 0)
    ,@numOldTaxRateKubun         AS NUMERIC(1, 0)
    ,@numNewTaxRateKubun         AS NUMERIC(1, 0)
    ,@numOldShoriKubun           AS NUMERIC(1, 0)
    ,@numNewShoriKubun           AS NUMERIC(1, 0)
    ,@varNewTaxRateStartDate     AS VARCHAR(10)
    ,@monOldStandardTaxRate      AS MONEY
    ,@monNewStandardTaxRate      AS MONEY
    ,@monOldReducedTaxRate       AS MONEY
    ,@monNewReducedTaxRate       AS MONEY
)
RETURNS NUMERIC(12, 0)
AS
/************************************************************************
 *  オブジェクト: [fn_在庫ダウンロード_食材税抜金額]
 *  機能概要    : 在庫ダウンロード専用機能・食材税抜金額の算出処理
 *  引数        : @monTanka                     : 単価
 *              : @monQuantity                  : 数量
 *              : @numKingaku                   : 金額
 *              : @varDate                      : 年月日
 *              : @varNewShiireStartDate        : VG_在庫DL_企業店舗食材.新仕入先開始日
 *              : @varOldNewTaxKubunStartDate   : VG_在庫DL_企業店舗食材.旧新消費税区分開始日
 *              : @varNewNewTaxKubunStartDate   : VG_在庫DL_企業店舗食材.新新消費税区分開始日
 *              : @numOldOldTaxKubun            : VG_在庫DL_企業店舗食材.旧旧消費税区分
 *              : @numOldNewTaxKubun            : VG_在庫DL_企業店舗食材.旧新消費税区分
 *              : @numNewOldTaxKubun            : VG_在庫DL_企業店舗食材.新旧消費税区分
 *              : @numNewNewTaxKubun            : VG_在庫DL_企業店舗食材.新新消費税区分
 *              : @numOldTaxRateKubun           : VG_在庫DL_企業店舗食材.旧消費税率区分
 *              : @numNewTaxRateKubun           : VG_在庫DL_企業店舗食材.新消費税率区分
 *              : @numOldShoriKubun             : VG_在庫DL_企業店舗食材.旧消費税端数処理区分
 *              : @numNewShoriKubun             : VG_在庫DL_企業店舗食材.新消費税端数処理区分
 *              : @varNewTaxRateStartDate       : M_ｺﾝﾄﾛｰﾙ.新消費税開始日
 *              : @monOldStandardTaxRate        : M_ｺﾝﾄﾛｰﾙ.旧消費税率
 *              : @monNewStandardTaxRate        : M_ｺﾝﾄﾛｰﾙ.新消費税率
 *              : @monOldReducedTaxRate         : M_ｺﾝﾄﾛｰﾙ.旧軽減税率
 *              : @monNewReducedTaxRate         : M_ｺﾝﾄﾛｰﾙ.新軽減税率
 *  戻り値      : 食材税抜金額
 *  備考        : M_在庫ｺﾝﾄﾛｰﾙ.税込食材単価金額表示区分=2の時に呼び出す前提
 *              : 単価を消費税端数処理区分に従って小数２桁に丸めた後、
 *              : 金額＝ROUND(単価×数量, 0)で求める
 *  更新履歴    : Rev 23.1.13   V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 ************************************************************************/
BEGIN
    RETURN  CASE WHEN (CASE WHEN @varDate >= @varNewShiireStartDate
                       THEN (CASE WHEN @varDate >= @varNewNewTaxKubunStartDate THEN @numNewNewTaxKubun ELSE @numNewOldTaxKubun END)
                       ELSE (CASE WHEN @varDate >= @varOldNewTaxKubunStartDate THEN @numOldNewTaxKubun ELSE @numOldOldTaxKubun END)
                       END) = 1
            THEN ROUND((CASE WHEN (CASE WHEN @varDate >= @varNewShiireStartDate THEN @numNewTaxRateKubun ELSE @numOldTaxRateKubun END) = 1
                        THEN dbo.fn_金額計算_小数端数処理((@monTanka * 100) / (100 + (CASE WHEN @varDate >= @varNewTaxRateStartDate THEN @monNewStandardTaxRate ELSE @monOldStandardTaxRate END)), 3, (CASE WHEN @varDate >= @varNewShiireStartDate THEN @numNewShoriKubun ELSE @numOldShoriKubun END))
                        ELSE dbo.fn_金額計算_小数端数処理((@monTanka * 100) / (100 + (CASE WHEN @varDate >= @varNewTaxRateStartDate THEN @monNewReducedTaxRate  ELSE @monOldReducedTaxRate  END)), 3, (CASE WHEN @varDate >= @varNewShiireStartDate THEN @numNewShoriKubun ELSE @numOldShoriKubun END))
                        END) * @monQuantity, 0)
            ELSE @numKingaku
            END
END

GO
