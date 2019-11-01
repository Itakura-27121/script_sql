if exists (select * from dbo.sysobjects where id = object_id(N'[fn_金額計算_消費税額取得_新方法]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_金額計算_消費税額取得_新方法
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_金額計算_消費税額取得_新方法(
     @monKingaku            money
    ,@monTaxRate            money
    ,@numTaxKubun           int
    ,@numShoriKubun         int
)
RETURNS bigint
AS
/************************************************************************
 *  オブジェクト: [fn_金額計算_消費税額取得_新方法]
 *  機能概要    : 消費税額の計算を行う
 *  引数        : @monKingaku            : 金額
 *              : @monTaxRate            : 消費税率
 *              : @numTaxKubun           : 税区分（0:外税 1:内税 2:非課税）
 *              : @numShoriKubun         : M_企業仕入先.消費税端数処理区分（0:切捨て 1:四捨五入 2:切上げ）
 *  戻り値      : 消費税額
 *  備考        : インボイス対応の計算方法
 *  更新履歴    : Rev19.3.18 No.18_015 軽減税率対応(s-57) 新規作成 by 鈴木
 ************************************************************************/
BEGIN
    IF @numTaxKubun = 0
    BEGIN
        --外税
        RETURN dbo.fn_金額計算_整数端数処理((@monKingaku * @monTaxRate) / 100, 1, @numShoriKubun)
    END
    ELSE IF @numTaxKubun = 1
    BEGIN
        --内税
        RETURN dbo.fn_金額計算_整数端数処理((@monKingaku * @monTaxRate) / (100 + @monTaxRate), 1, @numShoriKubun)
    END
    ELSE
    BEGIN
        --非課税
        RETURN 0
    END

    RETURN 0

END
