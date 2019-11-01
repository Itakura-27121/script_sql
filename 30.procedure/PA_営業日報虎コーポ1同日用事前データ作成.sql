if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報虎コーポ1同日用事前データ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報虎コーポ1同日用事前データ作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PA_営業日報虎コーポ1同日用事前データ作成
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報虎コーポ1同日用事前データ作成
 *	機能概要	: 営業日報虎コーポレーション様用ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	備考		: 
 *	更新履歴	: Rev 13.2.19  No.12_043 虎コーポレーション 新規作成  by 吉村
 ************************************************************************/
	
	DECLARE @strKigyoCdList			varchar(500)	-- 企業CDのカンマ区切り文字列
	DECLARE @numKigyoCd				numeric(8,0)	-- 企業CD
	DECLARE @varZennenDate			varchar(10)		-- 前年日（同日）
	DECLARE	KIGYOCD_CURSOR CURSOR FOR
		SELECT DISTINCT [企業CD] FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
		WHERE [SESSIONID] = @varSessionID
		AND [作成日時] = @varCreateDate
	
	-- 企業リストの事前取得
	SET @strKigyoCdList = ''
	OPEN KIGYOCD_CURSOR
		FETCH NEXT FROM KIGYOCD_CURSOR INTO @numKigyoCd
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF @strKigyoCdList = ''
				SET @strKigyoCdList = CAST(@numKigyoCd AS varchar(8))
			ELSE
				SET @strKigyoCdList = @strKigyoCdList + ',' + CAST(@numKigyoCd AS varchar(8))
			FETCH NEXT FROM KIGYOCD_CURSOR INTO @numKigyoCd
		END
	CLOSE KIGYOCD_CURSOR
	DEALLOCATE KIGYOCD_CURSOR
	
	-- 日付の事前取得
	SELECT @varZennenDate=LEFT(REPLACE(CONVERT(varchar(10),DateAdd(yy,-1,CAST([対象日] AS DATETIME)),120),'-','/'), 10)
	FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
	WHERE [SESSIONID] = @varSessionID
	  AND [作成日時] = @varCreateDate
	
	-- PA_営業日報虎コーポ1用事前データ作成 呼び出し
	--SELECT 'EXEC [dbo].[PA_営業日報虎コーポ1用事前データ作成] ''' + @varSessionID + ''', ''' + @varCreateDate
	-- + ''', 0, ''' + @strKigyoCdList + ''', ''' + @varZennenDate + '''' AS [PA_営業日報虎コーポ1用事前データ作成]
	EXEC [dbo].[PA_営業日報虎コーポ1用事前データ作成] @varSessionID, @varCreateDate, 0, @strKigyoCdList, @varZennenDate
	
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
