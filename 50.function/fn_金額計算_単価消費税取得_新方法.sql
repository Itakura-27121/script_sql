if exists (select * from dbo.sysobjects where id = object_id(N'[fn_金額計算_単価消費税取得_新方法]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_金額計算_単価消費税取得_新方法
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_金額計算_単価消費税取得_新方法(
     @monTanka         money
    ,@monTaxRate       money
    ,@numTaxKubun      int
    ,@numShoriKubun    int
)
RETURNS money
AS
/************************************************************************
 *  オブジェクト: [fn_金額計算_単価消費税取得_新方法]
 *  機能概要    : 単価消費税の計算を行う
 *  引数        : @monTanka         : 金額
 *              : @monTaxRate        : 消費税率
 *              : @numTaxKubun       : 税区分（0:外税 1:内税 2:非課税）
 *              : @numShoriKubun     : M_企業仕入先.消費税端数処理区分（0:切捨て 1:四捨五入 2:切上げ）
 *  戻り値      : 単価消費税
 *  備考        : 端数処理桁数は小数2位で固定
 *  更新履歴    : Rev24.8.28  V2A9-1064 半製品生産入力、調理工程表からメニューレシピ設定への遷移画面の表示方法統一対応 (s-1337) by 白水
 ************************************************************************/
BEGIN
    RETURN CASE @numTaxKubun
               --外税
               WHEN 0 THEN dbo.fn_CalculateHasuuDecimal((@monTanka * @monTaxRate) / 100, 3, @numShoriKubun)
               --内税
               WHEN 1 THEN @monTanka - dbo.fn_CalculateHasuuDecimal((@monTanka * 100) / (100 + @monTaxRate), 3, @numShoriKubun)
               --非課税
               ELSE 0
           END 
END
