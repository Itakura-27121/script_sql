if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetTenpoShiireTanka]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetTenpoShiireTanka
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetTenpoShiireTanka(
    @monHonbuTannka     MONEY
    , @monTenpoTannka   MONEY
    , @numTankaFlag     NUMERIC(1, 0)
    , @upRate           MONEY
    , @upMoney          MONEY
    , @numShoriKubun    NUMERIC(1, 0)
    , @numKetasu        NUMERIC(1, 0)
)
RETURNS MONEY
AS
/************************************************************************
 *  オブジェクト    : ユーザー定義関数
 *  関数名          : dbo.fn_GetTenpoShiireTanka
 *  機能概要        : 店舗仕入単価を取得する
 *  引数            : monHonbuTannka : 本部単価
 *                  : monTenpoTannka : 店舗単価
 *                  : numTankaFlag   : 店舗単価適用ﾌﾗｸﾞ(0:適用しない 1:適用する)
 *                  : upRate         : UP率
 *                  : upMoney        : UP額
 *                  : numShoriKubun  : 処理区分(1:切捨て 2:四捨五入 3:切り上げ)
 *                  : numKetasu      : 処理桁数(1:0円 2:小数第一 3:小数第二)
 *  戻値            : 計算後単価
 *  備考            : 
 *  更新履歴        : Rev 11.10.14 新規作成 by 鈴木
 ************************************************************************/
BEGIN
    IF @numTankaFlag = 0
        RETURN @monHonbuTannka
    
    DECLARE @monTannka MONEY
    IF @upRate Is Null OR @upMoney Is Null
        RETURN @monTenpoTannka
    ELSE
        SET @monTannka = (@monHonbuTannka * @upRate) + @upMoney
    
    RETURN CASE IsNull(@numShoriKubun, 2)
                WHEN 1 THEN CASE IsNull(@numKetasu, 3) WHEN 1 THEN Floor(@monTannka      )
                                                       WHEN 2 THEN Floor((@monTannka)*10 )/10
                                                       ELSE        Floor((@monTannka)*100)/100 END
                WHEN 2 THEN CASE IsNull(@numKetasu, 3) WHEN 1 THEN Round((@monTannka)    , 0)
                                                       WHEN 2 THEN Round(((@monTannka)*10) , 0)/10
                                                       ELSE        Round(((@monTannka)*100), 0)/100 END
                ELSE        CASE IsNull(@numKetasu, 3) WHEN 1 THEN Ceiling(@monTannka    )
                                                       WHEN 2 THEN Ceiling((@monTannka)*10 )/10
                                                       ELSE        Ceiling((@monTannka)*100)/100 END
            END 

END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

