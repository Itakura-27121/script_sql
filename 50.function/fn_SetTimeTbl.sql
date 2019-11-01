SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_SetTimeTbl
GO

/*CREATE FUNCTION */
CREATE  FUNCTION dbo.fn_SetTimeTbl(
	@pStartTime nvarchar(5),@pEndTime nvarchar(5)
	,@pBStartTime1 nvarchar(5),@pBEndTime1 nvarchar(5)
	,@pBStartTime2 nvarchar(5),@pBEndTime2 nvarchar(5)
	,@pBStartTime3 nvarchar(5),@pBEndTime3 nvarchar(5)
	,@pFlg0 nvarchar(1),@pFlg1 nvarchar(1),@pTimeTbl nvarchar(96)
)
returns nvarchar(96)
as
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: dbo.fn_SetTimeTbl
//  版数		: 001
//  機能概要	: ﾀｲﾑﾃｰﾌﾞﾙをｾｯﾄ
//  引数		: @pStartTime:出勤時間,@pEndTime:退勤時間
//      		: @pBStartTime1～3:休憩開始時間1～3,@pBEndTime1～3:休憩終了時間1～3
//      		: @pFlg0:ﾀｲﾑﾃｰﾌﾞﾙの値0の設定値
//      		: @pFlg1:ﾀｲﾑﾃｰﾌﾞﾙの値1の設定値
//      		: @pTimeTbl:ﾀｲﾑﾃｰﾌﾞﾙ(96個の文字列)
//  戻り値		: ﾀｲﾑﾃｰﾌﾞﾙ(96個の文字列)
//  備考		: 
//  更新履歴　	: 2002/01/28 Rev1.0.0 by 西村
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
	declare @TimeTbl 	nvarchar(97)
	declare @Idx 		int	
	SET @TimeTbl = ''

	/* ﾀｲﾑﾃｰﾌﾞﾙｸﾘｱ */
	IF @pStartTime = '99:99' OR @pStartTime = '' OR @pStartTime IS NULL OR
			@pEndTime = '99:99' OR @pEndTime = '' OR @pEndTime IS NULL
		BEGIN
			SET @Idx = 0			
			WHILE @Idx < 96	
				BEGIN
					SET @TimeTbl = @TimeTbl + '0'
					SET @Idx = @Idx + 1
				END
		END
	/* 出勤時間・退勤時間が引数に設定されている時 */
	ELSE
	    BEGIN
			/*------------------------------*/
			/*出勤時間 ～ 退勤時間			*/
			/*------------------------------*/
			/*出勤時間 = 退勤時間の時*/
			IF @pStartTime = @pEndTime
				BEGIN
					SET @Idx = 0
					WHILE @Idx < 96	
						BEGIN
							IF substring(@pTimeTbl,@Idx + 1,1) = '0'
								BEGIN
									SET @TimeTbl = @TimeTbl + @pFlg0
								END
							ELSE
								BEGIN
									SET @TimeTbl = @TimeTbl + @pFlg1
								END
							SET @Idx = @Idx + 1
						END
				END
			/*出勤時間 <> 退勤時間の時*/
			ELSE
				BEGIN
					SET @Idx = CONVERT(numeric,substring(@pStartTime,1,2)) * 4 
								+ CONVERT(numeric,substring(@pStartTime,4,2)) / 15 + 1
					SET @TimeTbl = @pTimeTbl
					WHILE @Idx <> CONVERT(numeric,substring(@pEndTime,1,2)) * 4 
								+ CONVERT(numeric,substring(@pEndTime,4,2)) / 15 + 1	
						BEGIN
							IF substring(@TimeTbl,@Idx,1) = '0'
								BEGIN
									SET @TimeTbl = left(@TimeTbl,@Idx - 1) + @pFlg0
														+ right(@TimeTbl,96 - @Idx)
								END
							ELSE
								BEGIN
									SET @TimeTbl = left(@TimeTbl,@Idx - 1) + @pFlg1 
														+ right(@TimeTbl,96 - @Idx)
								END
							IF @Idx = 96 
								BEGIN
									SET @Idx = 1
								END	
							ELSE
								BEGIN
									SET @Idx = @Idx + 1
								END	
						END
				END
			/*-------------------------------*/
			/*休憩開始1時間が設定されている時*/
			/*-------------------------------*/
			IF @pBStartTime1 <> '' AND @pBStartTime1 <> '99:99' AND @pBStartTime1 IS NOT NULL
				BEGIN
					SET @Idx = CONVERT(numeric,substring(@pBStartTime1,1,2)) * 4 
								+ CONVERT(numeric,substring(@pBStartTime1,4,2)) / 15 + 1
					WHILE @Idx <> CONVERT(numeric,substring(@pBEndTime1,1,2)) * 4 
								+ CONVERT(numeric,substring(@pBEndTime1,4,2)) / 15 + 1	
						BEGIN
							SET @TimeTbl = left(@TimeTbl,@Idx - 1) + '0' 
												+ right(@TimeTbl,96 - @Idx)
							IF @Idx = 96 
								BEGIN
									SET @Idx = 1
								END	
							ELSE
								BEGIN
									SET @Idx = @Idx + 1
								END	
						END
				END
			/*-------------------------------*/
			/*休憩開始2時間が設定されている時*/
			/*-------------------------------*/
			IF @pBStartTime2 <> '' AND @pBStartTime2 <> '99:99' AND @pBStartTime2 IS NOT NULL
				BEGIN
					SET @Idx = CONVERT(numeric,substring(@pBStartTime2,1,2)) * 4 
								+ CONVERT(numeric,substring(@pBStartTime2,4,2)) / 15 + 1
					WHILE @Idx <> CONVERT(numeric,substring(@pBEndTime2,1,2)) * 4 
								+ CONVERT(numeric,substring(@pBEndTime2,4,2)) / 15 + 1	
						BEGIN
							SET @TimeTbl = left(@TimeTbl,@Idx - 1) + '0' 
												+ right(@TimeTbl,96 - @Idx)
							IF @Idx = 96 
								BEGIN
									SET @Idx = 1
								END	
							ELSE
								BEGIN
									SET @Idx = @Idx + 1
								END	
						END
				END
			/*-------------------------------*/
			/*休憩開始3時間が設定されている時*/
			/*-------------------------------*/
			IF @pBStartTime3 <> '' AND @pBStartTime3 <> '99:99' AND @pBStartTime3 IS NOT NULL
				BEGIN
					SET @Idx = CONVERT(numeric,substring(@pBStartTime3,1,2)) * 4
								+ CONVERT(numeric,substring(@pBStartTime3,4,2)) / 15 + 1
					WHILE @Idx <> CONVERT(numeric,substring(@pBEndTime3,1,2)) * 4 
								+ CONVERT(numeric,substring(@pBEndTime3,4,2)) / 15 + 1	
						BEGIN
							SET @TimeTbl = left(@TimeTbl,@Idx - 1) + '0' 
												+ right(@TimeTbl,96 - @Idx)
							IF @Idx = 96 
								BEGIN
									SET @Idx = 1
								END	
							ELSE
								BEGIN
									SET @Idx = @Idx + 1
								END	
						END
				END
		END
	RETURN @TimeTbl
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

