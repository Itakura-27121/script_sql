if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetShimebi]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetShimebi
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetShimebi(
     @vcrDate varchar(10)
    ,@intShimebi int
)
RETURNS varchar(10)

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetShimebi
//  版数　　: 001
//  機能概要: 対象日付の決算日の取得
//  引数　　: @vcrDate varchar(10)  : 対象日付
//  　　　　: @intShimebi int       : 締日(d)
//  戻り値　: 締日(yyyy/mm/dd)
//  備考　　:
//  更新履歴: 2002/02/13 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    IF @intShimebi = 99
    BEGIN
    /* 月末 */
        SET @vcrDate = LEFT(@vcrDate,7) + '/01'
        SET @vcrDate = REPLACE(CONVERT(varchar(10),DATEADD(d,-1,DATEADD(m,1,CONVERT(datetime,@vcrDate)))
            ,120),'-','/')
    END
    ELSE
    BEGIN
    /* その他 */
        IF CONVERT(int,RIGHT(@vcrDate,2)) > @intShimebi
            SET @vcrDate = REPLACE(CONVERT(varchar(10),DATEADD(m,1,LEFT(@vcrDate,7) + '/'
                 + RIGHT('0' + CONVERT(varchar(2),@intShimebi),2)),120),'-','/')
        ELSE
            SET @vcrDate = LEFT(@vcrDate,7) + '/' + RIGHT('0' + CONVERT(varchar(2),@intShimebi),2)
    END

    RETURN @vcrDate
END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

