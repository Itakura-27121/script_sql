if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetWeekCd]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetWeekCd
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetWeekCd(
     @vcrDate varchar(10)
    ,@intWeekFirst int
    ,@vcrWeekDay varchar(5)
    ,@intKessanTsuki int
    ,@intKessanbi int
    ,@intNendoFlg int
    ,@intGetsudoFlg int
)
RETURNS int

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetWeekCd
//  版数　　: 001
//  機能概要: 週CDを返す
//  引数　　: @vcrDate varchar(10)   :対象日付(yyyy/mm/dd)
//  　　　　: @intWeekFirst int      :週初曜日
//  　　　　: @vcrWeekDay varchar(5) :週初日(mm/dd)
//  　　　　: @intKessanTsuki int    :決算月
//  　　　　: @intKessanbi int       :決算日
//  　　　　: @intNendoFlg int       :年度ﾌﾗｸﾞ
//  　　　　: @intGetsudoFlg int     :月度ﾌﾗｸﾞ
//  戻り値　: 週CD int
//  備考　　:
//  更新履歴: 2002/03/15 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrFirstDay varchar(10)        --1週目開始日
    DECLARE @vcrGetsudo  varchar(7)         --月度
    DECLARE @vcrNendo  varchar(4)           --年度
    DECLARE @intSyuuCd int                  --週CD
    DECLARE @intYoubi int                   --曜日CD
    DECLARE @vcrTempDay varchar(10)         --日付用ワーク
    DECLARE @vcrTempWeekDay varchar(10)     --日付用ワーク
    DECLARE @intWork int                    --ワーク
                                            
    --年度初を取得
    SET @vcrFirstDay = dbo.fn_GetNendoKaishi(@vcrDate,@intWeekFirst,@vcrWeekDay)

    --月度取得
    SET @vcrTempWeekDay = LEFT(@vcrFirstDay,4) + '/' + @vcrWeekDay
    IF @vcrFirstDay > @vcrTempWeekDay
        SET @vcrTempWeekDay = REPLACE(CONVERT(varchar(10),DATEADD(yyyy,1,@vcrTempWeekDay),120)
            ,'-','/')
    SET @vcrGetsudo = dbo.fn_GetGetsudo(@vcrTempWeekDay,@intKessanbi,@intGetsudoFlg)

    --年度取得
    SET @vcrNendo = dbo.fn_GetNendo(@vcrGetsudo,@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg)		         
    
    --日付の間隔を取得
    SET @intSyuuCd = DATEDIFF(d,CONVERT(datetime,@vcrFirstDay),CONVERT(datetime,@vcrDate))/7 + 1        

	RETURN CONVERT(int,CONVERT(varchar(4),@vcrNendo) + RIGHT('0' 
        + CONVERT(varchar(2),@intSyuuCd),2))
END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


