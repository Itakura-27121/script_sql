if exists (select * from dbo.sysobjects where id = object_id(N'[fn_金額計算_消費税額取得_旧方法]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_金額計算_消費税額取得_旧方法
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_金額計算_消費税額取得_旧方法(
     @monKingaku            money
    ,@monTaxRate            money
    ,@numTaxKubun           int
    ,@numKetasu             int
    ,@numShoriKubun         int
)
RETURNS bigint
AS
/************************************************************************
 *  オブジェクト: [fn_金額計算_消費税額取得_旧方法]
 *  機能概要    : 消費税額の計算を行う
 *  引数        : @monKingaku            : 金額
 *              : @monTaxRate            : 消費税率
 *              : @numTaxKubun           : 税区分（0:外税 1:内税 2:非課税）
 *              : @numKetasu             : M_企業仕入先.消費税端数桁数(1:1円 2:10円 3:100円)
 *              : @numShoriKubun         : M_企業仕入先.消費税端数処理区分（0:切捨て 1:四捨五入 2:切上げ）
 *  戻り値      : 消費税額
 *  備考        : 従来のASP機能と同様の計算方法
 *  更新履歴    : Rev19.3.18 No.18_015 軽減税率対応(s-57) 新規作成 by 鈴木
 ************************************************************************/
BEGIN
    IF @numTaxKubun = 0
    BEGIN
        --外税
        RETURN dbo.fn_金額計算_整数端数処理((@monKingaku * @monTaxRate) / 100, @numKetasu, @numShoriKubun)
    END
    ELSE IF @numTaxKubun = 1
    BEGIN
        --内税
        --※まず税抜金額を求め、税込金額からマイナスして返却
        RETURN dbo.fn_金額計算_整数端数処理(@monKingaku - ((@monKingaku * 100) / (100 + @monTaxRate)), @numKetasu, @numShoriKubun)
    END
    ELSE
    BEGIN
        --非課税
        RETURN 0
    END

    RETURN 0

END
