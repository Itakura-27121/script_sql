if exists (select * from dbo.sysobjects where id = object_id(N'[fn_金額計算_単価消費税取得]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_金額計算_単価消費税取得
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_金額計算_単価消費税取得(
     @monTanka         money
    ,@monTaxRate       money
    ,@numTaxKubun      int
    ,@numShoriKubun    int
)
RETURNS money
AS
/************************************************************************
 *  オブジェクト: [fn_金額計算_単価消費税取得]
 *  機能概要    : 単価消費税の計算を行う
 *  引数        : @monTanka         : 金額
 *              : @monTaxRate        : 消費税率
 *              : @numTaxKubun       : 税区分（0:外税 1:内税 2:非課税）
 *              : @numShoriKubun     : M_企業仕入先.消費税端数処理区分（0:切捨て 1:四捨五入 2:切上げ）
 *  戻り値      : 単価消費税
 *  備考        : 端数処理桁数は小数2位で固定
 *  更新履歴    : Rev19.3.18 No.18_015 軽減税率対応(s-57) 新規作成 by 鈴木
'*              : Rev 24.8.9   V2A9-1064 半製品生産入力、調理工程表からメニューレシピ設定への遷移画面の表示方法統一対応 (s-1337) by 白水
 ************************************************************************/
BEGIN
    IF @numTaxKubun = 0
    BEGIN
        --外税
        RETURN dbo.fn_金額計算_小数端数処理((@monTanka * @monTaxRate) / 100, 3, @numShoriKubun)
    END
    ELSE IF @numTaxKubun = 1
    BEGIN
        --内税（まず税抜単価を求め、税込単価からマイナスして返却）
		RETURN @monTanka - dbo.fn_金額計算_小数端数処理((@monTanka * 100) / (100 + @monTaxRate), 3, @numShoriKubun)
    END
    ELSE
    BEGIN
        --非課税
        RETURN CAST(0 AS MONEY)
    END

    RETURN CAST(0 AS MONEY)

END
