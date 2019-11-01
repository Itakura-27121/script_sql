if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetNendoKaishi]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetNendoKaishi
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetNendoKaishi(
     @vcrDate varchar(10)
    ,@intWeekFirst int
    ,@vcrWeekDay varchar(5)
)
RETURNS varchar(10)

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetNendoKaishi
//  版数　　: 001
//  機能概要: 週CDを返す
//  引数　　: @vcrDate varchar(10)   :対象日付(yyyy/mm/dd)
//  　　　　: @intWeekFirst int      :週初曜日
//  　　　　: @vcrWeekDay varchar(5) :週初日(mm/dd)
//  戻り値　: 年度開始
//  備考　　:
//  更新履歴: 2002/03/15 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrFirstDay varchar(10)        --1週目開始日
    DECLARE @intYoubi int                   --曜日CD
    DECLARE @vcrTempDay varchar(10)         --日付用ワーク
    DECLARE @vcrTempWeekDay varchar(10)     --日付用ワーク
    DECLARE @intWork int                    --ワーク
                                            
    --週初日の曜日を取得
    SET @vcrTempWeekDay = REPLACE(CONVERT(varchar(10),DATEADD(yyyy,1 
        ,CONVERT(datetime,LEFT(@vcrDate,5) + @vcrWeekDay)),120),'-','/')
    SET @intYoubi = DATEPART(weekday,CONVERT(datetime,@vcrTempWeekDay))

    --週初曜日からの差を算出    
    IF (@intYoubi - @intWeekFirst) < 0 
		SET @intWork = @intYoubi - @intWeekFirst + 7
	ELSE
		SET @intWork = @intYoubi - @intWeekFirst

    --1週目開始日(仮)の設定
    SET @vcrTempDay = REPLACE(CONVERT(varchar(10),DATEADD(d,-@intWork
        ,CONVERT(datetime,@vcrTempWeekDay)),120),'-','/')

    IF @vcrTempDay > @vcrDate
    BEGIN
        --週初日の曜日を取得
        SET @vcrTempWeekDay = LEFT(@vcrDate,5) + @vcrWeekDay
        SET @intYoubi = DATEPART(weekday,CONVERT(datetime,@vcrTempWeekDay))

        --週初曜日からの差を算出    
        IF (@intYoubi - @intWeekFirst) < 0 
    		SET @intWork = @intYoubi - @intWeekFirst + 7
    	ELSE
    		SET @intWork = @intYoubi - @intWeekFirst    	

        --1週目開始日(仮)の設定
        SET @vcrTempDay = REPLACE(CONVERT(varchar(10),DATEADD(d,-@intWork
            ,CONVERT(datetime,@vcrTempWeekDay)),120),'-','/')
    
        IF @vcrTempDay <= @vcrDate 
            --1週目開始日の設定
            SET @vcrFirstDay = @vcrTempDay
        ELSE
        BEGIN
            --週初日の曜日を取得
            SET @vcrTempWeekDay = REPLACE(CONVERT(varchar(10),DATEADD(yyyy,-1 
                ,CONVERT(datetime,LEFT(@vcrDate,5) + @vcrWeekDay)),120),'-','/')
            SET @intYoubi = DATEPART(weekday,CONVERT(datetime,@vcrTempWeekDay))
              
            --週初曜日からの差を算出    
            IF (@intYoubi - @intWeekFirst) < 0 
				SET @intWork = @intYoubi - @intWeekFirst + 7
			ELSE
				SET @intWork = @intYoubi - @intWeekFirst

            --1週目開始日の設定
            SET @vcrFirstDay = REPLACE(CONVERT(varchar(10),DATEADD(d,-@intWork
                ,CONVERT(datetime,@vcrTempWeekDay)),120),'-','/')
        END
    END
    ELSE
        SET @vcrFirstDay = @vcrTempDay

    RETURN @vcrFirstDay

END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


