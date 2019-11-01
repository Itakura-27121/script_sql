if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetGetsudoShimebi]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetGetsudoShimebi
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetGetsudoShimebi(
     @vcrDate varchar(7)
    ,@intShimebi int
    ,@intGetsudoFlg int
)
RETURNS varchar(10)

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetGetsudoShimebi
//  版数　　: 001
//  機能概要: 月度より対象日付の締日(決算日)の取得
//  引数　　: @vcrDate varchar(7)   : 対象月度
//  　　　　: @intShimebi int       : 締日(d)
//  　　　　: @intGetsudoFlg int    : 月度フラグ
//  戻り値　: 締日(yyyy/mm/dd)
//  備考　　:
//  更新履歴: 2002/02/13 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrShimebi varchar(10)    /* 締め日(yyyy/mm/dd) */

    IF @intShimebi = 99
    BEGIN
    /* 月末 */
        SET @vcrShimebi = @vcrDate + '/01'
        SET @vcrShimebi = REPLACE(CONVERT(varchar(10),DATEADD(d,-1,DATEADD(m,1,CONVERT(datetime,@vcrShimebi)))
            ,120),'-','/')
    END
    ELSE
    BEGIN
    /* その他 */
        IF @intGetsudoFlg = 0
            SET @vcrShimebi = REPLACE(CONVERT(varchar(10),DATEADD(m,1,CONVERT(datetime,@vcrDate + '/'
                 + RIGHT('0' + CONVERT(varchar(2),@intShimebi),2))),120),'-','/')
        ELSE
            SET @vcrShimebi = @vcrDate + '/' + RIGHT('0' + CONVERT(varchar(2),@intShimebi),2)
    END

    RETURN @vcrShimebi
END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

