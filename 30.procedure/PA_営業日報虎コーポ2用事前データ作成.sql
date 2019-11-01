if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報虎コーポ2用事前データ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報虎コーポ2用事前データ作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PA_営業日報虎コーポ2用事前データ作成
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報虎コーポ2用事前データ作成
 *	機能概要	: 営業日報虎コーポレーション様用ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	備考		: 
 *	更新履歴	: Rev 13.2.19  No.12_043 虎コーポレーション 新規作成  by 吉村
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL文
	DECLARE @targetDate				varchar(10)		-- [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[対象日]
	DECLARE @strKigyoCdList			varchar(500)	-- 企業CDのカンマ区切り文字列
	DECLARE @intKigyoCd				int				-- 企業CD
	DECLARE	KIGYOCD_CURSOR CURSOR FOR
		SELECT DISTINCT [企業CD] FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
		WHERE [SESSIONID] = @varSessionID AND [作成日時] = @varCreateDate
	
	-- 日付の事前取得
	SELECT @targetDate=[対象日]
	FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
	WHERE [SESSIONID] = @varSessionID
	  AND [作成日時] = @varCreateDate
	
	-- 企業リストの事前取得
	SET @strKigyoCdList = ''
	OPEN KIGYOCD_CURSOR
		FETCH NEXT FROM KIGYOCD_CURSOR INTO @intKigyoCd
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF @strKigyoCdList = ''
				SET @strKigyoCdList = CAST(@intKigyoCd AS varchar(8))
			ELSE
				SET @strKigyoCdList = @strKigyoCdList + ',' + CAST(@intKigyoCd AS varchar(8))
			FETCH NEXT FROM KIGYOCD_CURSOR INTO @intKigyoCd
		END
	CLOSE KIGYOCD_CURSOR
	DEALLOCATE KIGYOCD_CURSOR


	-- [WTA_営業日報基本]へワークデータ登録
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報基本]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[対象日]'
	SET @agstrQuery = @agstrQuery + ',[天候]'
	SET @agstrQuery = @agstrQuery + ',[予算-売上金額]'
	SET @agstrQuery = @agstrQuery + ',[実績-売上金額]'
	SET @agstrQuery = @agstrQuery + ',[実績-客数]'
	SET @agstrQuery = @agstrQuery + ',[予算-労働時間]'
	SET @agstrQuery = @agstrQuery + ',[実績-労働時間]'
	SET @agstrQuery = @agstrQuery + ',[企業Lコード]'
	SET @agstrQuery = @agstrQuery + ',[企業L名称]'
	SET @agstrQuery = @agstrQuery + ',[企業Rラベル]'
	SET @agstrQuery = @agstrQuery + ',[企業Rコード]'
	SET @agstrQuery = @agstrQuery + ',[企業R名称]'
	SET @agstrQuery = @agstrQuery + ',[店舗名称]'
	SET @agstrQuery = @agstrQuery + ',[売上日]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',日次日別売上.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',日次日別売上.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',LEFT(日次日別売上.[売上日], 4) + ''年'' + SUBSTRING(日次日別売上.[売上日], 6, 2) + ''月'' + RIGHT(日次日別売上.[売上日], 2) + ''日（'' + (CASE 日次日別売上.[曜日区分] WHEN 1 THEN ''日'' WHEN 2 THEN ''月'' WHEN 3 THEN ''火'' WHEN 4 THEN ''水'' WHEN 5 THEN ''木'' WHEN 6 THEN ''金'' WHEN 7 THEN ''土'' END) + ''）'' AS [対象日]'
	SET @agstrQuery = @agstrQuery + ',(CASE 日次日別売上.[天候] WHEN 0 THEN ''未入力'' WHEN 1 THEN ''晴'' WHEN 2 THEN ''曇'' WHEN 3 THEN ''雨'' WHEN 4 THEN ''雪'' ELSE ''その他'' END) AS [天候]'
	SET @agstrQuery = @agstrQuery + ',日次日別予算.[金額] AS [予算-売上金額]'
	SET @agstrQuery = @agstrQuery + ',(CASE [M_売上基本].[分析金額]'
	SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN 日次日別売上.[総売上] + 日次日別売上.[消費税]'
	SET @agstrQuery = @agstrQuery + ' WHEN 2 THEN 日次日別売上.[純売上] + 日次日別売上.[消費税]'
	SET @agstrQuery = @agstrQuery + ' WHEN 3 THEN 日次日別売上.[純売上]'
	SET @agstrQuery = @agstrQuery + ' ELSE 日次日別売上.[総売上]'
	SET @agstrQuery = @agstrQuery + ' END) AS [実績-売上金額]'
	SET @agstrQuery = @agstrQuery + ',日次日別売上.[客数] AS [実績-客数]'
	SET @agstrQuery = @agstrQuery + ',(CASE [M_企業修正].[勤怠予定出力区分] WHEN 1 THEN 日次人員配置.労働時間 ELSE 日次勤怠予定.労働時間 END) AS [予算-労働時間]'
	SET @agstrQuery = @agstrQuery + ',日別実働時間.[実労働時間] AS [実績-労働時間]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業Lコード]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業L名称]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業Rラベル]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業Rコード]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業R名称]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗名称]'
	SET @agstrQuery = @agstrQuery + ','''+@targetDate+''' AS [売上日]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_企業修正]'
	SET @agstrQuery = @agstrQuery + '  ON [M_企業修正].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上F',@targetDate,@targetDate,@strKigyoCdList,'','日次日別売上')
	SET @agstrQuery = @agstrQuery + '  ON 日次日別売上.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次日別売上.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次日別売上.[売上日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上予算F',@targetDate,@targetDate,@strKigyoCdList,'','日次日別予算')
	SET @agstrQuery = @agstrQuery + '  ON 日次日別予算.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次日別予算.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次日別予算.[売上日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上基本]'
	SET @agstrQuery = @agstrQuery + '  ON [M_売上基本].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[ﾛｸﾞｲﾝ企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
	SET @agstrQuery = @agstrQuery + '(SELECT [企業CD],[店舗CD],[年月日],SUM([労働時間]) AS 労働時間'
	SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('E_人員配置F',@targetDate,@targetDate,@strKigyoCdList,'','')
	SET @agstrQuery = @agstrQuery + ' GROUP BY [企業CD],[店舗CD],[年月日]'
	SET @agstrQuery = @agstrQuery + ') AS 日次人員配置'
	SET @agstrQuery = @agstrQuery + '  ON 日次人員配置.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次人員配置.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次人員配置.[年月日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
	SET @agstrQuery = @agstrQuery + '(SELECT [企業CD],[店舗CD],[年月日],B_勤怠予定ﾃﾞｰﾀ.[社員H]+B_勤怠予定ﾃﾞｰﾀ.[PAH] AS 労働時間'
	SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠予定ﾃﾞｰﾀ',@targetDate,@targetDate,@strKigyoCdList,'','')
	SET @agstrQuery = @agstrQuery + ') AS 日次勤怠予定'
	SET @agstrQuery = @agstrQuery + '  ON 日次勤怠予定.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次勤怠予定.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日次勤怠予定.[年月日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
	SET @agstrQuery = @agstrQuery + '(SELECT 日別実働時間.[企業CD],[店舗CD],[年月日],SUM([実労働時間]) AS [実労働時間]'
	SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_日別実働時間F',@targetDate,@targetDate,@strKigyoCdList,'','日別実働時間')
	SET @agstrQuery = @agstrQuery + ' GROUP BY 日別実働時間.[企業CD],[店舗CD],[年月日]'
	SET @agstrQuery = @agstrQuery + ') AS 日別実働時間'
	SET @agstrQuery = @agstrQuery + '  ON 日別実働時間.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日別実働時間.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 日別実働時間.[年月日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + ' AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] = '''+@varCreateDate+''''
	-- SQL実行
	-- SELECT @agstrQuery AS INSERT営業日報基本
	EXEC(@agstrQuery)

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
