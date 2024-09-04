if exists (select * from dbo.sysobjects where id = object_id(N'[fn_金額計算_小数端数処理]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_金額計算_小数端数処理
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_金額計算_小数端数処理(
     @monKingaku       money
    ,@numKetasu        int
    ,@numShoriKubun    int
)
RETURNS money
AS
/************************************************************************
 *  オブジェクト: [fn_金額計算_小数端数処理]
 *  機能概要    : 金額計算に用いる小数桁の端数処理
 *  引数        : @monKingaku     : 金額
 *              : @numKetasu      : 処理桁数(1:1円 2:小数第１位 3:小数第２位)
 *              : @numShoriKubun  : 処理区分(0:切捨て 1:四捨五入 2:切り上げ)
 *  戻り値      : 端数処理後金額
 *  備考        : 
 *  更新履歴    : Rev19.3.18 No.18_015 軽減税率対応(s-57) 新規作成 by 鈴木
'*              : Rev 24.8.9   V2A9-1064 半製品生産入力、調理工程表からメニューレシピ設定への遷移画面の表示方法統一対応 (s-1337) by 白水
 ************************************************************************/
BEGIN

    IF @numShoriKubun = 0
    BEGIN
        --切り捨て
        IF @numKetasu = 2
            RETURN Sign(@monKingaku) * (Floor(Abs(@monKingaku) * 10 ) / 10 )
        ELSE IF @numKetasu = 3
            RETURN Sign(@monKingaku) * (Floor(Abs(@monKingaku) * 100) / 100)
        ELSE
            RETURN Sign(@monKingaku) *  Floor(Abs(@monKingaku)      )
    END
    ELSE IF @numShoriKubun = 2
    BEGIN
        --切り上げ
        IF @numKetasu = 2
            RETURN Sign(@monKingaku) * (Ceiling(Abs(@monKingaku) * 10 ) / 10 )
        ELSE IF @numKetasu = 3
            RETURN Sign(@monKingaku) * (Ceiling(Abs(@monKingaku) * 100) / 100)
        ELSE
            RETURN Sign(@monKingaku) *  Ceiling(Abs(@monKingaku)      )
    END
    ELSE
    BEGIN
        --四捨五入
        IF @numKetasu = 2
            RETURN Sign(@monKingaku) * ROUND(Abs(@monKingaku), 1)
        ELSE IF @numKetasu = 3
            RETURN Sign(@monKingaku) * ROUND(Abs(@monKingaku), 2)
        ELSE
            RETURN Sign(@monKingaku) * ROUND(Abs(@monKingaku), 0)
    END

   RETURN CAST(0 AS MONEY)

END
