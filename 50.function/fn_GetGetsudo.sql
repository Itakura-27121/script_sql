if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetGetsudo]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetGetsudo
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetGetsudo(
     @vcrDate varchar(10)
    ,@intKessanbi int
    ,@intGetsudoFlg int
)
RETURNS varchar(10)

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetGetsudo
//  版数　　: 001
//  機能概要: 対象日付の月度の取得
//  引数　　: @vcrDate varchar(10)  : 対象日付
//  　　　　: @intKessanbi int      : 決算日(d)
//  　　　　: @intGetsudoFlg int    : 月度フラグ
//  戻り値　: 月度(yyyy/mm)
//  備考　　:
//  更新履歴: 2002/02/13 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrGetsudo varchar(7)    --月度

    IF @intGetsudoFlg = 0
    --月度フラグ = 開始月
        IF CONVERT(int,RIGHT(@vcrDate,2)) > @intKessanbi OR @intKessanbi = 99
            SET @vcrGetsudo = LEFT(@vcrDate,7)
        ELSE
            SET @vcrGetsudo = REPLACE(CONVERT(varchar(7),DATEADD(m,-1,LEFT(@vcrDate,7) + '/01')
                 ,120),'-','/')
    ELSE
    --月度フラグ = 終了月
        IF CONVERT(int,RIGHT(@vcrDate,2)) <= @intKessanbi
            SET @vcrGetsudo = LEFT(@vcrDate,7)
        ELSE
            SET @vcrGetsudo = REPLACE(CONVERT(varchar(7),DATEADD(m,1,LEFT(@vcrDate,7) + '/01')
                 ,120),'-','/')

    RETURN @vcrGetsudo

END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

