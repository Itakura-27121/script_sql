if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetNendoHanni]') and OBJECTPROPERTY(id, N'IsTableFunction') = 1)
DROP FUNCTION fn_GetNendoHanni
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetNendoHanni(
     @intNendo int
    ,@intWeekFirst int
    ,@vcrWeekDay varchar(5)
    ,@intKessanTsuki int
    ,@intKessanbi int
    ,@intNendoFlg int
    ,@intGetsudoFlg int
)
RETURNS @GetNendoHanni TABLE (
     開始日 varchar(10)
    ,終了日 varchar(10)
)
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetNendoHanni
//  版数　　: 001
//  機能概要: 年度範囲を返す
//  引数　　: @vcrDate varchar(10)   :対象日付(yyyy/mm/dd)
//  　　　　: @intWeekFirst int      :週初曜日
//  　　　　: @vcrWeekDay varchar(5) :週初日(mm/dd)
//  　　　　: @intKessanTsuki int    :決算月
//  　　　　: @intKessanbi int       :決算日
//  　　　　: @intNendoFlg int       :年度ﾌﾗｸﾞ
//  　　　　: @intGetsudoFlg int     :月度ﾌﾗｸﾞ
//  戻り値　: 開始日 varchar(10)
//  　　　　: 終了日 varchar(10)
//  備考　　:
//  更新履歴: 2002/03/15 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrDate varchar(10)            --年度開始日
    DECLARE @vcrFirstDay varchar(10)        --年度開始日
    DECLARE @vcrEndDay varchar(10)          --年度終了日
                                            
    --年の設定
    IF @intKessanTsuki <> 12
        SET @intNendo = @intNendo + @intNendoFlg

    --年度開始日の仮設定
    SET @vcrDate = CONVERT(varchar(4),@intNendo) + '/' + @vcrWeekDay

    --年度開始日を取得
    SET @vcrFirstDay = dbo.fn_GetNendoKaishi(@vcrDate,@intWeekFirst,@vcrWeekDay)

    --翌年度開始日の仮設定
    SET @vcrDate = REPLACE(CONVERT(varchar(10),DATEADD(yyyy,1,@vcrDate),120),'-','/')

    --年度終了日を取得(翌年度開始日の前日)
    SET @vcrEndDay = dbo.fn_GetNendoKaishi(@vcrDate,@intWeekFirst,@vcrWeekDay)
    SET @vcrEndDay = REPLACE(CONVERT(varchar(10),DATEADD(d,-1,@vcrEndDay),120),'-','/')
       
    INSERT INTO @GetNendoHanni
    VALUES(@vcrFirstDay,@vcrEndDay)

    RETURN

END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


