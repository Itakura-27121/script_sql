SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_GetTimes
GO

/*CREATE FUNCTION …*/
CREATE  FUNCTION dbo.fn_GetTimes(
	@pStartTime nvarchar(5),@pEndTime nvarchar(5))
returns numeric(4,2)
as
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: dbo.fn_GetTimes
//  版数		: 001
//  機能概要		: 時間差(時間単位)を計算
//  引数		: @pStartTime:出勤時間,@pEndTime:退勤時間
//  戻り値		: 出勤時間～退勤時間差
//  備考		: 
//  更新履歴　		: 2002/01/18 Rev1.0.0 by 西村
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
	declare @Times numeric(4,2)
	SET @Times = 0

	/* 出勤時間・退勤時間が引数に設定されている時 */
	IF @pStartTime <> '99:99' AND @pStartTime <> '' AND @pStartTime <> NULL AND
		@pEndTime <> '99:99'  AND @pEndTime <> '' AND @pEndTime <> NULL
	    BEGIN
		IF @pStartTime = @pEndTime
		    BEGIN
			SET @Times = 24
		    END	
		/* 日をまわっていない時 */
		ELSE IF @pStartTime < @pEndTime
		    BEGIN
			/* 出勤時間='00:00'の時 */
			IF @pStartTime = '00:00'
			    BEGIN
				SET @Times = 
					(CONVERT( numeric,DATEDIFF(Minute,'00:01',@pEndTime)) + 1) / 60 
			    END
			/* 出勤時間<>'00:00'の時 */
			ELSE
			    BEGIN
				SET @Times = 
					(CONVERT( numeric,DATEDIFF(Minute,@pStartTime,@pEndTime))) / 60 
			    END
		    END
		/* 日をまわった時 */
		ELSE
		    BEGIN
			/* 退勤時間='00:00'の時 */
			IF @pEndTime = '00:00'
			    BEGIN
				SET @Times = 
					(CONVERT( numeric,DATEDIFF(Minute,@pStartTime,'23:59')) + 1) / 60 
			    END
			/* 退勤時間<>'00:00'の時 */
			ELSE
			    BEGIN
				SET @Times = 
					(CONVERT( numeric,DATEDIFF(Minute,@pStartTime,'23:59')) + 1) / 60 
					+ (CONVERT( numeric,DATEDIFF(Minute,'00:01',@pEndTime)) + 1) / 60 
			    END
		    END
	    END

	RETURN @Times
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

