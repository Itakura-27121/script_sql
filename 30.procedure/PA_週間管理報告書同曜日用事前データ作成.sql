if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_週間管理報告書同曜日用事前データ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_週間管理報告書同曜日用事前データ作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PA_週間管理報告書同曜日用事前データ作成
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_週間管理報告書同曜日用事前データ作成
 *	機能概要	: 週間管理報告書用ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	備考		: 
 *	更新履歴	: Rev 13.3.6   No.12_043 虎コーポレーション 新規作成 by 吉村
 ************************************************************************/

	DECLARE @intZenNenType			int				-- 前年日区分(0:前年同日、1:前年同曜日)
	DECLARE @intOutputType			int				-- 出力内容(0:店舗明細、1:総合計、2:店舗明細＋総合計)
	DECLARE @strKigyoCdList			varchar(500)	-- 企業CDのカンマ区切り文字列
	DECLARE @varTargetDateF			varchar(10)		-- 対象日FROM
	DECLARE @varTargetDateT			varchar(10)		-- 対象日TO
	DECLARE @varZenShuDateF			varchar(10)		-- 前週日FROM
	DECLARE @varZenShuDateT			varchar(10)		-- 前週日TO
	DECLARE @varZenNenDateF			varchar(10)		-- 前年日FROM
	DECLARE @varZenNenDateT			varchar(10)		-- 前年日TO
	DECLARE @numKigyoCd				numeric(8,0)	-- 企業CD
	DECLARE @tounenFirstDayF		varchar(10)		-- 当年週初日FROM
	DECLARE @tounenFirstDayT		varchar(10)		-- 当年週初日TO
	DECLARE @zennenFirstDayF		varchar(10)		-- 前年週初日FROM
	DECLARE @zennenFirstDayT		varchar(10)		-- 前年週初日TO
	DECLARE @tounenBeginDayF		varchar(10)		-- 当年週開始日FROM
	DECLARE @tounenBeginDayT		varchar(10)		-- 当年週開始日TO
	DECLARE @zennenBeginDayF		varchar(10)		-- 前年週開始日FROM
	DECLARE @zennenBeginDayT		varchar(10)		-- 前年週開始日TO
	DECLARE	KIGYOCD_CURSOR CURSOR FOR
		SELECT DISTINCT [企業CD] FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
		WHERE [SESSIONID] = @varSessionID
		  AND [作成日時] = @varCreateDate
	
	-- 前年日区分(1:前年同曜日)
	SET @intZenNenType = 1
	
	-- 日付の事前取得
	SELECT @varTargetDateF = [対象日]
		  ,@varTargetDateT = [対象日2]
		  ,@varZenShuDateF = CONVERT(varchar(10),DateAdd(day, -7, [対象日]),111)
		  ,@varZenShuDateT = CONVERT(varchar(10),DateAdd(day, -7, [対象日2]),111)
		  ,@intOutputType  = [区分2]
	FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
	WHERE [SESSIONID] = @varSessionID
	  AND [作成日時] = @varCreateDate
	
	-- 企業単位ループ
	OPEN KIGYOCD_CURSOR
		FETCH NEXT FROM KIGYOCD_CURSOR INTO @numKigyoCd
		WHILE @@FETCH_STATUS = 0
		BEGIN
			-- 当年週初日、前年週初日
			SELECT @tounenFirstDayF = CASE WHEN RIGHT(@varTargetDateF, 5) < [M_企業].[週初日]
									 THEN CAST(CAST(LEFT(@varTargetDateF, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
									 ELSE LEFT(@varTargetDateF, 4) + '/' + [M_企業].[週初日]
									 END
				  ,@tounenFirstDayT = CASE WHEN RIGHT(@varTargetDateT, 5) < [M_企業].[週初日]
									 THEN CAST(CAST(LEFT(@varTargetDateT, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
									 ELSE LEFT(@varTargetDateT, 4) + '/' + [M_企業].[週初日]
									 END
				  ,@zennenFirstDayF = CASE WHEN RIGHT(@varTargetDateF, 5) < [M_企業].[週初日]
									 THEN CAST(CAST(LEFT(@varTargetDateF, 4) AS numeric) - 2 AS varchar) + '/' + [M_企業].[週初日]
									 ELSE CAST(CAST(LEFT(@varTargetDateF, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
									 END
				  ,@zennenFirstDayT = CASE WHEN RIGHT(@varTargetDateT, 5) < [M_企業].[週初日]
									 THEN CAST(CAST(LEFT(@varTargetDateT, 4) AS numeric) - 2 AS varchar) + '/' + [M_企業].[週初日]
									 ELSE CAST(CAST(LEFT(@varTargetDateT, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
									 END
			FROM [M_企業]
			WHERE [M_企業].[企業CD] = @numKigyoCd
			
			-- 当年週開始日、前年週開始日
			SELECT @tounenBeginDayF = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @tounenFirstDayF)
									 THEN @tounenFirstDayF
									 WHEN [M_企業].[週初曜日] < DATEPART(weekday, @tounenFirstDayF)
									 THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDayF), @tounenFirstDayF), 111)
									 ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDayF) - 7, @tounenFirstDayF), 111)
									 END
				  ,@tounenBeginDayT = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @tounenFirstDayT)
									 THEN @tounenFirstDayT
									 WHEN [M_企業].[週初曜日] < DATEPART(weekday, @tounenFirstDayT)
									 THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDayT), @tounenFirstDayT), 111)
									 ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDayT) - 7, @tounenFirstDayT), 111)
									 END
				  ,@zennenBeginDayF = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @zennenFirstDayF)
									 THEN @zennenFirstDayF
									 WHEN [M_企業].[週初曜日] < DATEPART(weekday, @zennenFirstDayF)
									 THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDayF), @zennenFirstDayF), 111)
									 ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDayF) - 7, @zennenFirstDayF), 111)
									 END
				  ,@zennenBeginDayT = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @zennenFirstDayT)
									 THEN @zennenFirstDayT
									 WHEN [M_企業].[週初曜日] < DATEPART(weekday, @zennenFirstDayT)
									 THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDayT), @zennenFirstDayT), 111)
									 ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDayT) - 7, @zennenFirstDayT), 111)
									 END
			FROM [M_企業]
			WHERE [M_企業].[企業CD] = @numKigyoCd
			
			-- 前年同曜日
			SELECT @varZenNenDateF = CONVERT(varchar, DATEADD(day, DATEDIFF(day, @tounenBeginDayF, @varTargetDateF), @zennenBeginDayF), 111)
				  ,@varZenNenDateT = CONVERT(varchar, DATEADD(day, DATEDIFF(day, @tounenBeginDayT, @varTargetDateT), @zennenBeginDayT), 111)
			
			SET @strKigyoCdList = CAST(@numKigyoCd AS varchar)
			
			-- PA_週間管理報告書用事前データ作成 呼び出し
/*
			SELECT 'EXEC [dbo].[PA_週間管理報告書用事前データ作成] ''' + @varSessionID + ''''
															  + ', ''' + @varCreateDate + ''''
															  + ', ' + CAST(@intZenNenType AS varchar)
															  + ', ''' + @strKigyoCdList + ''''
															  + ', ''' + @varTargetDateF + ''''
															  + ', ''' + @varTargetDateT + ''''
															  + ', ''' + @varZenShuDateF + ''''
															  + ', ''' + @varZenShuDateT + ''''
															  + ', ''' + @varZenNenDateF + ''''
															  + ', ''' + @varZenNenDateT + ''''
															  + ', ' + CAST(@intOutputType AS varchar) AS [PA_週間管理報告書用事前データ作成]
*/
			EXEC [dbo].[PA_週間管理報告書用事前データ作成] @varSessionID
														 , @varCreateDate
														 , @intZenNenType
														 , @strKigyoCdList
														 , @varTargetDateF
														 , @varTargetDateT
														 , @varZenShuDateF
														 , @varZenShuDateT
														 , @varZenNenDateF
														 , @varZenNenDateT
														 , @intOutputType
			
			FETCH NEXT FROM KIGYOCD_CURSOR INTO @numKigyoCd
		END
	CLOSE KIGYOCD_CURSOR
	DEALLOCATE KIGYOCD_CURSOR
	
	EXEC [dbo].[PA_週間管理報告書用集計データ作成] @varSessionID
												 , @varCreateDate
												 , @intZenNenType
												 , @varTargetDateF
												 , @varTargetDateT
												 , @varZenShuDateF
												 , @varZenShuDateT
												 , @intOutputType
	
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
