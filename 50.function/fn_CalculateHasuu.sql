if exists (select * from dbo.sysobjects where id = object_id(N'[fn_CalculateHasuu]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_CalculateHasuu
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_CalculateHasuu(
    @monKingaku         MONEY
    , @numKetasu        NUMERIC(1, 0)
    , @numShoriKubun    NUMERIC(1, 0)
)
RETURNS MONEY
AS
/************************************************************************
 *  オブジェクト    : スカラー値関数
 *  関数名          : dbo.fn_CalculateHasuu
 *  機能概要        : 端数処理を行う
 *  引数            : monKingaku    : 金額
 *                  : numKetasu     : 処理桁数(1:1円 2:10円 3:100円)
 *                  : numShoriKubun : 処理区分(0:切捨て 1:四捨五入 2:切り上げ)
 *  戻値            : 端数処理後の値
 *  備考            : 
 *  更新履歴        : Rev 12.6.18 新規作成 by 田坂
 ************************************************************************/
BEGIN
    RETURN CASE @numShoriKubun
               WHEN 0 THEN CASE @numKetasu
                               WHEN 1 THEN Floor(@monKingaku)
                               WHEN 2 THEN Floor((@monKingaku)/10 )*10
                               ELSE        Floor((@monKingaku)/100)*100
                           END
               WHEN 1 THEN CASE @numKetasu
                               WHEN 1 THEN Round((@monKingaku), 0)
                               WHEN 2 THEN Round((@monKingaku),-1)
                               ELSE        Round((@monKingaku),-2)
                           END
               ELSE        CASE @numKetasu
                               WHEN 1 THEN Ceiling(@monKingaku)
                               WHEN 2 THEN Ceiling((@monKingaku)/10 )*10
                               ELSE        Ceiling((@monKingaku)/100)*100
                           END
               END 
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

