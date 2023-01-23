IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_在庫ダウンロード_メニュー税抜金額]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_在庫ダウンロード_メニュー税抜金額]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_在庫ダウンロード_メニュー税抜金額](
     @monTanka                  AS MONEY
    ,@monQuantity               AS MONEY
    ,@numKingaku                AS NUMERIC(12, 0)
    ,@varDate                   AS VARCHAR(10)
    ,@varNewReservationDate     AS VARCHAR(10)
    ,@numOldTaxKubun            AS NUMERIC(1, 0)
    ,@numNewTaxKubun            AS NUMERIC(1, 0)
    ,@numOldTaxRateKubun        AS NUMERIC(1, 0)
    ,@numNewTaxRateKubun        AS NUMERIC(1, 0)
    ,@varNewTaxRateStartDate    AS VARCHAR(10)
    ,@monOldStandardTaxRate     AS MONEY
    ,@monNewStandardTaxRate     AS MONEY
    ,@monOldReducedTaxRate      AS MONEY
    ,@monNewReducedTaxRate      AS MONEY
)
RETURNS NUMERIC(12, 0)
AS
/************************************************************************
 *  オブジェクト: [fn_在庫ダウンロード_メニュー税抜金額]
 *  機能概要    : 在庫ダウンロード専用機能・メニュー税抜金額の算出処理
 *  引数        : @monTanka                 : 単価
 *              : @monQuantity              : 数量
 *              : @numKingaku               : 金額
 *              : @varDate                  : 年月日
 *              : @varNewReservationDate    : VG_在庫DL_企業店舗ﾒﾆｭｰ.新予約日
 *              : @numOldTaxKubun           : VG_在庫DL_企業店舗ﾒﾆｭｰ.消費税区分
 *              : @numNewTaxKubun           : VG_在庫DL_企業店舗ﾒﾆｭｰ.新消費税区分
 *              : @numOldTaxRateKubun       : VG_在庫DL_企業店舗ﾒﾆｭｰ.消費税率区分
 *              : @numNewTaxRateKubun       : VG_在庫DL_企業店舗ﾒﾆｭｰ.新消費税率区分
 *              : @varNewTaxRateStartDate   : M_ｺﾝﾄﾛｰﾙ.新消費税開始日
 *              : @monOldStandardTaxRate    : M_ｺﾝﾄﾛｰﾙ.旧消費税率
 *              : @monNewStandardTaxRate    : M_ｺﾝﾄﾛｰﾙ.新消費税率
 *              : @monOldReducedTaxRate     : M_ｺﾝﾄﾛｰﾙ.旧軽減税率
 *              : @monNewReducedTaxRate     : M_ｺﾝﾄﾛｰﾙ.新軽減税率
 *  戻り値      : メニュー税抜金額
 *  備考        : M_在庫ｺﾝﾄﾛｰﾙ.税込食材単価金額表示区分=2の時に呼び出す前提
 *  更新履歴    : Rev 23.1.13   V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 ************************************************************************/
BEGIN
    RETURN  CASE WHEN (CASE WHEN @varDate >= @varNewReservationDate THEN @numNewTaxKubun ELSE @numOldTaxKubun END) = 1
            THEN (CASE WHEN (CASE WHEN @varDate >= @varNewReservationDate THEN @numNewTaxRateKubun ELSE @numOldTaxRateKubun END) = 1
                  THEN ROUND(@monQuantity * (@monTanka * 100) / (100 + (CASE WHEN @varDate >= @varNewTaxRateStartDate THEN @monNewStandardTaxRate ELSE @monOldStandardTaxRate END)), 0)
                  ELSE ROUND(@monQuantity * (@monTanka * 100) / (100 + (CASE WHEN @varDate >= @varNewTaxRateStartDate THEN @monNewReducedTaxRate ELSE @monOldReducedTaxRate END)), 0)
                  END)
            ELSE @numKingaku
            END
END

GO
