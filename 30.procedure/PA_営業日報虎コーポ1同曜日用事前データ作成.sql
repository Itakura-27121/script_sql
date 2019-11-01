if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報虎コーポ1同曜日用事前データ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報虎コーポ1同曜日用事前データ作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PA_営業日報虎コーポ1同曜日用事前データ作成
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報虎コーポ1同曜日用事前データ作成
 *	機能概要	: 営業日報虎コーポレーション様用ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	備考		: 
 *	更新履歴	: Rev 13.2.19  No.12_043 虎コーポレーション 新規作成  by 吉村
 ************************************************************************/

	DECLARE @targetDate				varchar(10)		-- [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[対象日]
	DECLARE @numKigyoCd				numeric(8,0)	-- 企業CD
	DECLARE @tounenFirstDay			varchar(10)		-- 当年週初日
	DECLARE @zennenFirstDay			varchar(10)		-- 前年週初日
	DECLARE @tounenBeginDay			varchar(10)		-- 当年週開始日
	DECLARE @zennenBeginDay			varchar(10)		-- 前年週開始日
	DECLARE @varZennenDate			varchar(10)		-- 前年日（同曜日）
	DECLARE	KIGYOCD_CURSOR CURSOR FOR
		SELECT DISTINCT [企業CD] FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
		WHERE [SESSIONID] = @varSessionID
		  AND [作成日時] = @varCreateDate
	
	-- 対象日
	SELECT @targetDate = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[対象日]
	FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
	WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = @varSessionID
	  AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] = @varCreateDate
	
	-- 企業単位ループ
	OPEN KIGYOCD_CURSOR
		FETCH NEXT FROM KIGYOCD_CURSOR INTO @numKigyoCd
		WHILE @@FETCH_STATUS = 0
		BEGIN
			-- 当年週初日、前年週初日
			SELECT @tounenFirstDay = CASE WHEN RIGHT(@targetDate, 5) < [M_企業].[週初日]
									 THEN CAST(CAST(LEFT(@targetDate, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
									 ELSE LEFT(@targetDate, 4) + '/' + [M_企業].[週初日]
									 END
				  ,@zennenFirstDay = CASE WHEN RIGHT(@targetDate, 5) < [M_企業].[週初日]
									 THEN CAST(CAST(LEFT(@targetDate, 4) AS numeric) - 2 AS varchar) + '/' + [M_企業].[週初日]
									 ELSE CAST(CAST(LEFT(@targetDate, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
									 END
			FROM [M_企業]
			WHERE [M_企業].[企業CD] = @numKigyoCd
			
			-- 当年週開始日、前年週開始日
			SELECT @tounenBeginDay = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @tounenFirstDay)
									 THEN @tounenFirstDay
									 WHEN [M_企業].[週初曜日] < DATEPART(weekday, @tounenFirstDay)
									 THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDay), @tounenFirstDay), 111)
									 ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDay) - 7, @tounenFirstDay), 111)
									 END
				  ,@zennenBeginDay = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @zennenFirstDay)
									 THEN @zennenFirstDay
									 WHEN [M_企業].[週初曜日] < DATEPART(weekday, @zennenFirstDay)
									 THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDay), @zennenFirstDay), 111)
									 ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDay) - 7, @zennenFirstDay), 111)
									 END
			FROM [M_企業]
			WHERE [M_企業].[企業CD] = @numKigyoCd
			
			-- 前年同曜日
			SELECT @varZennenDate = CONVERT(varchar, DATEADD(day, DATEDIFF(day, @tounenBeginDay, @targetDate), @zennenBeginDay), 111)
			
			-- PA_営業日報虎コーポ1用事前データ作成 呼び出し
			--SELECT 'EXEC [dbo].[PA_営業日報虎コーポ1用事前データ作成] ''' + @varSessionID + ''', ''' + @varCreateDate
			-- + ''', 1, ''' + CAST(@numKigyoCd AS varchar(8)) + ''', ''' + @varZennenDate + '''' AS [PA_営業日報虎コーポ1用事前データ作成]
			EXEC [dbo].[PA_営業日報虎コーポ1用事前データ作成] @varSessionID, @varCreateDate, 1, @numKigyoCd, @varZennenDate
			
			FETCH NEXT FROM KIGYOCD_CURSOR INTO @numKigyoCd
		END
	CLOSE KIGYOCD_CURSOR
	DEALLOCATE KIGYOCD_CURSOR
	
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
