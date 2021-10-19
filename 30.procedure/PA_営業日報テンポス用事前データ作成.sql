if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報テンポス用事前データ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報テンポス用事前データ作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PA_営業日報テンポス用事前データ作成
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報テンポス用事前データ作成
 *	機能概要	: 営業日報テンポス様用ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	戻値		: 年度4桁文字列
 *	備考		: 
 *	更新履歴	: Rev 12.4.11  新規作成 by 吉村
 *	        	: Rev 12.12.3  端数値引対応 by 土井
 *				: Rev 13.2.4   No.12_035 SQLServer2008 検証 PA_営業日報テンポス用から分割 by 吉村
 *				: Rev 13.2.19  No.12_043 虎コーポレーション 月給人件費の日割加算追加  by 吉村
 *				: Rev 16.1.27  No.15_060 取消項目追加及びレシート取消情報内訳機能(#182) by 藤本
 *				: Rev 16.12.20 食材仕入実績計算において返品伝票はマイナスで計算するよう修正 by 末永
 *				: Rev 18.4.19  No.18_011 棚卸数の原価への反映と食材管理マスタの改修(s-833) by 吉村
 *				: Rev 19.1.31  No.17_088 勤怠大改修PJ_2次（s-682） 勤怠2018対応 by 吉村
 *              : Rev 21.5.12  No.175 FC機能の強化（FCザーとFCジー間データの合算と閲覧権限設定を設ける）（s-1075） by 鈴木
 *              : Rev 21.6.16   No.208 NEC集信売上区分取込処理拡張の件（s-1087） by 倉元
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL文
	DECLARE @agstrParam				NVARCHAR(MAX)	-- パラメータ定義
	DECLARE @targetDate				varchar(10)		-- [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[対象日]
	DECLARE @targetDay				varchar(2)		-- [対象日]の日
	DECLARE @beforeDate				varchar(10)		-- [対象日]の前日
	DECLARE @lastDayOfTargetMonth	varchar(2)		-- [対象日]の月の最終日
	DECLARE @lastDayOfBeforeMonth	varchar(2)		-- [対象日]の前月の最終日
	DECLARE @targetMonth			varchar(8)		-- [対象日]の当月
	DECLARE @beforeMonth			varchar(8)		-- [対象日]の前月
	DECLARE @nextMonth				varchar(8)		-- [対象日]の翌月
	DECLARE @beginMinDate			varchar(10)		-- [対象日]の月度開始日になりえる最古日
	DECLARE @endMaxDate				varchar(10)		-- [対象日]の月度終了日になりえる最新日
	DECLARE @strKigyoCdList			varchar(500)	-- 企業CDのカンマ区切り文字列
	DECLARE @intKigyoCd				int				-- 企業CD
	DECLARE	KIGYOCD_CURSOR CURSOR FOR
		SELECT DISTINCT [企業CD] FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]
		WHERE [SESSIONID] = @varSessionID AND [作成日時] = @varCreateDate
	DECLARE @getsudoBeginBefore		NVARCHAR(MAX)	-- SQL部分文字列(月度開始日前日・つまり前月度終了日)
	DECLARE @getsudoBegin			NVARCHAR(MAX)	-- SQL部分文字列(月度開始日)
	DECLARE @getsudoEnd				NVARCHAR(MAX)	-- SQL部分文字列(月度終了日)
	DECLARE @isGetsudoEnd			NVARCHAR(MAX)	-- SQL部分文字列(月度終了日判定)
	DECLARE @getsudoDayCount		NVARCHAR(MAX)	-- SQL部分文字列(月度日数)
	
	-- 日付の事前取得
	SELECT @targetDate=[対象日]
		  ,@targetDay=RIGHT([対象日],2)
		  ,@beforeDate=CONVERT(varchar(10),DateAdd(day, -1, [対象日]),111)
		  ,@lastDayOfTargetMonth=RIGHT(CONVERT(varchar(10), DateAdd(day, -1, DateAdd(month, 1, CAST(LEFT([対象日],8)+'01' AS DATETIME))), 111), 2)
		  ,@lastDayOfBeforeMonth=RIGHT(CONVERT(varchar(10), DateAdd(day, -1, CAST(LEFT([対象日],8)+'01' AS DATETIME)), 111), 2)
		  ,@targetMonth=LEFT([対象日], 8)
		  ,@beforeMonth=LEFT(CONVERT(varchar(10),DateAdd(month, -1, [対象日]),111), 8)
		  ,@nextMonth=LEFT(CONVERT(varchar(10),DateAdd(month, 1, [対象日]),111), 8)
		  ,@beginMinDate=CONVERT(varchar(10), DateAdd(month, -1, LEFT([対象日],8)+'02'),111)
		  ,@endMaxDate=CONVERT(varchar(10), DateAdd(day, -1, DateAdd(month, 1, [対象日])), 111)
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
	
	-- 月度開始日前日・つまり前月度終了日
	SET @getsudoBeginBefore = 'REPLACE((CASE [決算日] WHEN 99 THEN '''+@beforeMonth+''' + ''' + @lastDayOfBeforeMonth + ''' ELSE (CASE WHEN ' + @targetDay + '<=[決算日] THEN CONVERT(varchar(10),CAST('''+@beforeMonth+''' + CAST([決算日] AS VARCHAR) AS DATETIME),120) ELSE CONVERT(varchar(10),CAST('''+@targetMonth+''' + CAST([決算日] AS VARCHAR) AS DATETIME),120) END) END),''-'',''/'')'
	-- 月度開始日
	SET @getsudoBegin = 'REPLACE((CASE [決算日] WHEN 99 THEN '''+@targetMonth+''' + ''01'' ELSE (CASE WHEN ' + @targetDay + '<=[決算日] THEN CONVERT(varchar(10),DateAdd(d,1,CAST('''+@beforeMonth+''' + CAST([決算日] AS VARCHAR) AS DATETIME)),120) ELSE CONVERT(varchar(10),DateAdd(d,1,CAST('''+@targetMonth+''' + CAST([決算日] AS VARCHAR) AS DATETIME)),120) END) END),''-'',''/'')'
	-- 月度終了日
	SET @getsudoEnd = 'REPLACE((CASE [決算日] WHEN 99 THEN '''+@targetMonth+''' + ''' + @lastDayOfTargetMonth + ''' ELSE (CASE WHEN ' + @targetDay + '<=[決算日] THEN CONVERT(varchar(10),CAST('''+@targetMonth+''' + CAST([決算日] AS VARCHAR) AS DATETIME),120) ELSE CONVERT(varchar(10),CAST('''+@nextMonth+''' + CAST([決算日] AS VARCHAR) AS DATETIME),120) END) END),''-'',''/'')'
	-- 月度終了日判定
	SET @isGetsudoEnd = '(CASE [決算日] WHEN 99 THEN '+@lastDayOfTargetMonth+' ELSE [決算日] END = ' + @targetDay + ')'
	-- 月度日数
	SET @getsudoDayCount = '(CASE [決算日] WHEN 99 THEN '+@lastDayOfTargetMonth+' ELSE (CASE WHEN [決算日] < CAST(RIGHT('''+@targetDate+''', 2) AS NUMERIC) THEN '+@lastDayOfTargetMonth+' ELSE '+@lastDayOfBeforeMonth+' END) END)'
	
	--仕入データ事前抽出対象期間を取得
	DECLARE @tempDate1 varchar(20)
	SELECT --MIN(月度開始日)～対象日
	       @tempDate1 = REPLACE(getsudoBegin,'-','/') + @targetDate
	  FROM (SELECT --MIN(@getsudoBegin)
	               MIN(CASE [決算日] WHEN 99
	                                 THEN @targetMonth + '01'
	                                 ELSE (CASE WHEN @targetDay <=[決算日]
	                                            THEN CONVERT(varchar(10),DateAdd(day,1,CAST(@beforeMonth + CAST([決算日] AS VARCHAR) AS DATETIME)),111)
	                                            ELSE CONVERT(varchar(10),DateAdd(day,1,CAST(@targetMonth + CAST([決算日] AS VARCHAR) AS DATETIME)),111)
	                                        END )
	                             END ) AS getsudoBegin
	          FROM M_企業 WITH(NOLOCK)
	         WHERE EXISTS
	               (SELECT *
	                  FROM WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ WITH(NOLOCK)
	                 WHERE WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ.作成日時 = @varCreateDate
	                   AND WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ.SESSIONID = @varSessionID
	                   AND WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ.企業CD = M_企業.企業CD
	               )
	       ) WK
	--⇒伝票のみ、対象月度開始日～対象日
	EXEC [dbo].[PS_仕入伝票_集約参照_合算データ作成] @varCreateDate, @varSessionID, 1, @tempDate1, '', 1
	--※日次実績の参照もあるが、日付範囲の事前指定が複雑なためプロシージャは利用せずに日次実績の参照時に集約設定も加味する
	
	-- [WTA_営業日報基本]へワークデータ登録
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報基本]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[FCMode]'
	SET @agstrQuery = @agstrQuery + ',[ﾛｸﾞｲﾝ企業CD]'
	SET @agstrQuery = @agstrQuery + ',[対象日]'
	SET @agstrQuery = @agstrQuery + ',[企業名]'
	SET @agstrQuery = @agstrQuery + ',[店舗名]'
	SET @agstrQuery = @agstrQuery + ',[ﾛｸﾞｲﾝ企業名]'
	SET @agstrQuery = @agstrQuery + ',[天候]'
	SET @agstrQuery = @agstrQuery + ',[席数]'
	SET @agstrQuery = @agstrQuery + ',[坪数]'
	SET @agstrQuery = @agstrQuery + ',[累計予算-売上金額]'
	SET @agstrQuery = @agstrQuery + ',[店長コメント]'
	SET @agstrQuery = @agstrQuery + ',[企業Lコード]'
	SET @agstrQuery = @agstrQuery + ',[企業L名称]'
	SET @agstrQuery = @agstrQuery + ',[企業Rラベル]'
	SET @agstrQuery = @agstrQuery + ',[企業Rコード]'
	SET @agstrQuery = @agstrQuery + ',[企業R名称]'
	SET @agstrQuery = @agstrQuery + ',[店舗名称]'
	SET @agstrQuery = @agstrQuery + ',[人件費表示区分]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[FCMode]'
	SET @agstrQuery = @agstrQuery + ',[ﾛｸﾞｲﾝ企業CD]'
	SET @agstrQuery = @agstrQuery + ',LEFT([A_日別売上F].[売上日], 4) + ''年'' + SUBSTRING([A_日別売上F].[売上日], 6, 2) + ''月'' + RIGHT([A_日別売上F].[売上日], 2) + ''日（'' + (CASE [A_日別売上F].[曜日区分] WHEN 1 THEN ''日'' WHEN 2 THEN ''月'' WHEN 3 THEN ''火'' WHEN 4 THEN ''水'' WHEN 5 THEN ''木'' WHEN 6 THEN ''金'' WHEN 7 THEN ''土'' END) + ''）'' AS [対象日]'
	SET @agstrQuery = @agstrQuery + ',[M_企業].[企業名称] AS [企業名]'
	SET @agstrQuery = @agstrQuery + ',[M_店舗].[店舗名称] AS [店舗名]'
	SET @agstrQuery = @agstrQuery + ',ﾛｸﾞｲﾝ企業.[企業名称] AS [ﾛｸﾞｲﾝ企業名]'
	SET @agstrQuery = @agstrQuery + ',(CASE [A_日別売上F].[天候] WHEN 0 THEN ''未入力'' WHEN 1 THEN ''晴'' WHEN 2 THEN ''曇'' WHEN 3 THEN ''雨'' WHEN 4 THEN ''雪'' ELSE ''その他'' END) AS [天候]'
	SET @agstrQuery = @agstrQuery + ',[M_店舗].[席数] AS [席数]'
	SET @agstrQuery = @agstrQuery + ',[M_店舗].[坪数] AS [坪数]'
	SET @agstrQuery = @agstrQuery + ',累計日別売上予算.[金額] AS [累計予算-売上金額]'
	SET @agstrQuery = @agstrQuery + ',[A_日別ｺﾒﾝﾄF].[店舗ｺﾒﾝﾄ] AS [店長コメント]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業Lコード]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業L名称]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業Rラベル]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業Rコード]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業R名称]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗名称]'
	SET @agstrQuery = @agstrQuery + ',ISNULL([M_勤怠基本].[人件費表示区分], 0) AS 人件費表示区分'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業]'
	SET @agstrQuery = @agstrQuery + '  ON [M_企業].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] AS ﾛｸﾞｲﾝ企業'
	SET @agstrQuery = @agstrQuery + '  ON ﾛｸﾞｲﾝ企業.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[ﾛｸﾞｲﾝ企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗]'
	SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
	SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.FC店舗設定 = 1'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本]'
	SET @agstrQuery = @agstrQuery + '  ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD])'
	SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上F',@targetDate,@targetDate,@strKigyoCdList,'','')
	SET @agstrQuery = @agstrQuery + '  ON [A_日別売上F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [A_日別売上F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND [A_日別売上F].[売上日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別ｺﾒﾝﾄF',@targetDate,@targetDate,@strKigyoCdList,'','')
	SET @agstrQuery = @agstrQuery + '  ON [A_日別ｺﾒﾝﾄF].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [A_日別ｺﾒﾝﾄF].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND [A_日別ｺﾒﾝﾄF].[売上日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
	SET @agstrQuery = @agstrQuery + '(SELECT [A_日別売上予算F].[企業CD],[店舗CD],SUM([金額]) AS [金額],SUM([客数]) AS [客数]'
	SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上予算F',@beginMinDate,@endMaxDate,@strKigyoCdList,'','') + ''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [A_日別売上予算F].[企業CD]=[M_企業].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [売上日] >= ' + @getsudoBegin + ' AND [売上日] <= '+@getsudoEnd
	SET @agstrQuery = @agstrQuery + ' GROUP BY [A_日別売上予算F].[企業CD],[店舗CD]'
	SET @agstrQuery = @agstrQuery + ') AS 累計日別売上予算'
	SET @agstrQuery = @agstrQuery + '  ON 累計日別売上予算.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 累計日別売上予算.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [作成日時] = '''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ' ORDER BY'
	SET @agstrQuery = @agstrQuery + '  [SESSIONID]'
	SET @agstrQuery = @agstrQuery + ' ,[作成日時]'
	SET @agstrQuery = @agstrQuery + ' ,[A_日別売上F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' ,[A_日別売上F].[店舗CD]'
	-- SQL実行
	-- SELECT @agstrQuery AS INSERT営業日報基本
	EXEC(@agstrQuery)

	DECLARE @numKigyoCode			numeric(8,0)	-- 企業CD
	DECLARE @numTenpoCode			numeric(4,0)	-- 店舗CD
	DECLARE @varGetsudoDateF		varchar(10)		-- 月度開始日
	DECLARE @varKigyoCode			varchar(8)		-- 企業CD
	DECLARE	KIGYO_TENPO_CURSOR CURSOR FOR
		SELECT DISTINCT
		       [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]
		      ,[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]
		      ,REPLACE((CASE [決算日] WHEN 99 THEN @targetMonth + '01' ELSE (CASE WHEN @targetDay <= [M_企業].[決算日] THEN CONVERT(varchar(10),DateAdd(DAY, 1, CAST(@beforeMonth + CAST([M_企業].[決算日] AS VARCHAR) AS DATETIME) ),120) ELSE CONVERT(varchar(10), DateAdd(DAY, 1, CAST(@targetMonth + CAST([M_企業].[決算日] AS VARCHAR) AS DATETIME)), 120) END) END), '-', '/') AS 月度開始日
		  FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ] WITH(NOLOCK)
		 INNER JOIN [M_企業] WITH(NOLOCK)
		    ON [M_企業].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]
		 WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = @varSessionID
		   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] = @varCreateDate
	OPEN KIGYO_TENPO_CURSOR
		FETCH NEXT FROM KIGYO_TENPO_CURSOR INTO @numKigyoCode,@numTenpoCode,@varGetsudoDateF
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @varKigyoCode = CONVERT(varchar, @numKigyoCode)
			
			
			-- [WTA_営業日報テンポス]へワークデータ登録（企業・店舗単位）
			SET @agstrQuery = ''
			SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報テンポス]'
			SET @agstrQuery = @agstrQuery + ' '
			SET @agstrQuery = @agstrQuery + '([SESSIONID]'
			SET @agstrQuery = @agstrQuery + ',[作成日時]'
			SET @agstrQuery = @agstrQuery + ',[企業CD]'
			SET @agstrQuery = @agstrQuery + ',[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',[分析金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-総売上]'
			SET @agstrQuery = @agstrQuery + ',[日別-純売上]'
			SET @agstrQuery = @agstrQuery + ',[日別-消費税]'
			SET @agstrQuery = @agstrQuery + ',[日別-日予算]'
			SET @agstrQuery = @agstrQuery + ',[日別-販促対象売上]'
			SET @agstrQuery = @agstrQuery + ',[日別-サービス料]'
			SET @agstrQuery = @agstrQuery + ',[日別-前値引]'
			SET @agstrQuery = @agstrQuery + ',[日別-後値引]'
			SET @agstrQuery = @agstrQuery + ',[日別-立替金]'
			SET @agstrQuery = @agstrQuery + ',[日別-現金：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-現金：金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-クレジット：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-クレジット：金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-その他：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-その他：金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-戻し：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-戻し：金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-訂正：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-訂正：金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-組数]'
			SET @agstrQuery = @agstrQuery + ',[日別-客数]'
			SET @agstrQuery = @agstrQuery + ',[日別-領収証発行金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-入金金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-出金金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称01]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称02]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称03]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称04]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称05]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称06]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称07]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称08]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称09]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称10]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称11]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称12]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称13]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称14]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称15]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称16]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称17]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称18]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称19]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細名称20]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称01]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称02]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称03]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称04]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称05]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称06]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称07]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称08]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称09]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称10]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称11]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称12]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称13]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称14]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称15]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称16]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称17]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称18]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称19]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細企業名称20]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額01]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額02]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額03]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額04]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額05]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額06]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額07]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額08]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額09]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額10]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額11]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額12]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額13]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額14]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額15]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額16]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額17]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額18]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額19]'
			SET @agstrQuery = @agstrQuery + ',[日別-売上区分明細金額20]'
			SET @agstrQuery = @agstrQuery + ',[日別-その他金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-釣銭額]'
			SET @agstrQuery = @agstrQuery + ',[日別-計算現金有高]'
			SET @agstrQuery = @agstrQuery + ',[日別-現在金有高]'
			SET @agstrQuery = @agstrQuery + ',[日別-金券]'
			SET @agstrQuery = @agstrQuery + ',[日別-過不足]'
			SET @agstrQuery = @agstrQuery + ',[日別-翌日釣銭額]'
			SET @agstrQuery = @agstrQuery + ',[日別-銀行預入額]'
			SET @agstrQuery = @agstrQuery + ',[累計-総売上]'
			SET @agstrQuery = @agstrQuery + ',[累計-純売上]'
			SET @agstrQuery = @agstrQuery + ',[累計-消費税]'
			SET @agstrQuery = @agstrQuery + ',[累計-月予算]'
			SET @agstrQuery = @agstrQuery + ',[累計-販促対象売上]'
			SET @agstrQuery = @agstrQuery + ',[累計-客数]'
			SET @agstrQuery = @agstrQuery + ',[原材料小口-仕入累計-合計]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-01]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-02]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-03]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-04]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-05]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-06]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-07]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-08]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-09]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-10]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-11]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-12]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-13]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-14]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-15]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-16]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-17]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-18]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-19]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-20]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-21]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-22]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-23]'
			SET @agstrQuery = @agstrQuery + ',[１時間帯状況-時間-24]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間-1]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間-1]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間-3]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間-4]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間-5]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間帯-1]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間帯-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間帯-1]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間帯-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間帯-3]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間帯-4]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間帯-5]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間開始-1]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間開始-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間開始-1]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間開始-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間開始-3]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間開始-4]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間開始-5]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間終了-1]'
			SET @agstrQuery = @agstrQuery + ',[２時間帯状況-時間終了-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間終了-1]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間終了-2]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間終了-3]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間終了-4]'
			SET @agstrQuery = @agstrQuery + ',[５時間帯状況-時間終了-5]'
			SET @agstrQuery = @agstrQuery + ',[シフト用補正時間]'
			SET @agstrQuery = @agstrQuery + ',[勤怠-社員労働時間]'
			SET @agstrQuery = @agstrQuery + ',[勤怠-社員人件費]'
			SET @agstrQuery = @agstrQuery + ',[勤怠-PA労働時間]'
			SET @agstrQuery = @agstrQuery + ',[勤怠-PA人件費]'
			SET @agstrQuery = @agstrQuery + ',[勤怠累計-総労働時間]'
			SET @agstrQuery = @agstrQuery + ',[勤怠累計-総人件費]'
			SET @agstrQuery = @agstrQuery + ',[日別-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：金額]'
			SET @agstrQuery = @agstrQuery + ',[日別-会計前一括取消：回数]'
			SET @agstrQuery = @agstrQuery + ',[日別-会計前一括取消：金額]'
			SET @agstrQuery = @agstrQuery + ',[仕入原価-算出方法]'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' '
			SET @agstrQuery = @agstrQuery + 'SELECT'
			SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',ISNULL([M_売上基本].[分析金額],1) AS [分析金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[総売上] AS [日別-総売上]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[純売上] AS [日別-純売上]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[消費税] AS [日別-消費税]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上予算F].[金額] AS [日別-日予算]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[販促対象売上] AS [日別-販促対象売上]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[ｻｰﾋﾞｽ料] AS [日別-サービス料]'
			SET @agstrQuery = @agstrQuery + ',[A_日別値引明細F].[単品値引金額] AS [日別-前値引]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(端数値引区分用売上基本.[端数値引区分],0) = 0'
			SET @agstrQuery = @agstrQuery + ' THEN [A_日別売上F].[割引金額]+[A_日別売上F].[値引金額]-ISNULL([A_日別値引明細F].[単品値引金額],0)'
			SET @agstrQuery = @agstrQuery + ' ELSE [A_日別売上F].[割引金額]+[A_日別売上F].[値引金額]+[A_日別売上F].[端数値引金額]-ISNULL([A_日別値引明細F].[単品値引金額],0)'
			SET @agstrQuery = @agstrQuery + ' END AS [日別-後値引]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[立替金] AS [日別-立替金]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[現金売上件数] AS [日別-現金：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[現金売上金額] AS [日別-現金：金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[ｸﾚｼﾞｯﾄ売上件数] AS [日別-クレジット：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[ｸﾚｼﾞｯﾄ売上金額] AS [日別-クレジット：金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[金券売上件数]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[ｸｰﾎﾟﾝ売上釣銭あり件数]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[ｸｰﾎﾟﾝ売上釣銭なし件数]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[掛売売上件数] AS [日別-その他：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[金券売上金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[ｸｰﾎﾟﾝ売上釣銭あり金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[ｸｰﾎﾟﾝ売上釣銭なし金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[掛売売上金額] AS [日別-その他：金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[戻し件数] AS [日別-戻し：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[戻し金額] AS [日別-戻し：金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[訂正件数] AS [日別-訂正：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[訂正金額] AS [日別-訂正：金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[組数] AS [日別-組数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[客数] AS [日別-客数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[領収証発行金額] AS [日別-領収証発行金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[入金金額] AS [日別-入金金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[出金金額] AS [日別-出金金額]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称01 AS [日別-売上区分明細名称01]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称02 AS [日別-売上区分明細名称02]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称03 AS [日別-売上区分明細名称03]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称04 AS [日別-売上区分明細名称04]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称05 AS [日別-売上区分明細名称05]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称06 AS [日別-売上区分明細名称06]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称07 AS [日別-売上区分明細名称07]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称08 AS [日別-売上区分明細名称08]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称09 AS [日別-売上区分明細名称09]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称10 AS [日別-売上区分明細名称10]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称11 AS [日別-売上区分明細名称11]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称12 AS [日別-売上区分明細名称12]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称13 AS [日別-売上区分明細名称13]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称14 AS [日別-売上区分明細名称14]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称15 AS [日別-売上区分明細名称15]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称16 AS [日別-売上区分明細名称16]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称17 AS [日別-売上区分明細名称17]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称18 AS [日別-売上区分明細名称18]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称19 AS [日別-売上区分明細名称19]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細.名称20 AS [日別-売上区分明細名称20]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称01 AS [日別-売上区分明細企業名称01]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称02 AS [日別-売上区分明細企業名称02]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称03 AS [日別-売上区分明細企業名称03]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称04 AS [日別-売上区分明細企業名称04]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称05 AS [日別-売上区分明細企業名称05]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称06 AS [日別-売上区分明細企業名称06]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称07 AS [日別-売上区分明細企業名称07]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称08 AS [日別-売上区分明細企業名称08]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称09 AS [日別-売上区分明細企業名称09]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称10 AS [日別-売上区分明細企業名称10]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称11 AS [日別-売上区分明細企業名称11]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称12 AS [日別-売上区分明細企業名称12]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称13 AS [日別-売上区分明細企業名称13]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称14 AS [日別-売上区分明細企業名称14]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称15 AS [日別-売上区分明細企業名称15]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称16 AS [日別-売上区分明細企業名称16]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称17 AS [日別-売上区分明細企業名称17]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称18 AS [日別-売上区分明細企業名称18]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称19 AS [日別-売上区分明細企業名称19]'
			SET @agstrQuery = @agstrQuery + ',売上区分明細企業.名称20 AS [日別-売上区分明細企業名称20]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計1金額] AS [日別-売上区分明細金額01]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計2金額] AS [日別-売上区分明細金額02]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計3金額] AS [日別-売上区分明細金額03]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計4金額] AS [日別-売上区分明細金額04]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計5金額] AS [日別-売上区分明細金額05]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計6金額] AS [日別-売上区分明細金額06]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計7金額] AS [日別-売上区分明細金額07]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計8金額] AS [日別-売上区分明細金額08]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計9金額] AS [日別-売上区分明細金額09]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計10金額] AS [日別-売上区分明細金額10]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計11金額] AS [日別-売上区分明細金額11]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計12金額] AS [日別-売上区分明細金額12]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計13金額] AS [日別-売上区分明細金額13]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計14金額] AS [日別-売上区分明細金額14]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計15金額] AS [日別-売上区分明細金額15]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計16金額] AS [日別-売上区分明細金額16]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計17金額] AS [日別-売上区分明細金額17]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計18金額] AS [日別-売上区分明細金額18]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計19金額] AS [日別-売上区分明細金額19]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計20金額] AS [日別-売上区分明細金額20]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上支払明細F].[計21金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計22金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計23金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計24金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計25金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計26金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計27金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計28金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計29金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計30金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計31金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計32金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計33金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計34金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計35金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計36金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計37金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計38金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計39金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計40金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計41金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計42金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計43金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計44金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計45金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計46金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計47金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計48金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計49金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計50金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計51金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計52金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計53金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計54金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計55金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計56金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計57金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計58金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計59金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計60金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計61金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計62金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計63金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計64金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計65金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計66金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計67金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計68金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計69金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計70金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計71金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計72金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計73金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計74金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計75金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計76金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計77金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計78金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計79金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計80金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計81金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計82金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計83金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計84金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計85金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計86金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計87金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計88金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計89金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計90金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計91金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計92金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計93金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計94金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計95金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計96金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計97金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計98金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上支払明細F2].[計99金額] AS [日別-その他金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[準備金] AS [日別-釣銭額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[準備金]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[現金売上金額]'
			SET @agstrQuery = @agstrQuery + ' + [A_日別売上F].[入金金額]'
			SET @agstrQuery = @agstrQuery + ' - [A_日別売上F].[出金金額]'
			SET @agstrQuery = @agstrQuery + ' - [A_日別売上F].[返金金額] AS [日別-計算現金有高]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[ﾚｼﾞ残高] AS [日別-現在金有高]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[金券売上金額] AS [日別-金券]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[過不足] AS [日別-過不足]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[繰越準備金] AS [日別-翌日釣銭額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F].[銀行入金額] AS [日別-銀行預入額]'
			SET @agstrQuery = @agstrQuery + ',累計日別売上.[総売上] AS [累計-総売上]'
			SET @agstrQuery = @agstrQuery + ',累計日別売上.[純売上] AS [累計-純売上]'
			SET @agstrQuery = @agstrQuery + ',累計日別売上.[消費税] AS [累計-消費税]'
			SET @agstrQuery = @agstrQuery + ',累計日別売上予算.[金額] AS [累計-月予算]'
			SET @agstrQuery = @agstrQuery + ',累計日別売上2.[販促対象売上] AS [累計-販促対象売上]'
			SET @agstrQuery = @agstrQuery + ',累計日別売上.[客数] AS [累計-客数]'
			SET @agstrQuery = @agstrQuery + ',原材料小口仕入合計.累計 AS [原材料小口-仕入累計-合計]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC)) % 24 AS [１時間帯状況-時間-01]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 1) % 24 AS [１時間帯状況-時間-02]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 2) % 24 AS [１時間帯状況-時間-03]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 3) % 24 AS [１時間帯状況-時間-04]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 4) % 24 AS [１時間帯状況-時間-05]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 5) % 24 AS [１時間帯状況-時間-06]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 6) % 24 AS [１時間帯状況-時間-07]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 7) % 24 AS [１時間帯状況-時間-08]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 8) % 24 AS [１時間帯状況-時間-09]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 9) % 24 AS [１時間帯状況-時間-10]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 10) % 24 AS [１時間帯状況-時間-11]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 11) % 24 AS [１時間帯状況-時間-12]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 12) % 24 AS [１時間帯状況-時間-13]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 13) % 24 AS [１時間帯状況-時間-14]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 14) % 24 AS [１時間帯状況-時間-15]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 15) % 24 AS [１時間帯状況-時間-16]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 16) % 24 AS [１時間帯状況-時間-17]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 17) % 24 AS [１時間帯状況-時間-18]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 18) % 24 AS [１時間帯状況-時間-19]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 19) % 24 AS [１時間帯状況-時間-20]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 20) % 24 AS [１時間帯状況-時間-21]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 21) % 24 AS [１時間帯状況-時間-22]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 22) % 24 AS [１時間帯状況-時間-23]'
			SET @agstrQuery = @agstrQuery + ',(CAST(LEFT([VM_店舗別勤怠設定].[日付切替時刻],2) AS NUMERIC) + 23) % 24 AS [１時間帯状況-時間-24]'
			SET @agstrQuery = @agstrQuery + ',28 AS [２時間帯状況-時間-1]'
			SET @agstrQuery = @agstrQuery + ',29 AS [２時間帯状況-時間-2]'
			SET @agstrQuery = @agstrQuery + ',51 AS [５時間帯状況-時間-1]'
			SET @agstrQuery = @agstrQuery + ',52 AS [５時間帯状況-時間-2]'
			SET @agstrQuery = @agstrQuery + ',53 AS [５時間帯状況-時間-3]'
			SET @agstrQuery = @agstrQuery + ',54 AS [５時間帯状況-時間-4]'
			SET @agstrQuery = @agstrQuery + ',55 AS [５時間帯状況-時間-5]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯2_1.[出力順] IS NULL THEN NULL ELSE 時間帯2_1.[時間帯名称]+''(''+CAST(時間帯2_1.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯2_1.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯2_1.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯2_1.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN NULL ELSE 時間帯業態2_1.[時間帯名称]+''(''+CAST(時間帯業態2_1.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態2_1.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態2_1.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態2_1.[終了分] AS VARCHAR),2)+'')'' END) END AS [２時間帯状況-時間帯-1]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯2_2.[出力順] IS NULL THEN NULL ELSE 時間帯2_2.[時間帯名称]+''(''+CAST(時間帯2_2.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯2_2.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯2_2.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯2_2.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態2_2.[出力順] IS NULL THEN NULL ELSE 時間帯業態2_2.[時間帯名称]+''(''+CAST(時間帯業態2_2.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態2_2.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態2_2.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態2_2.[終了分] AS VARCHAR),2)+'')'' END) END AS [２時間帯状況-時間帯-2]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_1.[出力順] IS NULL THEN NULL ELSE 時間帯5_1.[時間帯名称]+''(''+CAST(時間帯5_1.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_1.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯5_1.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_1.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態5_1.[出力順] IS NULL THEN NULL ELSE 時間帯業態5_1.[時間帯名称]+''(''+CAST(時間帯業態5_1.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_1.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態5_1.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_1.[終了分] AS VARCHAR),2)+'')'' END) END AS [５時間帯状況-時間帯-1]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_2.[出力順] IS NULL THEN NULL ELSE 時間帯5_2.[時間帯名称]+''(''+CAST(時間帯5_2.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_2.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯5_2.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_2.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態5_2.[出力順] IS NULL THEN NULL ELSE 時間帯業態5_2.[時間帯名称]+''(''+CAST(時間帯業態5_2.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_2.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態5_2.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_2.[終了分] AS VARCHAR),2)+'')'' END) END AS [５時間帯状況-時間帯-2]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_3.[出力順] IS NULL THEN NULL ELSE 時間帯5_3.[時間帯名称]+''(''+CAST(時間帯5_3.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_3.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯5_3.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_3.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態5_3.[出力順] IS NULL THEN NULL ELSE 時間帯業態5_3.[時間帯名称]+''(''+CAST(時間帯業態5_3.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_3.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態5_3.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_3.[終了分] AS VARCHAR),2)+'')'' END) END AS [５時間帯状況-時間帯-3]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_4.[出力順] IS NULL THEN NULL ELSE 時間帯5_4.[時間帯名称]+''(''+CAST(時間帯5_4.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_4.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯5_4.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_4.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態5_4.[出力順] IS NULL THEN NULL ELSE 時間帯業態5_4.[時間帯名称]+''(''+CAST(時間帯業態5_4.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_4.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態5_4.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_4.[終了分] AS VARCHAR),2)+'')'' END) END AS [５時間帯状況-時間帯-4]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_5.[出力順] IS NULL THEN NULL ELSE 時間帯5_5.[時間帯名称]+''(''+CAST(時間帯5_5.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_5.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯5_5.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯5_5.[終了分] AS VARCHAR),2)+'')'' END) ELSE (CASE WHEN 時間帯業態5_5.[出力順] IS NULL THEN NULL ELSE 時間帯業態5_5.[時間帯名称]+''(''+CAST(時間帯業態5_5.[開始時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_5.[開始分] AS VARCHAR),2)+''～''+CAST(時間帯業態5_5.[終了時間] AS VARCHAR)+'':''+RIGHT(''0''+CAST(時間帯業態5_5.[終了分] AS VARCHAR),2)+'')'' END) END AS [５時間帯状況-時間帯-5]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯2_1.[出力順] IS NULL THEN NULL ELSE (時間帯2_1.[開始時間] * 60 + 時間帯2_1.[開始分]) END) ELSE (CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN NULL ELSE (時間帯業態2_1.[開始時間] * 60 + 時間帯業態2_1.[開始分]) END) END AS [２時間帯状況-時間開始-1]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯2_2.[出力順] IS NULL THEN NULL ELSE (時間帯2_2.[開始時間] * 60 + 時間帯2_2.[開始分]) END) ELSE (CASE WHEN 時間帯業態2_2.[出力順] IS NULL THEN NULL ELSE (時間帯業態2_2.[開始時間] * 60 + 時間帯業態2_2.[開始分]) END) END AS [２時間帯状況-時間開始-2]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_1.[出力順] IS NULL THEN NULL ELSE (時間帯5_1.[開始時間] * 60 + 時間帯5_1.[開始分]) END) ELSE (CASE WHEN 時間帯業態5_1.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_1.[開始時間] * 60 + 時間帯業態5_1.[開始分]) END) END AS [５時間帯状況-時間開始-1]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_2.[出力順] IS NULL THEN NULL ELSE (時間帯5_2.[開始時間] * 60 + 時間帯5_2.[開始分]) END) ELSE (CASE WHEN 時間帯業態5_2.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_2.[開始時間] * 60 + 時間帯業態5_2.[開始分]) END) END AS [５時間帯状況-時間開始-2]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_3.[出力順] IS NULL THEN NULL ELSE (時間帯5_3.[開始時間] * 60 + 時間帯5_3.[開始分]) END) ELSE (CASE WHEN 時間帯業態5_3.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_3.[開始時間] * 60 + 時間帯業態5_3.[開始分]) END) END AS [５時間帯状況-時間開始-3]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_4.[出力順] IS NULL THEN NULL ELSE (時間帯5_4.[開始時間] * 60 + 時間帯5_4.[開始分]) END) ELSE (CASE WHEN 時間帯業態5_4.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_4.[開始時間] * 60 + 時間帯業態5_4.[開始分]) END) END AS [５時間帯状況-時間開始-4]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_5.[出力順] IS NULL THEN NULL ELSE (時間帯5_5.[開始時間] * 60 + 時間帯5_5.[開始分]) END) ELSE (CASE WHEN 時間帯業態5_5.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_5.[開始時間] * 60 + 時間帯業態5_5.[開始分]) END) END AS [５時間帯状況-時間開始-5]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯2_1.[出力順] IS NULL THEN NULL ELSE (時間帯2_1.[終了時間] * 60 + 時間帯2_1.[終了分]) END) ELSE (CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN NULL ELSE (時間帯業態2_1.[終了時間] * 60 + 時間帯業態2_1.[終了分]) END) END AS [２時間帯状況-時間終了-1]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯2_2.[出力順] IS NULL THEN NULL ELSE (時間帯2_2.[終了時間] * 60 + 時間帯2_2.[終了分]) END) ELSE (CASE WHEN 時間帯業態2_2.[出力順] IS NULL THEN NULL ELSE (時間帯業態2_2.[終了時間] * 60 + 時間帯業態2_2.[終了分]) END) END AS [２時間帯状況-時間終了-2]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_1.[出力順] IS NULL THEN NULL ELSE (時間帯5_1.[終了時間] * 60 + 時間帯5_1.[終了分]) END) ELSE (CASE WHEN 時間帯業態5_1.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_1.[終了時間] * 60 + 時間帯業態5_1.[終了分]) END) END AS [５時間帯状況-時間終了-1]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_2.[出力順] IS NULL THEN NULL ELSE (時間帯5_2.[終了時間] * 60 + 時間帯5_2.[終了分]) END) ELSE (CASE WHEN 時間帯業態5_2.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_2.[終了時間] * 60 + 時間帯業態5_2.[終了分]) END) END AS [５時間帯状況-時間終了-2]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_3.[出力順] IS NULL THEN NULL ELSE (時間帯5_3.[終了時間] * 60 + 時間帯5_3.[終了分]) END) ELSE (CASE WHEN 時間帯業態5_3.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_3.[終了時間] * 60 + 時間帯業態5_3.[終了分]) END) END AS [５時間帯状況-時間終了-3]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_4.[出力順] IS NULL THEN NULL ELSE (時間帯5_4.[終了時間] * 60 + 時間帯5_4.[終了分]) END) ELSE (CASE WHEN 時間帯業態5_4.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_4.[終了時間] * 60 + 時間帯業態5_4.[終了分]) END) END AS [５時間帯状況-時間終了-4]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN 時間帯業態2_1.[出力順] IS NULL THEN (CASE WHEN 時間帯5_5.[出力順] IS NULL THEN NULL ELSE (時間帯5_5.[終了時間] * 60 + 時間帯5_5.[終了分]) END) ELSE (CASE WHEN 時間帯業態5_5.[出力順] IS NULL THEN NULL ELSE (時間帯業態5_5.[終了時間] * 60 + 時間帯業態5_5.[終了分]) END) END AS [５時間帯状況-時間終了-5]'
			SET @agstrQuery = @agstrQuery + ',1440 - (CAST(LEFT(ISNULL([M_ｼﾌﾄ基本].[開始時間],0), 2) AS NUMERIC) * 60) AS [シフト用補正時間]'
			SET @agstrQuery = @agstrQuery + ',日別勤怠.[社員実労H] AS [勤怠-社員労働時間]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(勤怠基本_企業.[勤怠使用区分], 1) = 2'
			SET @agstrQuery = @agstrQuery + ' THEN 0' --勤怠2018移行済みの場合、後から[勤怠-社員人件費]をUPDATE再計算
			SET @agstrQuery = @agstrQuery + ' ELSE'
			SET @agstrQuery = @agstrQuery + ' CASE WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 1'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 2'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額3, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 3'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次社員勤怠サブ.ｶｳﾝﾄ金額3, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' ELSE'
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ' END AS [勤怠-社員人件費]'
			SET @agstrQuery = @agstrQuery + ',日別勤怠.[PA実労H] AS [勤怠-PA労働時間]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(勤怠基本_企業.[勤怠使用区分], 1) = 2'
			SET @agstrQuery = @agstrQuery + ' THEN 0' --勤怠2018移行済みの場合、後から[勤怠-PA人件費]をUPDATE再計算
			SET @agstrQuery = @agstrQuery + ' ELSE'
			SET @agstrQuery = @agstrQuery + ' CASE WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 1'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 2'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 3'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(日次ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' ELSE'
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ' END AS [勤怠-PA人件費]'
			SET @agstrQuery = @agstrQuery + ',ISNULL(日別勤怠累計.[社員実労H], 0) + ISNULL(日別勤怠累計.[PA実労H], 0) AS [勤怠累計-総労働時間]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(勤怠基本_企業.[勤怠使用区分], 1) = 2'
			SET @agstrQuery = @agstrQuery + ' THEN 0' --勤怠2018移行済みの場合、後から[勤怠累計-総人件費]をUPDATE再計算
			SET @agstrQuery = @agstrQuery + ' ELSE'
			SET @agstrQuery = @agstrQuery + ' CASE WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 1'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 2'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額3, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額3, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額3, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN ISNULL([M_勤怠基本].[人件費表示区分], 0) = 3'
			SET @agstrQuery = @agstrQuery + ' THEN '
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額3, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額3, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額1, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額2, 0) + ISNULL(累計社員勤怠サブ.ｶｳﾝﾄ金額3, 0) + ISNULL(累計ＰＡ勤怠サブ.ｶｳﾝﾄ金額3, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' ELSE'
			SET @agstrQuery = @agstrQuery + '(CASE WHEN [M_勤怠基本].[金額計算端数] = 0'
			SET @agstrQuery = @agstrQuery + ' THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN [M_勤怠基本].[金額計算端数] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ' END AS [勤怠累計-総人件費]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数] AS [日別-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額] AS [日別-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：金額]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[会計前一括取消件数] AS [日別-会計前一括取消：回数]'
			SET @agstrQuery = @agstrQuery + ',[A_日別売上F2].[会計前一括取消金額] AS [日別-会計前一括取消：金額]'
			SET @agstrQuery = @agstrQuery + ',CASE WHEN [M_発注ｺﾝﾄﾛｰﾙ].[発注支援方式_日単位必要数量発注方式] = 1'
			SET @agstrQuery = @agstrQuery + ' THEN [M_企業修正].[営業日報_仕入原価算出元単価]'
			SET @agstrQuery = @agstrQuery + ' ELSE 0'
			SET @agstrQuery = @agstrQuery + ' END AS [仕入原価-算出方法]'
			SET @agstrQuery = @agstrQuery + ' '
			SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_店舗]'
			SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
			SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.FC店舗設定 = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上基本]'
			SET @agstrQuery = @agstrQuery + '  ON [M_売上基本].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[ﾛｸﾞｲﾝ企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上基本] AS 端数値引区分用売上基本'
			SET @agstrQuery = @agstrQuery + '  ON 端数値引区分用売上基本.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本]'
			SET @agstrQuery = @agstrQuery + '  ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD])'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本] AS 勤怠基本_企業'
			SET @agstrQuery = @agstrQuery + '  ON 勤怠基本_企業.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_ｼﾌﾄ基本]'
			SET @agstrQuery = @agstrQuery + '  ON [M_ｼﾌﾄ基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD])'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_発注ｺﾝﾄﾛｰﾙ]'
			SET @agstrQuery = @agstrQuery + '  ON [M_発注ｺﾝﾄﾛｰﾙ].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正]'
			SET @agstrQuery = @agstrQuery + '  ON [M_企業修正].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			-- 時間帯2_1～2、時間帯5_1～5、時間帯業態2_1～2、時間帯業態5_1～5
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯2] AS 時間帯2_1'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯2_1.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯2_1.[出力順] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯2] AS 時間帯2_2'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯2_2.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯2_2.[出力順] = 2'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯] AS 時間帯5_1'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯5_1.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯5_1.[出力順] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯] AS 時間帯5_2'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯5_2.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯5_2.[出力順] = 2'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯] AS 時間帯5_3'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯5_3.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯5_3.[出力順] = 3'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯] AS 時間帯5_4'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯5_4.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯5_4.[出力順] = 4'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯] AS 時間帯5_5'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯5_5.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯5_5.[出力順] = 5'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態2] AS 時間帯業態2_1'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態2_1.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態2_1.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態2_1.[出力順] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態2] AS 時間帯業態2_2'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態2_2.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態2_2.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態2_2.[出力順] = 2'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態] AS 時間帯業態5_1'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態5_1.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_1.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_1.[出力順] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態] AS 時間帯業態5_2'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態5_2.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_2.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_2.[出力順] = 2'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態] AS 時間帯業態5_3'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態5_3.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_3.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_3.[出力順] = 3'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態] AS 時間帯業態5_4'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態5_4.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_4.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_4.[出力順] = 4'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_時間帯業態] AS 時間帯業態5_5'
			SET @agstrQuery = @agstrQuery + '  ON 時間帯業態5_5.[企業CD] = [M_店舗].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_5.[業態CD] = [M_店舗].[業態CD]'
			SET @agstrQuery = @agstrQuery + ' AND 時間帯業態5_5.[出力順] = 5'
			-- VM_店舗別勤怠設定
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [VM_店舗別勤怠設定]'
			SET @agstrQuery = @agstrQuery + '  ON [VM_店舗別勤怠設定].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [VM_店舗別勤怠設定].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- A_日別売上F、A_日別売上F2、A_日別売上予算F、A_日別値引明細F、A_日別売上支払明細F、A_日別売上支払明細F2
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [A_日別売上F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上F].[売上日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上F2',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [A_日別売上F2].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上F2].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上F2].[売上日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上予算F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [A_日別売上予算F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上予算F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上予算F].[売上日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別値引明細F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [A_日別値引明細F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別値引明細F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別値引明細F].[売上日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上支払明細F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [A_日別売上支払明細F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上支払明細F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上支払明細F].[売上日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上支払明細F2',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [A_日別売上支払明細F2].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上支払明細F2].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND [A_日別売上支払明細F2].[売上日] = @uriageDate'
			-- 累計日別売上、累計日別売上2、累計日別売上予算
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [A_日別売上F].[企業CD],[店舗CD],SUM([総売上]) AS [総売上],SUM([純売上]) AS [純売上],SUM([消費税]) AS [消費税],SUM([客数]) AS [客数]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [A_日別売上F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [売上日] >= @getsudoDateF AND [売上日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [A_日別売上F].[企業CD],[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計日別売上'
			SET @agstrQuery = @agstrQuery + '  ON 累計日別売上.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計日別売上.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [A_日別売上F2].[企業CD],[店舗CD],SUM([販促対象売上]) AS [販促対象売上]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上F2',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [A_日別売上F2].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [売上日] >= @getsudoDateF AND [売上日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [A_日別売上F2].[企業CD],[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計日別売上2'
			SET @agstrQuery = @agstrQuery + '  ON 累計日別売上2.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計日別売上2.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [A_日別売上予算F].[企業CD],[店舗CD],SUM([金額]) AS [金額]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('A_日別売上予算F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [A_日別売上予算F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [売上日] >= @getsudoDateF AND [売上日] <= @uriageDate GROUP BY [A_日別売上予算F].[企業CD],[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計日別売上予算'
			SET @agstrQuery = @agstrQuery + '  ON 累計日別売上予算.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計日別売上予算.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 原材料小口仕入合計
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [F_小口現金出金F].[企業CD],[店舗CD],SUM([金額]) AS 累計'
			SET @agstrQuery = @agstrQuery + ' FROM [F_小口現金出金F]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_小口現金科目] ON [M_小口現金科目].[企業CD] = [F_小口現金出金F].[企業CD] AND [M_小口現金科目].[科目CD] = [F_小口現金出金F].[科目CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [F_小口現金出金F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [年月日] >= @getsudoDateF AND [年月日] <= @uriageDate AND [M_小口現金科目].[経費区分] = 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [F_小口現金出金F].[企業CD],[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 原材料小口仕入合計'
			SET @agstrQuery = @agstrQuery + '  ON 原材料小口仕入合計.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 原材料小口仕入合計.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 日別勤怠、日別勤怠累計
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD],[B_日別実働時間F].[年月日],SUM([社員実労H]) AS [社員実労H],SUM([社員人件費]) AS [社員人件費],SUM([PA実労H]) AS [PA実労H],SUM([PA人件費]) AS [PA人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_日別実働時間F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' WHERE [B_日別実働時間F].[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD],[B_日別実働時間F].[年月日]'
			SET @agstrQuery = @agstrQuery + ') AS 日別勤怠'
			SET @agstrQuery = @agstrQuery + '  ON 日別勤怠.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別勤怠.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別勤怠.[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD],SUM([社員実労H]) AS [社員実労H],SUM([社員人件費]) AS [社員人件費],SUM([PA実労H]) AS [PA実労H],SUM([PA人件費]) AS [PA人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_日別実働時間F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [B_日別実働時間F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_日別実働時間F].[年月日] >= @getsudoDateF AND [B_日別実働時間F].[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日別勤怠累計'
			SET @agstrQuery = @agstrQuery + '  ON 日別勤怠累計.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別勤怠累計.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 日別実働社員月給、累計実働社員月給
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗]'
			SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
			SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.[ＦＣ店舗設定] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定] AS 標準勤務区分設定'
			SET @agstrQuery = @agstrQuery + '  ON 標準勤務区分設定.[企業CD] = 0'
			SET @agstrQuery = @agstrQuery + ' AND 標準勤務区分設定.[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定]'
			SET @agstrQuery = @agstrQuery + '  ON [M_勤怠基本勤務区分設定].[企業CD] = IsNull(FC判定用企業修正.[企業CD], B_勤怠F.[企業CD])'
			SET @agstrQuery = @agstrQuery + ' AND [M_勤怠基本勤務区分設定].[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' AND ISNULL([M_勤怠基本勤務区分設定].[種別], 標準勤務区分設定.[種別]) <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ') AS 日別実働社員月給'
			SET @agstrQuery = @agstrQuery + '  ON 日別実働社員月給.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別実働社員月給.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別実働社員月給.[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗]'
			SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業]'
			SET @agstrQuery = @agstrQuery + '  ON [M_企業].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
			SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.[ＦＣ店舗設定] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定] AS 標準勤務区分設定'
			SET @agstrQuery = @agstrQuery + '  ON 標準勤務区分設定.[企業CD] = 0'
			SET @agstrQuery = @agstrQuery + ' AND 標準勤務区分設定.[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定]'
			SET @agstrQuery = @agstrQuery + '  ON [M_勤怠基本勤務区分設定].[企業CD] = IsNull(FC判定用企業修正.[企業CD], B_勤怠F.[企業CD])'
			SET @agstrQuery = @agstrQuery + ' AND [M_勤怠基本勤務区分設定].[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' WHERE B_勤怠F.[年月日] >= @getsudoDateF AND B_勤怠F.[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' AND ISNULL([M_勤怠基本勤務区分設定].[種別], 標準勤務区分設定.[種別]) <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計実働社員月給'
			SET @agstrQuery = @agstrQuery + '  ON 累計実働社員月給.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計実働社員月給.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 日別実働ＰＡ月給、累計実働ＰＡ月給
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗]'
			SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
			SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.[ＦＣ店舗設定] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定] AS 標準勤務区分設定'
			SET @agstrQuery = @agstrQuery + '  ON 標準勤務区分設定.[企業CD] = 0'
			SET @agstrQuery = @agstrQuery + ' AND 標準勤務区分設定.[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定]'
			SET @agstrQuery = @agstrQuery + '  ON [M_勤怠基本勤務区分設定].[企業CD] = IsNull(FC判定用企業修正.[企業CD], B_勤怠F.[企業CD])'
			SET @agstrQuery = @agstrQuery + ' AND [M_勤怠基本勤務区分設定].[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' AND ISNULL([M_勤怠基本勤務区分設定].[種別], 標準勤務区分設定.[種別]) <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ') AS 日別実働ＰＡ月給'
			SET @agstrQuery = @agstrQuery + '  ON 日別実働ＰＡ月給.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別実働ＰＡ月給.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別実働ＰＡ月給.[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = B_勤怠F.[社員CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗]'
			SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業]'
			SET @agstrQuery = @agstrQuery + '  ON [M_企業].[企業CD] = B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
			SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.[ＦＣ店舗設定] = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定] AS 標準勤務区分設定'
			SET @agstrQuery = @agstrQuery + '  ON 標準勤務区分設定.[企業CD] = 0'
			SET @agstrQuery = @agstrQuery + ' AND 標準勤務区分設定.[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本勤務区分設定]'
			SET @agstrQuery = @agstrQuery + '  ON [M_勤怠基本勤務区分設定].[企業CD] = IsNull(FC判定用企業修正.[企業CD], B_勤怠F.[企業CD])'
			SET @agstrQuery = @agstrQuery + ' AND [M_勤怠基本勤務区分設定].[区分] = B_勤怠F.[勤務区分]'
			SET @agstrQuery = @agstrQuery + ' WHERE B_勤怠F.[年月日] >= @getsudoDateF AND B_勤怠F.[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' AND ISNULL([M_勤怠基本勤務区分設定].[種別], 標準勤務区分設定.[種別]) <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY'
			SET @agstrQuery = @agstrQuery + ' B_勤怠F.[企業CD]'
			SET @agstrQuery = @agstrQuery + ',B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計実働ＰＡ月給'
			SET @agstrQuery = @agstrQuery + '  ON 累計実働ＰＡ月給.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計実働ＰＡ月給.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 日次社員勤怠サブ、累計社員勤怠サブ
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT B_勤怠F.[企業CD],B_勤怠F.[店舗CD],B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[交通費]) AS 交通費,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額1]) AS ｶｳﾝﾄ金額1,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額2]) AS ｶｳﾝﾄ金額2,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額3]) AS ｶｳﾝﾄ金額3'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD] AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD] AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = B_勤怠F.[企業CD] AND [M_社員].[社員CD] = B_勤怠F.[社員CD] AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY B_勤怠F.[企業CD],B_勤怠F.[店舗CD],B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ') AS 日次社員勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 日次社員勤怠サブ.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日次社員勤怠サブ.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日次社員勤怠サブ.[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT B_勤怠F.[企業CD],B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[交通費]) AS 交通費,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額1]) AS ｶｳﾝﾄ金額1,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額2]) AS ｶｳﾝﾄ金額2,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額3]) AS ｶｳﾝﾄ金額3'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD] AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD] AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = B_勤怠F.[企業CD] AND [M_社員].[社員CD] = B_勤怠F.[社員CD] AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON B_勤怠F.[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE B_勤怠F.[年月日] >= @getsudoDateF AND B_勤怠F.[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY B_勤怠F.[企業CD],B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計社員勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 累計社員勤怠サブ.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計社員勤怠サブ.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 日次ＰＡ勤怠サブ、累計ＰＡ勤怠サブ
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT B_勤怠F.[企業CD],B_勤怠F.[店舗CD],B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[交通費]) AS 交通費,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額1]) AS ｶｳﾝﾄ金額1,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額2]) AS ｶｳﾝﾄ金額2,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額3]) AS ｶｳﾝﾄ金額3'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD] AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD] AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = B_勤怠F.[企業CD] AND [M_社員].[社員CD] = B_勤怠F.[社員CD] AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY B_勤怠F.[企業CD],B_勤怠F.[店舗CD],B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ') AS 日次ＰＡ勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 日次ＰＡ勤怠サブ.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日次ＰＡ勤怠サブ.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日次ＰＡ勤怠サブ.[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT B_勤怠F.[企業CD],B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[交通費]) AS 交通費,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額1]) AS ｶｳﾝﾄ金額1,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額2]) AS ｶｳﾝﾄ金額2,SUM(B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額3]) AS ｶｳﾝﾄ金額3'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON B_勤怠ｻﾌﾞF.[企業CD] = B_勤怠F.[企業CD] AND B_勤怠ｻﾌﾞF.[社員CD] = B_勤怠F.[社員CD] AND B_勤怠ｻﾌﾞF.[年月日] = B_勤怠F.[年月日]'
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = B_勤怠F.[企業CD] AND [M_社員].[社員CD] = B_勤怠F.[社員CD] AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON B_勤怠F.[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE B_勤怠F.[年月日] >= @getsudoDateF AND B_勤怠F.[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY B_勤怠F.[企業CD],B_勤怠F.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計ＰＡ勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 累計ＰＡ勤怠サブ.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計ＰＡ勤怠サブ.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 売上区分明細
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' [M_売上区分].[企業CD]'
			SET @agstrQuery = @agstrQuery + ',[M_売上区分].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  1 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称01'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  2 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称02'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  3 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称03'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  4 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称04'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  5 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称05'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  6 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称06'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  7 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称07'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  8 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称08'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  9 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称09'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 10 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称10'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 11 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称11'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 12 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称12'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 13 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称13'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 14 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称14'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 15 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称15'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 16 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称16'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 17 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称17'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 18 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称18'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 19 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称19'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 20 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称20'
			SET @agstrQuery = @agstrQuery + ' FROM [M_売上区分] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' GROUP BY'
			SET @agstrQuery = @agstrQuery + ' [M_売上区分].[企業CD]'
			SET @agstrQuery = @agstrQuery + ',[M_売上区分].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 売上区分明細'
			SET @agstrQuery = @agstrQuery + '  ON 売上区分明細.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 売上区分明細.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
			-- 売上区分明細企業
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' [M_売上区分].[企業CD]'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  1 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称01'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  2 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称02'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  3 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称03'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  4 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称04'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  5 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称05'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  6 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称06'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  7 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称07'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  8 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称08'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] =  9 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称09'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 10 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称10'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 11 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称11'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 12 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称12'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 13 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称13'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 14 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称14'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 15 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称15'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 16 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称16'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 17 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称17'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 18 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称18'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 19 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称19'
			SET @agstrQuery = @agstrQuery + ',MAX(CASE WHEN [M_売上区分].[売上区分CD] = 20 THEN [M_売上区分].[支払項目名] ELSE '''' END) AS 名称20'
			SET @agstrQuery = @agstrQuery + ' FROM [M_売上区分] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_売上区分].[店舗CD] = 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY'
			SET @agstrQuery = @agstrQuery + ' [M_売上区分].[企業CD]'
			SET @agstrQuery = @agstrQuery + ') AS 売上区分明細企業'
			SET @agstrQuery = @agstrQuery + '  ON 売上区分明細企業.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
			-- WHERE句以降
			SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = @sessionId'
			SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] = @createDate'
			SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD] = @kigyoCode'
			SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD] = @tenpoCode'
			SET @agstrQuery = @agstrQuery + ' ORDER BY'
			SET @agstrQuery = @agstrQuery + '  [SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' ,[作成日時]'
			SET @agstrQuery = @agstrQuery + ' ,[A_日別売上F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' ,[A_日別売上F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' OPTION(RECOMPILE);'
			-- パラメータ
			SET @agstrParam=N'@sessionId varchar(20), @createDate varchar(19), @kigyoCode numeric(8,0), @tenpoCode numeric(4, 0), @getsudoDateF varchar(10), @uriageDate varchar(10)'
			-- SQL実行
			-- SELECT @agstrQuery AS INSERTテンポス,@agstrParam AS パラメータ, @varSessionID AS sessionId, @varCreateDate AS createDate, @numKigyoCode AS kigyoCod, @numTenpoCode AS tenpoCode, @varGetsudoDateF AS getsudoDateF, @targetDate AS uriageDate
			EXECUTE sp_executesql @agstrQuery, @agstrParam, @sessionId=@varSessionID, @createDate=@varCreateDate, @kigyoCode=@numKigyoCode, @tenpoCode=@numTenpoCode, @getsudoDateF=@varGetsudoDateF, @uriageDate=@targetDate
			
			-- 勤怠2018移行済みの企業（※ISNULL(勤怠基本_企業.[勤怠使用区分], 1) = 2）について、[WTA_営業日報テンポス]の実績人件費系３項目を再計算してUPDATE
			SET @agstrQuery = ''
			SET @agstrQuery = @agstrQuery + 'UPDATE [WTA_営業日報テンポス] SET'
			SET @agstrQuery = @agstrQuery + ' [勤怠-社員人件費] = TMP.[勤怠-社員人件費]'
			SET @agstrQuery = @agstrQuery + ',[勤怠-PA人件費] = TMP.[勤怠-PA人件費]'
			SET @agstrQuery = @agstrQuery + ',[勤怠累計-総人件費] = TMP.[勤怠累計-総人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM '
			SET @agstrQuery = @agstrQuery + '(SELECT'
			SET @agstrQuery = @agstrQuery + ' [WTA_営業日報テンポス].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[作成日時]'
			SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[店舗CD]'
			--[勤怠-社員人件費]
			SET @agstrQuery = @agstrQuery + ',CASE ISNULL([M_勤怠基本].[人件費表示区分], 0)'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN 2 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.カウント金額, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN 3 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0) + ISNULL(日次社員勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0) + ISNULL(日次社員勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0) + ISNULL(日次社員勤怠サブ.交通費, 0) + ISNULL(日次社員勤怠サブ.カウント金額, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' ELSE '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[社員人件費], 0) + ISNULL(日別実働社員月給.[月給人件費], 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' END AS [勤怠-社員人件費]'
			--[勤怠-PA人件費]
			SET @agstrQuery = @agstrQuery + ',CASE ISNULL([M_勤怠基本].[人件費表示区分], 0)'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN 2 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.カウント金額, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN 3 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0) + ISNULL(日次ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0) + ISNULL(日次ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0) + ISNULL(日次ＰＡ勤怠サブ.交通費, 0) + ISNULL(日次ＰＡ勤怠サブ.カウント金額, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' ELSE '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠.[PA人件費], 0) + ISNULL(日別実働ＰＡ月給.[月給人件費], 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' END AS [勤怠-PA人件費]'
			--[勤怠累計-総人件費]
			SET @agstrQuery = @agstrQuery + ',CASE ISNULL([M_勤怠基本].[人件費表示区分], 0)'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN 2 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.カウント金額, 0) + ISNULL(累計ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.カウント金額, 0) + ISNULL(累計ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.カウント金額, 0) + ISNULL(累計ＰＡ勤怠サブ.カウント金額, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' WHEN 3 THEN '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0) + ISNULL(累計社員勤怠サブ.カウント金額, 0) + ISNULL(累計ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0) + ISNULL(累計社員勤怠サブ.カウント金額, 0) + ISNULL(累計ＰＡ勤怠サブ.カウント金額, 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0) + ISNULL(累計社員勤怠サブ.交通費, 0) + ISNULL(累計ＰＡ勤怠サブ.交通費, 0) + ISNULL(累計社員勤怠サブ.カウント金額, 0) + ISNULL(累計ＰＡ勤怠サブ.カウント金額, 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' ELSE '
			SET @agstrQuery = @agstrQuery + '(CASE [M_勤怠基本].[金額計算端数]'
			SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN CEILING(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN FLOOR(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0))'
			SET @agstrQuery = @agstrQuery + ' ELSE ROUND(ISNULL(日別勤怠累計.[社員人件費], 0) + ISNULL(日別勤怠累計.[PA人件費], 0) + ISNULL(累計実働社員月給.[月給人件費], 0) + ISNULL(累計実働ＰＡ月給.[月給人件費], 0), 0)'
			SET @agstrQuery = @agstrQuery + ' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' END AS [勤怠累計-総人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM [WTA_営業日報テンポス] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + '   ON [M_店舗].[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + '  AND [M_店舗].[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正]'
			SET @agstrQuery = @agstrQuery + '   AS FC判定用企業修正 WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + '   ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
			SET @agstrQuery = @agstrQuery + '  AND FC判定用企業修正.FC店舗設定 = 1'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + '   ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [WTA_営業日報テンポス].[企業CD])'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_勤怠基本] AS 勤怠基本_企業'
			SET @agstrQuery = @agstrQuery + '  ON 勤怠基本_企業.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			-- 日別勤怠、日別勤怠累計
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD],SUM([社員人件費]) AS [社員人件費],SUM([PA人件費]) AS [PA人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_日別実働時間F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' WHERE [B_日別実働時間F].[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日別勤怠'
			SET @agstrQuery = @agstrQuery + '  ON 日別勤怠.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別勤怠.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD],SUM([社員人件費]) AS [社員人件費],SUM([PA人件費]) AS [PA人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_日別実働時間F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [B_日別実働時間F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_日別実働時間F].[年月日] >= @getsudoDateF AND [B_日別実働時間F].[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_日別実働時間F].[企業CD],[B_日別実働時間F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日別勤怠累計'
			SET @agstrQuery = @agstrQuery + '  ON 日別勤怠累計.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別勤怠累計.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			-- 日別実働社員月給、累計実働社員月給
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] BETWEEN @uriageDate AND @uriageDate'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠実績F].[実労働時間] = 0'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日別実働社員月給'
			SET @agstrQuery = @agstrQuery + '  ON 日別実働社員月給.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別実働社員月給.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] BETWEEN @getsudoDateF AND @uriageDate'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠実績F].[実労働時間] = 0'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計実働社員月給'
			SET @agstrQuery = @agstrQuery + '  ON 累計実働社員月給.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計実働社員月給.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			-- 日別実働ＰＡ月給、累計実働ＰＡ月給
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + '  ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] BETWEEN @uriageDate AND @uriageDate'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠実績F].[実労働時間] = 0'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日別実働ＰＡ月給'
			SET @agstrQuery = @agstrQuery + '  ON 日別実働ＰＡ月給.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日別実働ＰＡ月給.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@beginMinDate,@targetDate,@strKigyoCdList,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠ｻﾌﾞF',@beginMinDate,@targetDate,@strKigyoCdList,'','')
			SET @agstrQuery = @agstrQuery + '  ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_社員]'
			SET @agstrQuery = @agstrQuery + '  ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] BETWEEN @getsudoDateF AND @uriageDate'
			SET @agstrQuery = @agstrQuery + ' AND [B_勤怠実績F].[実労働時間] = 0'
			SET @agstrQuery = @agstrQuery + ' AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計実働ＰＡ月給'
			SET @agstrQuery = @agstrQuery + '  ON 累計実働ＰＡ月給.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計実働ＰＡ月給.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			-- 日次社員勤怠サブ、累計社員勤怠サブ
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[交通費]) AS 交通費'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[ｶｳﾝﾄ金額1]+[B_勤怠実績F].[ｶｳﾝﾄ金額2]+[B_勤怠実績F].[ｶｳﾝﾄ金額3]+[B_勤怠実績F].[ｶｳﾝﾄ金額4]+[B_勤怠実績F].[ｶｳﾝﾄ金額5])'
			SET @agstrQuery = @agstrQuery + '+ISNULL(SUM([B_応援実績F].[ｶｳﾝﾄ金額1]+[B_応援実績F].[ｶｳﾝﾄ金額2]+[B_応援実績F].[ｶｳﾝﾄ金額3]+[B_応援実績F].[ｶｳﾝﾄ金額4]+[B_応援実績F].[ｶｳﾝﾄ金額5]), 0) AS カウント金額'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD] AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD] AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_応援実績F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON [B_応援実績F].[企業CD] = [B_勤怠実績F].[企業CD] AND [B_応援実績F].[社員CD] = [B_勤怠実績F].[社員CD] AND [B_応援実績F].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日次社員勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 日次社員勤怠サブ.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日次社員勤怠サブ.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[交通費]) AS 交通費'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[ｶｳﾝﾄ金額1]+[B_勤怠実績F].[ｶｳﾝﾄ金額2]+[B_勤怠実績F].[ｶｳﾝﾄ金額3]+[B_勤怠実績F].[ｶｳﾝﾄ金額4]+[B_勤怠実績F].[ｶｳﾝﾄ金額5])'
			SET @agstrQuery = @agstrQuery + '+ISNULL(SUM([B_応援実績F].[ｶｳﾝﾄ金額1]+[B_応援実績F].[ｶｳﾝﾄ金額2]+[B_応援実績F].[ｶｳﾝﾄ金額3]+[B_応援実績F].[ｶｳﾝﾄ金額4]+[B_応援実績F].[ｶｳﾝﾄ金額5]), 0) AS カウント金額'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD] AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD] AND [M_社員].[社員区分] = 0'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [B_勤怠実績F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_応援実績F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON [B_応援実績F].[企業CD] = [B_勤怠実績F].[企業CD] AND [B_応援実績F].[社員CD] = [B_勤怠実績F].[社員CD] AND [B_応援実績F].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] >= @getsudoDateF AND [B_勤怠実績F].[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計社員勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 累計社員勤怠サブ.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計社員勤怠サブ.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			-- 日次ＰＡ勤怠サブ、累計ＰＡ勤怠サブ
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[交通費]) AS 交通費'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[ｶｳﾝﾄ金額1]+[B_勤怠実績F].[ｶｳﾝﾄ金額2]+[B_勤怠実績F].[ｶｳﾝﾄ金額3]+[B_勤怠実績F].[ｶｳﾝﾄ金額4]+[B_勤怠実績F].[ｶｳﾝﾄ金額5])'
			SET @agstrQuery = @agstrQuery + '+ISNULL(SUM([B_応援実績F].[ｶｳﾝﾄ金額1]+[B_応援実績F].[ｶｳﾝﾄ金額2]+[B_応援実績F].[ｶｳﾝﾄ金額3]+[B_応援実績F].[ｶｳﾝﾄ金額4]+[B_応援実績F].[ｶｳﾝﾄ金額5]), 0) AS カウント金額'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD] AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD] AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_応援実績F',@targetDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON [B_応援実績F].[企業CD] = [B_勤怠実績F].[企業CD] AND [B_応援実績F].[社員CD] = [B_勤怠実績F].[社員CD] AND [B_応援実績F].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] = @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 日次ＰＡ勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 日次ＰＡ勤怠サブ.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 日次ＰＡ勤怠サブ.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN '
			SET @agstrQuery = @agstrQuery + '(SELECT [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[交通費]) AS 交通費'
			SET @agstrQuery = @agstrQuery + ',SUM([B_勤怠実績F].[ｶｳﾝﾄ金額1]+[B_勤怠実績F].[ｶｳﾝﾄ金額2]+[B_勤怠実績F].[ｶｳﾝﾄ金額3]+[B_勤怠実績F].[ｶｳﾝﾄ金額4]+[B_勤怠実績F].[ｶｳﾝﾄ金額5])'
			SET @agstrQuery = @agstrQuery + '+ISNULL(SUM([B_応援実績F].[ｶｳﾝﾄ金額1]+[B_応援実績F].[ｶｳﾝﾄ金額2]+[B_応援実績F].[ｶｳﾝﾄ金額3]+[B_応援実績F].[ｶｳﾝﾄ金額4]+[B_応援実績F].[ｶｳﾝﾄ金額5]), 0) AS カウント金額'
			SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('B_勤怠実績F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_社員] ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD] AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD] AND [M_社員].[社員区分] <> 0'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [B_勤怠実績F].[企業CD]=[M_企業].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('B_応援実績F',@beginMinDate,@targetDate,@varKigyoCode,'','')
			SET @agstrQuery = @agstrQuery + ' ON [B_応援実績F].[企業CD] = [B_勤怠実績F].[企業CD] AND [B_応援実績F].[社員CD] = [B_勤怠実績F].[社員CD] AND [B_応援実績F].[年月日] = [B_勤怠実績F].[年月日]'
			SET @agstrQuery = @agstrQuery + ' WHERE [B_勤怠実績F].[年月日] >= @getsudoDateF AND [B_勤怠実績F].[年月日] <= @uriageDate'
			SET @agstrQuery = @agstrQuery + ' GROUP BY [B_勤怠実績F].[企業CD],[B_勤怠実績F].[店舗CD]'
			SET @agstrQuery = @agstrQuery + ') AS 累計ＰＡ勤怠サブ'
			SET @agstrQuery = @agstrQuery + '  ON 累計ＰＡ勤怠サブ.[企業CD] = [WTA_営業日報テンポス].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND 累計ＰＡ勤怠サブ.[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
			-- WHERE句以降
			SET @agstrQuery = @agstrQuery + ' WHERE [WTA_営業日報テンポス].[SESSIONID] = @sessionId'
			SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[作成日時] = @createDate'
			SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[企業CD] = @kigyoCode'
			SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[店舗CD] = @tenpoCode'
			SET @agstrQuery = @agstrQuery + ' AND ISNULL(勤怠基本_企業.[勤怠使用区分], 1) = 2'
			SET @agstrQuery = @agstrQuery + ') AS TMP'
			SET @agstrQuery = @agstrQuery + ' WHERE [WTA_営業日報テンポス].[SESSIONID] = TMP.[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[作成日時] = TMP.[作成日時]'
			SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[企業CD] = TMP.[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[店舗CD] = TMP.[店舗CD]'
			SET @agstrQuery = @agstrQuery + ' OPTION(RECOMPILE);'
			-- パラメータ
			SET @agstrParam=N'@sessionId varchar(20), @createDate varchar(19), @kigyoCode numeric(8,0), @tenpoCode numeric(4, 0), @getsudoDateF varchar(10), @uriageDate varchar(10)'
			-- SQL実行
			-- SELECT @agstrQuery AS UPDATEテンポス,@agstrParam AS パラメータ, @varSessionID AS sessionId, @varCreateDate AS createDate, @numKigyoCode AS kigyoCod, @numTenpoCode AS tenpoCode, @varGetsudoDateF AS getsudoDateF, @targetDate AS uriageDate
			EXECUTE sp_executesql @agstrQuery, @agstrParam, @sessionId=@varSessionID, @createDate=@varCreateDate, @kigyoCode=@numKigyoCode, @tenpoCode=@numTenpoCode, @getsudoDateF=@varGetsudoDateF, @uriageDate=@targetDate
			
			FETCH NEXT FROM KIGYO_TENPO_CURSOR INTO @numKigyoCode,@numTenpoCode,@varGetsudoDateF
		END
	CLOSE KIGYO_TENPO_CURSOR
	DEALLOCATE KIGYO_TENPO_CURSOR

	-- [WTA_営業日報テンポス]のシフト時間を設定
	UPDATE [WTA_営業日報テンポス] SET
		 [２時間帯状況-時間終了-1] = CASE WHEN [２時間帯状況-時間終了-1] = 0 THEN 1440 ELSE [２時間帯状況-時間終了-1] END
		,[２時間帯状況-時間終了-2] = CASE WHEN [２時間帯状況-時間終了-2] = 0 THEN 1440 ELSE [２時間帯状況-時間終了-2] END
		,[５時間帯状況-時間終了-1] = CASE WHEN [５時間帯状況-時間終了-1] = 0 THEN 1440 ELSE [５時間帯状況-時間終了-1] END
		,[５時間帯状況-時間終了-2] = CASE WHEN [５時間帯状況-時間終了-2] = 0 THEN 1440 ELSE [５時間帯状況-時間終了-2] END
		,[５時間帯状況-時間終了-3] = CASE WHEN [５時間帯状況-時間終了-3] = 0 THEN 1440 ELSE [５時間帯状況-時間終了-3] END
		,[５時間帯状況-時間終了-4] = CASE WHEN [５時間帯状況-時間終了-4] = 0 THEN 1440 ELSE [５時間帯状況-時間終了-4] END
		,[５時間帯状況-時間終了-5] = CASE WHEN [５時間帯状況-時間終了-5] = 0 THEN 1440 ELSE [５時間帯状況-時間終了-5] END
		,[２時間帯状況-SA開始-1] = CASE WHEN ([２時間帯状況-時間開始-1] IS NULL OR [２時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (CASE WHEN ([２時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[２時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([２時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[２時間帯状況-SA開始-2] = CASE WHEN ([２時間帯状況-時間開始-2] IS NULL OR [２時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (CASE WHEN ([２時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[２時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([２時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[５時間帯状況-SA開始-1] = CASE WHEN ([５時間帯状況-時間開始-1] IS NULL OR [５時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([５時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[５時間帯状況-SA開始-2] = CASE WHEN ([５時間帯状況-時間開始-2] IS NULL OR [５時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([５時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[５時間帯状況-SA開始-3] = CASE WHEN ([５時間帯状況-時間開始-3] IS NULL OR [５時間帯状況-時間終了-3] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-3] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-3] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([５時間帯状況-時間開始-3] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[５時間帯状況-SA開始-4] = CASE WHEN ([５時間帯状況-時間開始-4] IS NULL OR [５時間帯状況-時間終了-4] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-4] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-4] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([５時間帯状況-時間開始-4] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[５時間帯状況-SA開始-5] = CASE WHEN ([５時間帯状況-時間開始-5] IS NULL OR [５時間帯状況-時間終了-5] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-5] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-5] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN ([５時間帯状況-時間開始-5] + [シフト用補正時間]) % 1440 ELSE 0 END) END
		,[２時間帯状況-SA終了-1] = CASE WHEN ([２時間帯状況-時間開始-1] IS NULL OR [２時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[２時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[２時間帯状況-SA終了-2] = CASE WHEN ([２時間帯状況-時間開始-2] IS NULL OR [２時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[２時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[５時間帯状況-SA終了-1] = CASE WHEN ([５時間帯状況-時間開始-1] IS NULL OR [５時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[５時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[５時間帯状況-SA終了-2] = CASE WHEN ([５時間帯状況-時間開始-2] IS NULL OR [５時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[５時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[５時間帯状況-SA終了-3] = CASE WHEN ([５時間帯状況-時間開始-3] IS NULL OR [５時間帯状況-時間終了-3] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[５時間帯状況-時間終了-3] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[５時間帯状況-SA終了-4] = CASE WHEN ([５時間帯状況-時間開始-4] IS NULL OR [５時間帯状況-時間終了-4] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[５時間帯状況-時間終了-4] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[５時間帯状況-SA終了-5] = CASE WHEN ([５時間帯状況-時間開始-5] IS NULL OR [５時間帯状況-時間終了-5] IS NULL) THEN NULL ELSE (([WTA_営業日報テンポス].[５時間帯状況-時間終了-5] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1) END
		,[２時間帯状況-SB開始-1] = CASE WHEN ([２時間帯状況-時間開始-1] IS NULL OR [２時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (CASE WHEN ([２時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[２時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([２時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 END) END
		,[２時間帯状況-SB開始-2] = CASE WHEN ([２時間帯状況-時間開始-2] IS NULL OR [２時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (CASE WHEN ([２時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[２時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([２時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 END) END
		,[５時間帯状況-SB開始-1] = CASE WHEN ([５時間帯状況-時間開始-1] IS NULL OR [５時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([５時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 END) END
		,[５時間帯状況-SB開始-2] = CASE WHEN ([５時間帯状況-時間開始-2] IS NULL OR [５時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([５時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 END) END
		,[５時間帯状況-SB開始-3] = CASE WHEN ([５時間帯状況-時間開始-3] IS NULL OR [５時間帯状況-時間終了-3] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-3] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-3] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([５時間帯状況-時間開始-3] + [シフト用補正時間]) % 1440 END) END
		,[５時間帯状況-SB開始-4] = CASE WHEN ([５時間帯状況-時間開始-4] IS NULL OR [５時間帯状況-時間終了-4] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-4] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-4] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([５時間帯状況-時間開始-4] + [シフト用補正時間]) % 1440 END) END
		,[５時間帯状況-SB開始-5] = CASE WHEN ([５時間帯状況-時間開始-5] IS NULL OR [５時間帯状況-時間終了-5] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-5] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-5] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE ([５時間帯状況-時間開始-5] + [シフト用補正時間]) % 1440 END) END
		,[２時間帯状況-SB終了-1] = CASE WHEN ([２時間帯状況-時間開始-1] IS NULL OR [２時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (CASE WHEN ([２時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[２時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
		,[２時間帯状況-SB終了-2] = CASE WHEN ([２時間帯状況-時間開始-2] IS NULL OR [２時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (CASE WHEN ([２時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[２時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
		,[５時間帯状況-SB終了-1] = CASE WHEN ([５時間帯状況-時間開始-1] IS NULL OR [５時間帯状況-時間終了-1] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-1] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-1] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
		,[５時間帯状況-SB終了-2] = CASE WHEN ([５時間帯状況-時間開始-2] IS NULL OR [５時間帯状況-時間終了-2] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-2] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-2] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
		,[５時間帯状況-SB終了-3] = CASE WHEN ([５時間帯状況-時間開始-3] IS NULL OR [５時間帯状況-時間終了-3] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-3] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-3] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
		,[５時間帯状況-SB終了-4] = CASE WHEN ([５時間帯状況-時間開始-4] IS NULL OR [５時間帯状況-時間終了-4] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-4] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-4] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
		,[５時間帯状況-SB終了-5] = CASE WHEN ([５時間帯状況-時間開始-5] IS NULL OR [５時間帯状況-時間終了-5] IS NULL) THEN NULL ELSE (CASE WHEN ([５時間帯状況-時間開始-5] + [シフト用補正時間]) % 1440 <= ([WTA_営業日報テンポス].[５時間帯状況-時間終了-5] + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 THEN NULL ELSE 1440 END) END
	WHERE [SESSIONID] = @varSessionID
	  AND [作成日時]  = @varCreateDate
	
	
	-- [WTA_営業日報中間処理_棚卸集計]へワークデータ登録
	INSERT INTO [WTA_営業日報中間処理_棚卸集計]
	([作成日時]
	,[SESSIONID]
	,[企業CD]
	,[店舗CD]
	,[部門CD]
	,[年月日]
	,[企業食材CD]
	,[単価単位棚卸数]
	,[棚卸単価]
	)
	SELECT
	 テンポス.[作成日時]
	,テンポス.[SESSIONID]
	,テンポス.[企業CD]
	,テンポス.[店舗CD]
	,[H_棚卸F].[部門CD]
	,[H_棚卸F].[年月日]
	,[H_棚卸F].[企業食材CD]
	,[H_棚卸F].[単価単位棚卸数]
	,[H_棚卸F].[棚卸単価]
	 FROM [WTA_営業日報テンポス] AS テンポス WITH(NOLOCK)
	 INNER JOIN [H_棚卸F] WITH(NOLOCK)
	 ON [H_棚卸F].[企業CD] = テンポス.[企業CD]
	 AND [H_棚卸F].[店舗CD] = テンポス.[店舗CD]
	 INNER JOIN [M_企業] WITH(NOLOCK)
	 ON [M_企業].[企業CD] = テンポス.[企業CD]
	 WHERE テンポス.[作成日時] = @varCreateDate
	 AND テンポス.[SESSIONID] = @varSessionID
	 AND テンポス.[仕入原価-算出方法] IN (1, 2)
	 AND [H_棚卸F].[年月日] BETWEEN REPLACE((CASE [決算日] WHEN 99 THEN @beforeMonth + @lastDayOfBeforeMonth ELSE (CASE WHEN CONVERT(numeric,@targetDay)<=[決算日] THEN CONVERT(varchar(10),CAST(@beforeMonth + CAST([決算日] AS VARCHAR) AS DATETIME),120) ELSE CONVERT(varchar(10),CAST(@targetMonth + CAST([決算日] AS VARCHAR) AS DATETIME),120) END) END),'-','/') AND @targetDate

	-- [WTA_営業日報中間処理_仕入日次集計]へワークデータ登録
	INSERT INTO [WTA_営業日報中間処理_仕入日次集計]
	([作成日時]
	,[SESSIONID]
	,[企業CD]
	,[店舗CD]
	,[部門CD]
	,[年月日]
	,[企業食材CD]
	,[仕入実績数量]
	,[店舗仕入実績金額]
	)
	SELECT
	 テンポス.[作成日時]
	,テンポス.[SESSIONID]
	,テンポス.[企業CD]
	,テンポス.[店舗CD]
	,[S_仕入日次実績F].[部門CD]
	,[S_仕入日次実績F].[仕入日]
	,[S_仕入日次実績F].[企業食材CD]
	,SUM([S_仕入日次実績F].[仕入実績数量]) AS 仕入実績数量
	,SUM([S_仕入日次実績F].[店舗仕入実績金額]) AS 店舗仕入実績金額
	 FROM [WTA_営業日報テンポス] AS テンポス WITH(NOLOCK)
	 LEFT LOOP JOIN [S_仕入日次実績F] WITH(NOLOCK)
	 ON [S_仕入日次実績F].[企業CD] = テンポス.[企業CD]
	 AND [S_仕入日次実績F].[店舗CD] = テンポス.[店舗CD]
	 INNER JOIN [M_企業] WITH(NOLOCK)
	 ON [M_企業].[企業CD] = テンポス.[企業CD]
	 WHERE テンポス.[作成日時] = @varCreateDate
	 AND テンポス.[SESSIONID] = @varSessionID
	 AND テンポス.[仕入原価-算出方法] IN (1, 2)
	 AND [S_仕入日次実績F].[仕入日] BETWEEN REPLACE((CASE [決算日] WHEN 99 THEN @targetMonth + '01' ELSE (CASE WHEN CONVERT(numeric,@targetDay)<=[決算日] THEN CONVERT(varchar(10),DateAdd(d,1,CAST(@beforeMonth + CAST([決算日] AS VARCHAR) AS DATETIME)),120) ELSE CONVERT(varchar(10),DateAdd(d,1,CAST(@targetMonth + CAST([決算日] AS VARCHAR) AS DATETIME)),120) END) END),'-','/') AND @targetDate
	 GROUP BY
	 テンポス.[作成日時]
	,テンポス.[SESSIONID]
	,テンポス.[企業CD]
	,テンポス.[店舗CD]
	,[S_仕入日次実績F].[部門CD]
	,[S_仕入日次実績F].[仕入日]
	,[S_仕入日次実績F].[企業食材CD]

	-- [WTA_営業日報中間処理_棚卸原価算出]へワークデータ登録
	INSERT INTO [WTA_営業日報中間処理_棚卸原価算出]
	([作成日時]
	,[SESSIONID]
	,[企業CD]
	,[店舗CD]
	,[部門CD]
	,[年月日]
	,[企業食材CD]
	,[仕入原価-算出方法]
	,[前日在庫]
	,[当日仕入]
	,[当日在庫]
	,[当日仕入実績金額]
	,[前日棚卸単価]
	,[当日棚卸単価]
	)
	SELECT
	 テンポス.[作成日時]
	,テンポス.[SESSIONID]
	,テンポス.[企業CD]
	,テンポス.[店舗CD]
	,TMP.[部門CD]
	,[Z_年月日].[年月日]
	,TMP.[企業食材CD]
	,テンポス.[仕入原価-算出方法]
	,TMP.[前日在庫]
	,TMP.[当日仕入]
	,TMP.[当日在庫]
	,TMP.[当日仕入実績金額]
	,TMP.[前日棚卸単価]
	,TMP.[当日棚卸単価]
	 FROM [WTA_営業日報テンポス] AS テンポス WITH(NOLOCK)
	 CROSS JOIN [Z_年月日] WITH(NOLOCK)
	 INNER JOIN [M_企業] WITH(NOLOCK)
	 ON [M_企業].[企業CD] = テンポス.[企業CD]
	 INNER JOIN
	(SELECT
	 ISNULL(ISNULL(当日棚卸.[作成日時],当日仕入.[作成日時]),前日棚卸.[作成日時]) AS 作成日時
	,ISNULL(ISNULL(当日棚卸.[SESSIONID],当日仕入.[SESSIONID]),前日棚卸.[SESSIONID]) AS SESSIONID
	,ISNULL(ISNULL(当日棚卸.[企業CD],当日仕入.[企業CD]),前日棚卸.[企業CD]) AS 企業CD
	,ISNULL(ISNULL(当日棚卸.[店舗CD],当日仕入.[店舗CD]),前日棚卸.[店舗CD]) AS 店舗CD
	,ISNULL(ISNULL(当日棚卸.[部門CD],当日仕入.[部門CD]),前日棚卸.[部門CD]) AS 部門CD
	,ISNULL(ISNULL(当日棚卸.[年月日],当日仕入.[年月日]),CONVERT(VARCHAR,DATEADD(DAY,1,前日棚卸.[年月日]),111)) AS 年月日
	,ISNULL(ISNULL(当日棚卸.[企業食材CD],当日仕入.[企業食材CD]),前日棚卸.[企業食材CD]) AS 企業食材CD
	,ISNULL(前日棚卸.単価単位棚卸数,0) AS 前日在庫
	,ISNULL(当日仕入.仕入実績数量,0) AS 当日仕入
	,ISNULL(当日棚卸.単価単位棚卸数,0) AS 当日在庫
	,当日仕入.店舗仕入実績金額 AS 当日仕入実績金額
	,前日棚卸.棚卸単価 AS 前日棚卸単価
	,当日棚卸.棚卸単価 AS 当日棚卸単価
	 FROM [WTA_営業日報中間処理_棚卸集計] AS 当日棚卸 WITH(NOLOCK)
	 FULL OUTER JOIN [WTA_営業日報中間処理_棚卸集計] AS 前日棚卸 WITH(NOLOCK)
	 ON 前日棚卸.[作成日時] = 当日棚卸.[作成日時]
	 AND 前日棚卸.[SESSIONID] = 当日棚卸.[SESSIONID]
	 AND 前日棚卸.[企業CD] = 当日棚卸.[企業CD]
	 AND 前日棚卸.[店舗CD] = 当日棚卸.[店舗CD]
	 AND 前日棚卸.[部門CD] = 当日棚卸.[部門CD]
	 AND 前日棚卸.[企業食材CD] = 当日棚卸.[企業食材CD]
	 AND 前日棚卸.[年月日] = CONVERT(VARCHAR,DATEADD(DAY,-1,当日棚卸.[年月日]),111)
	 FULL OUTER JOIN [WTA_営業日報中間処理_仕入日次集計] AS 当日仕入 WITH(NOLOCK)
	 ON 当日仕入.[作成日時] = ISNULL(当日棚卸.[作成日時],前日棚卸.[作成日時])
	 AND 当日仕入.[SESSIONID] = ISNULL(当日棚卸.[SESSIONID],前日棚卸.[SESSIONID])
	 AND 当日仕入.[企業CD] = ISNULL(当日棚卸.[企業CD],前日棚卸.[企業CD])
	 AND 当日仕入.[店舗CD] = ISNULL(当日棚卸.[店舗CD],前日棚卸.[店舗CD])
	 AND 当日仕入.[部門CD] = ISNULL(当日棚卸.[部門CD],前日棚卸.[部門CD])
	 AND 当日仕入.[企業食材CD] = ISNULL(当日棚卸.[企業食材CD],前日棚卸.[企業食材CD])
	 AND 当日仕入.[年月日] = ISNULL(当日棚卸.[年月日],CONVERT(VARCHAR,DATEADD(DAY,1,前日棚卸.[年月日]),111))
	 WHERE ISNULL(ISNULL(当日棚卸.[作成日時],当日仕入.[作成日時]),前日棚卸.[作成日時]) = @varCreateDate
	 AND ISNULL(ISNULL(当日棚卸.[SESSIONID],当日仕入.[SESSIONID]),前日棚卸.[SESSIONID]) = @varSessionID
	) AS TMP
	 ON TMP.作成日時 = テンポス.[作成日時]
	 AND TMP.SESSIONID = テンポス.[SESSIONID]
	 AND TMP.企業CD = テンポス.[企業CD]
	 AND TMP.店舗CD = テンポス.[店舗CD]
	 AND TMP.年月日 = [Z_年月日].[年月日]
	 WHERE テンポス.[作成日時] = @varCreateDate
	 AND テンポス.[SESSIONID] = @varSessionID
	 AND [Z_年月日].[年月日] BETWEEN REPLACE((CASE [決算日] WHEN 99 THEN @targetMonth + '01' ELSE (CASE WHEN CONVERT(numeric,@targetDay)<=[決算日] THEN CONVERT(varchar(10),DateAdd(d,1,CAST(@beforeMonth + CAST([決算日] AS VARCHAR) AS DATETIME)),120) ELSE CONVERT(varchar(10),DateAdd(d,1,CAST(@targetMonth + CAST([決算日] AS VARCHAR) AS DATETIME)),120) END) END),'-','/') AND @targetDate
	 ORDER BY
	 テンポス.[作成日時]
	,テンポス.[SESSIONID]
	,テンポス.[企業CD]
	,テンポス.[店舗CD]
	,[Z_年月日].[年月日]
	,TMP.[企業食材CD]

	-- [WTA_営業日報中間処理_棚卸原価算出]の最終仕入単価を設定
	UPDATE [WTA_営業日報中間処理_棚卸原価算出] SET
	 [最終仕入単価] = TMP.最終仕入単価
	 FROM
		(SELECT
		 棚卸原価算出.[作成日時]
		,棚卸原価算出.[SESSIONID]
		,棚卸原価算出.[企業CD]
		,棚卸原価算出.[店舗CD]
		,棚卸原価算出.[部門CD]
		,棚卸原価算出.[年月日]
		,棚卸原価算出.[企業食材CD]
		,MAX([S_仕入日次実績F].[店舗最高単価]) AS 最終仕入単価
		 FROM [WTA_営業日報中間処理_棚卸原価算出] AS 棚卸原価算出 WITH(NOLOCK)
		 LEFT LOOP JOIN [S_仕入日次実績F] WITH(NOLOCK)
		 ON [S_仕入日次実績F].[企業CD] = 棚卸原価算出.[企業CD]
		 AND [S_仕入日次実績F].[店舗CD] = 棚卸原価算出.[店舗CD]
		 AND [S_仕入日次実績F].[部門CD] = 棚卸原価算出.[部門CD]
		 AND [S_仕入日次実績F].[企業食材CD] = 棚卸原価算出.[企業食材CD]
		 AND [S_仕入日次実績F].[仕入日] >= CONVERT(VARCHAR, DATEADD(MONTH, -2, 棚卸原価算出.[年月日]), 111)
		 AND [S_仕入日次実績F].[仕入日] <= 棚卸原価算出.[年月日]
		 AND NOT EXISTS
		(SELECT * FROM [S_仕入日次実績F] AS WORK WITH(NOLOCK)
		 WHERE WORK.[企業CD] = 棚卸原価算出.[企業CD]
		 AND WORK.[店舗CD] = 棚卸原価算出.[店舗CD]
		 AND WORK.[部門CD] = 棚卸原価算出.[部門CD]
		 AND WORK.[企業食材CD] = 棚卸原価算出.[企業食材CD]
		 AND WORK.[仕入日] >= CONVERT(VARCHAR, DATEADD(MONTH, -2, 棚卸原価算出.[年月日]), 111)
		 AND WORK.[仕入日] <= 棚卸原価算出.[年月日]
		 AND WORK.[仕入日] > [S_仕入日次実績F].[仕入日]
		)
		 WHERE 棚卸原価算出.[作成日時] = @varCreateDate
		 AND 棚卸原価算出.[SESSIONID] = @varSessionID
		 AND 棚卸原価算出.[仕入原価-算出方法] = 2
		 GROUP BY
		 棚卸原価算出.[作成日時]
		,棚卸原価算出.[SESSIONID]
		,棚卸原価算出.[企業CD]
		,棚卸原価算出.[店舗CD]
		,棚卸原価算出.[部門CD]
		,棚卸原価算出.[年月日]
		,棚卸原価算出.[企業食材CD]
		) AS TMP
	WHERE [WTA_営業日報中間処理_棚卸原価算出].[作成日時]  = @varCreateDate
	 AND [WTA_営業日報中間処理_棚卸原価算出].[SESSIONID] = @varSessionID
	 AND [WTA_営業日報中間処理_棚卸原価算出].[作成日時]  = TMP.[作成日時]
	 AND [WTA_営業日報中間処理_棚卸原価算出].[SESSIONID] = TMP.[SESSIONID]
	 AND [WTA_営業日報中間処理_棚卸原価算出].[企業CD]  = TMP.[企業CD]
	 AND [WTA_営業日報中間処理_棚卸原価算出].[店舗CD]  = TMP.[店舗CD]
	 AND [WTA_営業日報中間処理_棚卸原価算出].[部門CD]  = TMP.[部門CD]
	 AND [WTA_営業日報中間処理_棚卸原価算出].[年月日]  = TMP.[年月日]
	 AND [WTA_営業日報中間処理_棚卸原価算出].[企業食材CD]  = TMP.[企業食材CD]

	-- [WTA_営業日報中間処理_棚卸原価算出]の原価金額を設定
	UPDATE [WTA_営業日報中間処理_棚卸原価算出] SET
	 [原価金額] = CASE WHEN [前日在庫] = 0 AND [当日在庫] = 0
				  THEN [当日仕入実績金額]
				  ELSE
					CASE WHEN ([前日在庫] + [当日仕入] - [当日在庫]) > 0
					THEN
						CASE WHEN [仕入原価-算出方法] = 1
						THEN ROUND(([前日在庫] + [当日仕入] - [当日在庫]) * ISNULL([当日棚卸単価], [前日棚卸単価]), 0)
						ELSE ROUND(([前日在庫] + [当日仕入] - [当日在庫]) * ISNULL([最終仕入単価], ISNULL([当日棚卸単価], [前日棚卸単価])), 0)
						END
					ELSE 0
					END
				  END
	WHERE [作成日時]  = @varCreateDate
	  AND [SESSIONID] = @varSessionID

	-- [WTA_営業日報テンポス]の棚卸算出-日計-原価・棚卸算出-累計-原価を設定
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'UPDATE [WTA_営業日報テンポス] SET'
	SET @agstrQuery = @agstrQuery + ' [棚卸算出-日計-原価] ='
	SET @agstrQuery = @agstrQuery + ' ISNULL((SELECT SUM([原価金額]) FROM [WTA_営業日報中間処理_棚卸原価算出] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '  WHERE [WTA_営業日報中間処理_棚卸原価算出].[作成日時] = [WTA_営業日報テンポス].[作成日時]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[SESSIONID] = [WTA_営業日報テンポス].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[企業CD] = [WTA_営業日報テンポス].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[年月日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' ), 0)'
	SET @agstrQuery = @agstrQuery + ',[棚卸算出-累計-原価] ='
	SET @agstrQuery = @agstrQuery + ' ISNULL((SELECT SUM([原価金額]) FROM [WTA_営業日報中間処理_棚卸原価算出] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_企業] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '  ON [M_企業].[企業CD] = [WTA_営業日報テンポス].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  WHERE [WTA_営業日報中間処理_棚卸原価算出].[作成日時] = [WTA_営業日報テンポス].[作成日時]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[SESSIONID] = [WTA_営業日報テンポス].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[企業CD] = [WTA_営業日報テンポス].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[店舗CD] = [WTA_営業日報テンポス].[店舗CD]'
	SET @agstrQuery = @agstrQuery + '  AND [WTA_営業日報中間処理_棚卸原価算出].[年月日] BETWEEN ' + @getsudoBegin + ' AND '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' ), 0)'
	SET @agstrQuery = @agstrQuery + ' WHERE [作成日時] = '''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ' AND [SESSIONID] = '''+@varSessionID+''''
	-- SQL実行
	-- SELECT @agstrQuery AS UPDATE棚卸算出原価
	EXEC(@agstrQuery)


	-- [WTA_営業日報時間帯別]へワークデータ登録（１時間帯状況）
	DECLARE @i int
	DECLARE @time VARCHAR(2)
	DECLARE @time24 VARCHAR(2)
	SET @i = 0
	WHILE @i < 24
	BEGIN
		SET @time = CAST(@i AS VARCHAR)
		SET @time24 = CAST(@i + 24 AS VARCHAR)
		
		SET @agstrQuery = ''
		SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報時間帯別]'
		SET @agstrQuery = @agstrQuery + ' ([SESSIONID],[作成日時],[企業CD],[店舗CD],[時間],[売上金額],[組数],[客数],[シフト])'
		SET @agstrQuery = @agstrQuery + 'SELECT'
		SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ',' + @time
		SET @agstrQuery = @agstrQuery + ',SUM(CASE ISNULL([M_売上業態基本].[出力時間区分],ISNULL([M_売上基本].[出力時間区分],0))'
		SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN [A_日別時間売上F].[S金額]'
		SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN [A_日別時間売上F].[O金額]'
		SET @agstrQuery = @agstrQuery + ' END) AS [売上金額]'
		SET @agstrQuery = @agstrQuery + ',SUM(CASE ISNULL([M_売上業態基本].[出力時間区分],ISNULL([M_売上基本].[出力時間区分],0))'
		SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN [A_日別時間売上F].[S組数]'
		SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN [A_日別時間売上F].[O組数]'
		SET @agstrQuery = @agstrQuery + ' END) AS [組数]'
		SET @agstrQuery = @agstrQuery + ',SUM(CASE ISNULL([M_売上業態基本].[出力時間区分],ISNULL([M_売上基本].[出力時間区分],0))'
		SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN [A_日別時間売上F].[S客数]'
		SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN [A_日別時間売上F].[O客数]'
		SET @agstrQuery = @agstrQuery + ' END) AS [客数]'
		SET @agstrQuery = @agstrQuery + ',(SELECT'
		SET @agstrQuery = @agstrQuery + ' CASE WHEN ISNULL(FC判定用企業修正.[合計ｼﾌﾄ人数表示区分], [M_企業修正].[合計ｼﾌﾄ人数表示区分]) = 0'
		SET @agstrQuery = @agstrQuery + ' THEN ISNULL(CEILING(SUM(CASE WHEN ((CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) + 23 - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24) + 1 >= ((' + @time24 + ' - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24) + 1 THEN 60 ELSE CAST(RIGHT([E_人員配置F].[退勤時間], 2) AS NUMERIC) END - CASE WHEN (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) + 24 - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24 < ((' + @time24 + ' - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24) THEN 0 ELSE CAST(RIGHT([E_人員配置F].[出勤時間], 2) AS NUMERIC) END ) / 60),0)'
		SET @agstrQuery = @agstrQuery + ' ELSE COUNT(DISTINCT [E_人員配置F].[社員CD])'
		SET @agstrQuery = @agstrQuery + ' END'
		SET @agstrQuery = @agstrQuery + ' FROM [E_人員配置F]'
		SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_店舗]'
		SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [E_人員配置F].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = [E_人員配置F].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正]'
		SET @agstrQuery = @agstrQuery + '  ON [M_企業修正].[企業CD] = [E_人員配置F].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
		SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.[FC店舗設定] = 1'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_ｼﾌﾄ基本]'
		SET @agstrQuery = @agstrQuery + '  ON [M_ｼﾌﾄ基本].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_ｼﾌﾄ基本] AS FCｼﾌﾄ基本'
		SET @agstrQuery = @agstrQuery + '  ON FCｼﾌﾄ基本.[企業CD] = FC判定用企業修正.[企業CD]'
		SET @agstrQuery = @agstrQuery + ' WHERE [E_人員配置F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [E_人員配置F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' AND [E_人員配置F].[年月日] = '''+@targetDate+''''
		SET @agstrQuery = @agstrQuery + ' AND (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) + 24 - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24 < ((' + @time24 + ' - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24) + 1'
		SET @agstrQuery = @agstrQuery + ' AND ((CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) + CEILING(CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) / 60.0) + 23 - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24) + 1 > ((' + @time24 + ' - CAST(LEFT(ISNULL(FCｼﾌﾄ基本.[開始時間],[M_ｼﾌﾄ基本].[開始時間]),2) AS NUMERIC)) % 24)'
		SET @agstrQuery = @agstrQuery + ' AND EXISTS (SELECT * FROM [M_勤怠基本勤務区分設定]'
		SET @agstrQuery = @agstrQuery + ' WHERE ([M_勤怠基本勤務区分設定].[企業CD] = 0 OR [M_勤怠基本勤務区分設定].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [E_人員配置F].[企業CD]))'
		SET @agstrQuery = @agstrQuery + '   AND [M_勤怠基本勤務区分設定].[区分] = [E_人員配置F].[勤務区分]'
		SET @agstrQuery = @agstrQuery + '   AND [M_勤怠基本勤務区分設定].[種別] = 0)'
		SET @agstrQuery = @agstrQuery + ' GROUP BY ISNULL(FC判定用企業修正.[合計ｼﾌﾄ人数表示区分], [M_企業修正].[合計ｼﾌﾄ人数表示区分])'
		SET @agstrQuery = @agstrQuery + ') AS [シフト]'
		SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
		SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_店舗]'
		SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上基本]'
		SET @agstrQuery = @agstrQuery + '  ON [M_売上基本].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上業態基本]'
		SET @agstrQuery = @agstrQuery + '  ON [M_売上業態基本].[企業CD] = [M_店舗].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [M_売上業態基本].[業態CD] = [M_店舗].[業態CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別時間売上F',@targetDate,@targetDate,@strKigyoCdList,'','')
		SET @agstrQuery = @agstrQuery + '  ON [A_日別時間売上F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [A_日別時間売上F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' AND [A_日別時間売上F].[売上日] = '''+@targetDate+''''
		SET @agstrQuery = @agstrQuery + ' AND [A_日別時間売上F].[時間] = ' + @time
		SET @agstrQuery = @agstrQuery + ' WHERE [SESSIONID] = '''+@varSessionID+''''
		SET @agstrQuery = @agstrQuery + '   AND [作成日時] = '''+@varCreateDate+''''
		SET @agstrQuery = @agstrQuery + ' GROUP BY'
		SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' ORDER BY'
		SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		-- SQL実行
		-- SELECT @agstrQuery AS [INSERT１時間帯状況]
		EXEC(@agstrQuery)
		
		SET @i = @i + 1
	END

	-- [WTA_営業日報時間帯別]へワークデータ登録（２時間帯状況＆５時間帯状況）
	DECLARE @prefix VARCHAR(2)
	DECLARE @suffix VARCHAR(2)
	SET @i = 0
	WHILE @i < 7
	BEGIN
		SET @prefix = CASE WHEN @i < 2 THEN '２' ELSE '５' END
		SET @suffix = CASE WHEN @i < 2 THEN CAST(@i+1 AS VARCHAR) ELSE CAST(@i-1 AS VARCHAR) END
		
		SET @agstrQuery = ''
		SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報時間帯別]'
		SET @agstrQuery = @agstrQuery + ' ([SESSIONID],[作成日時],[企業CD],[店舗CD],[時間],[売上金額],[組数],[客数],[シフト]) '
		SET @agstrQuery = @agstrQuery + 'SELECT'
		SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間-' + @suffix + '] AS [時間]'
		SET @agstrQuery = @agstrQuery + ',SUM(CASE ISNULL([M_売上業態基本].[出力時間区分],ISNULL([M_売上基本].[出力時間区分],0))'
		SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN [A_日別時間売上F].[S金額]'
		SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN [A_日別時間売上F].[O金額]'
		SET @agstrQuery = @agstrQuery + ' END) AS [売上金額]'
		SET @agstrQuery = @agstrQuery + ',SUM(CASE ISNULL([M_売上業態基本].[出力時間区分],ISNULL([M_売上基本].[出力時間区分],0))'
		SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN [A_日別時間売上F].[S組数]'
		SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN [A_日別時間売上F].[O組数]'
		SET @agstrQuery = @agstrQuery + ' END) AS [組数]'
		SET @agstrQuery = @agstrQuery + ',SUM(CASE ISNULL([M_売上業態基本].[出力時間区分],ISNULL([M_売上基本].[出力時間区分],0))'
		SET @agstrQuery = @agstrQuery + ' WHEN 0 THEN [A_日別時間売上F].[S客数]'
		SET @agstrQuery = @agstrQuery + ' WHEN 1 THEN [A_日別時間売上F].[O客数]'
		SET @agstrQuery = @agstrQuery + ' END) AS [客数]'
		-- シフトのサブクエリここから
		SET @agstrQuery = @agstrQuery + ',(SELECT'
		SET @agstrQuery = @agstrQuery + ' CASE WHEN ISNULL(FC判定用企業修正.[合計ｼﾌﾄ人数表示区分], [M_企業修正].[合計ｼﾌﾄ人数表示区分]) = 0'
		SET @agstrQuery = @agstrQuery + ' THEN ' -- 以下「シフト組みされた人数を時間単位で合算した値」の場合
		SET @agstrQuery = @agstrQuery + 'ISNULL(CEILING('
		SET @agstrQuery = @agstrQuery + 'SUM('
		SET @agstrQuery = @agstrQuery + '(CASE WHEN (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間] - 1) % 1440 + 1 > テンポス.[' + @prefix + '時間帯状況-SA開始-' + @suffix + '] AND (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間]) % 1440 < テンポス.[' + @prefix + '時間帯状況-SA終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' THEN '
		SET @agstrQuery = @agstrQuery + '('
		SET @agstrQuery = @agstrQuery + '(CASE WHEN テンポス.[' + @prefix + '時間帯状況-SA終了-' + @suffix + '] > (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間] - 1) % 1440 + 1'
		SET @agstrQuery = @agstrQuery + ' THEN (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間] - 1) % 1440 + 1'
		SET @agstrQuery = @agstrQuery + ' ELSE テンポス.[' + @prefix + '時間帯状況-SA終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' END)'
		SET @agstrQuery = @agstrQuery + ' - '
		SET @agstrQuery = @agstrQuery + '(CASE WHEN テンポス.[' + @prefix + '時間帯状況-SA開始-' + @suffix + '] < (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間]) % 1440'
		SET @agstrQuery = @agstrQuery + ' THEN (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間]) % 1440'
		SET @agstrQuery = @agstrQuery + ' ELSE テンポス.[' + @prefix + '時間帯状況-SA開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' END)'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ' ELSE 0'
		SET @agstrQuery = @agstrQuery + ' END'
		SET @agstrQuery = @agstrQuery + ')'--SAのminute値
		SET @agstrQuery = @agstrQuery + ' + '
		SET @agstrQuery = @agstrQuery + '(CASE WHEN (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間] - 1) % 1440 + 1 > テンポス.[' + @prefix + '時間帯状況-SB開始-' + @suffix + '] AND (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間]) % 1440 < テンポス.[' + @prefix + '時間帯状況-SB終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' THEN '
		SET @agstrQuery = @agstrQuery + '('
		SET @agstrQuery = @agstrQuery + '(CASE WHEN テンポス.[' + @prefix + '時間帯状況-SB終了-' + @suffix + '] > (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間] - 1) % 1440 + 1'
		SET @agstrQuery = @agstrQuery + ' THEN (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間] - 1) % 1440 + 1'
		SET @agstrQuery = @agstrQuery + ' ELSE テンポス.[' + @prefix + '時間帯状況-SB終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' END)'
		SET @agstrQuery = @agstrQuery + ' - '
		SET @agstrQuery = @agstrQuery + '(CASE WHEN テンポス.[' + @prefix + '時間帯状況-SB開始-' + @suffix + '] < (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間]) % 1440'
		SET @agstrQuery = @agstrQuery + ' THEN (CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + テンポス.[シフト用補正時間]) % 1440'
		SET @agstrQuery = @agstrQuery + ' ELSE テンポス.[' + @prefix + '時間帯状況-SB開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' END)'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ' ELSE 0'
		SET @agstrQuery = @agstrQuery + ' END'
		SET @agstrQuery = @agstrQuery + ')'--SBのminute値
		SET @agstrQuery = @agstrQuery + ')' -- minute値合計（分子）
		SET @agstrQuery = @agstrQuery + ' / '
		SET @agstrQuery = @agstrQuery + '(ISNULL(テンポス.[' + @prefix + '時間帯状況-SA終了-' + @suffix + '] - テンポス.[' + @prefix + '時間帯状況-SA開始-' + @suffix + '], 0)'
		SET @agstrQuery = @agstrQuery + ' +'
		SET @agstrQuery = @agstrQuery + ' ISNULL(テンポス.[' + @prefix + '時間帯状況-SB終了-' + @suffix + '] - テンポス.[' + @prefix + '時間帯状況-SB開始-' + @suffix + '], 0)'
		SET @agstrQuery = @agstrQuery + ')' -- 時間帯のminute値（分母）
		SET @agstrQuery = @agstrQuery + '), 0)'
		SET @agstrQuery = @agstrQuery + ' ELSE' -- 「ｼﾌﾄ組された人数」の場合
		SET @agstrQuery = @agstrQuery + ' COUNT(DISTINCT [E_人員配置F].[社員CD])'
		SET @agstrQuery = @agstrQuery + ' END'
		SET @agstrQuery = @agstrQuery + ' FROM [E_人員配置F]'
		SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_店舗]'
		SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [E_人員配置F].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = [E_人員配置F].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正]'
		SET @agstrQuery = @agstrQuery + '  ON [M_企業修正].[企業CD] = [E_人員配置F].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] AS FC判定用企業修正'
		SET @agstrQuery = @agstrQuery + '  ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND FC判定用企業修正.[FC店舗設定] = 1'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WTA_営業日報テンポス] AS テンポス'
		SET @agstrQuery = @agstrQuery + '  ON テンポス.[SESSIONID] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ' AND テンポス.[作成日時] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ' AND テンポス.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND テンポス.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' WHERE [E_人員配置F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [E_人員配置F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' AND [E_人員配置F].[年月日] = '''+@targetDate+''''
		SET @agstrQuery = @agstrQuery + ' AND '
		SET @agstrQuery = @agstrQuery + '('
		SET @agstrQuery = @agstrQuery + 'LEN([E_人員配置F].[出勤時間]) = 5'
		SET @agstrQuery = @agstrQuery + ' AND LEN([E_人員配置F].[退勤時間]) = 5'
		SET @agstrQuery = @agstrQuery + ' AND ('
		SET @agstrQuery = @agstrQuery + ' ((CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + [WTA_営業日報テンポス].[シフト用補正時間]) % 1440 < [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SA終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' AND (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1 > [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SA開始-' + @suffix + '])'
		SET @agstrQuery = @agstrQuery + ' OR'
		SET @agstrQuery = @agstrQuery + ' ((CAST(LEFT([E_人員配置F].[出勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[出勤時間],2) AS NUMERIC) + [WTA_営業日報テンポス].[シフト用補正時間]) % 1440 < [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SB終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' AND (CAST(LEFT([E_人員配置F].[退勤時間],2) AS NUMERIC) * 60 + CAST(RIGHT([E_人員配置F].[退勤時間],2) AS NUMERIC) + [WTA_営業日報テンポス].[シフト用補正時間] - 1) % 1440 + 1> [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SB開始-' + @suffix + '])'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ' AND EXISTS (SELECT * FROM [M_勤怠基本勤務区分設定] WHERE ([M_勤怠基本勤務区分設定].[企業CD] = 0 OR [M_勤怠基本勤務区分設定].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [E_人員配置F].[企業CD])) AND [M_勤怠基本勤務区分設定].[区分] = [E_人員配置F].[勤務区分] AND [M_勤怠基本勤務区分設定].[種別] = 0)'
		SET @agstrQuery = @agstrQuery + ' GROUP BY ISNULL(FC判定用企業修正.[合計ｼﾌﾄ人数表示区分], [M_企業修正].[合計ｼﾌﾄ人数表示区分]),テンポス.[シフト用補正時間]'
		SET @agstrQuery = @agstrQuery + ',テンポス.[' + @prefix + '時間帯状況-SA終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',テンポス.[' + @prefix + '時間帯状況-SA開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',テンポス.[' + @prefix + '時間帯状況-SB終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',テンポス.[' + @prefix + '時間帯状況-SB開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ' AS [シフト]'
		-- シフトのサブクエリここまで
		SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
		SET @agstrQuery = @agstrQuery + ' INNER JOIN [M_店舗]'
		SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [M_店舗].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WTA_営業日報テンポス]'
		SET @agstrQuery = @agstrQuery + '  ON [WTA_営業日報テンポス].[SESSIONID] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[作成日時] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上基本]'
		SET @agstrQuery = @agstrQuery + '  ON [M_売上基本].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_売上業態基本]'
		SET @agstrQuery = @agstrQuery + '  ON [M_売上業態基本].[企業CD] = [M_店舗].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [M_売上業態基本].[業態CD] = [M_店舗].[業態CD]'
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN ' + dbo.fn_GetJissekiDataSubQuery('A_日別時間売上F',@targetDate,@targetDate,@strKigyoCdList,'','')
		SET @agstrQuery = @agstrQuery + '  ON [A_日別時間売上F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ' AND [A_日別時間売上F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ' AND [A_日別時間売上F].[売上日] = '''+@targetDate+''''
		SET @agstrQuery = @agstrQuery + ' AND '
		SET @agstrQuery = @agstrQuery + '('
		SET @agstrQuery = @agstrQuery + ' ([A_日別時間売上F].[時間] * 60 + [A_日別時間売上F].[分] >= [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間開始-'+@suffix+']'
		SET @agstrQuery = @agstrQuery + ' AND'
		SET @agstrQuery = @agstrQuery + ' [A_日別時間売上F].[時間] * 60 + [A_日別時間売上F].[分] <'
		SET @agstrQuery = @agstrQuery + ' CASE WHEN [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間開始-'+@suffix+'] <= [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間終了-'+@suffix+']'
		SET @agstrQuery = @agstrQuery + ' THEN [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間終了-'+@suffix+'] ELSE 1440'
		SET @agstrQuery = @agstrQuery + ' END)'
		SET @agstrQuery = @agstrQuery + ' OR '
		SET @agstrQuery = @agstrQuery + ' ([A_日別時間売上F].[時間] * 60 + [A_日別時間売上F].[分] >='
		SET @agstrQuery = @agstrQuery + ' CASE WHEN [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間開始-'+@suffix+'] <= [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間終了-'+@suffix+']'
		SET @agstrQuery = @agstrQuery + ' THEN [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間開始-'+@suffix+'] ELSE 0'
		SET @agstrQuery = @agstrQuery + ' END'
		SET @agstrQuery = @agstrQuery + ' AND [A_日別時間売上F].[時間] * 60 + [A_日別時間売上F].[分] < [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間終了-'+@suffix+'])'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
		SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] = '''+@varCreateDate+''''
		SET @agstrQuery = @agstrQuery + '   AND [WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間-' + @suffix + '] IS NOT NULL'
		SET @agstrQuery = @agstrQuery + ' GROUP BY'
		SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[シフト用補正時間]'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-時間終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SA開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SA終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SB開始-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ',[WTA_営業日報テンポス].[' + @prefix + '時間帯状況-SB終了-' + @suffix + ']'
		SET @agstrQuery = @agstrQuery + ' ORDER BY'
		SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
		SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
		-- SQL実行
		-- SELECT @agstrQuery AS [INSERT２＆５時間帯状況]
		EXEC(@agstrQuery)
		
		SET @i = @i + 1
	END

	-- [WTA_営業日報ﾒﾆｭｰ部門別]へワークデータ登録（メニュー部門別状況）
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報ﾒﾆｭｰ部門別]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[ﾒﾆｭｰ部門CD]'
	SET @agstrQuery = @agstrQuery + ',[ﾒﾆｭｰ部門名称]'
	SET @agstrQuery = @agstrQuery + ',[RANK]'
	SET @agstrQuery = @agstrQuery + ',[金額]'
	SET @agstrQuery = @agstrQuery + ',[数量]'
	SET @agstrQuery = @agstrQuery + ',[原価]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + ' SELECT'
	SET @agstrQuery = @agstrQuery + '  [SESSIONID]'
	SET @agstrQuery = @agstrQuery + ' ,[作成日時]'
	SET @agstrQuery = @agstrQuery + ' ,[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' ,[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' ,メニュー部門.[ﾒﾆｭｰ部門CD]'
	SET @agstrQuery = @agstrQuery + ' ,メニュー部門.[ﾒﾆｭｰ部門名称]'
	SET @agstrQuery = @agstrQuery + ' ,RANK() OVER (PARTITION BY [SESSIONID],[作成日時],メニュー部門.[企業CD],メニュー部門.[店舗CD] ORDER BY メニュー部門.[ﾒﾆｭｰ部門CD])'
	SET @agstrQuery = @agstrQuery + ' ,メニュー部門.売価金額'
	SET @agstrQuery = @agstrQuery + ' ,メニュー部門.数量'
	SET @agstrQuery = @agstrQuery + ' ,メニュー部門.原価金額'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN (SELECT [企業CD],[店舗CD],[売上日],[ﾒﾆｭｰ部門CD],[ﾒﾆｭｰ部門名称],SUM([売価金額]) AS 売価金額,SUM([数量]) AS 数量,SUM([原価金額]) AS 原価金額'
	SET @agstrQuery = @agstrQuery + ' FROM ' + dbo.fn_GetJissekiDataSubQuery('A_日別ﾒﾆｭｰF',@targetDate,@targetDate,@strKigyoCdList,'','')
	SET @agstrQuery = @agstrQuery + ' GROUP BY [企業CD],[店舗CD],[売上日],[ﾒﾆｭｰ部門CD],[ﾒﾆｭｰ部門名称] HAVING SUM([売価金額]) > 0'
	SET @agstrQuery = @agstrQuery + ') AS メニュー部門'
	SET @agstrQuery = @agstrQuery + '  ON メニュー部門.[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND メニュー部門.[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND メニュー部門.[売上日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' WHERE [SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [作成日時] = '''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + '   AND メニュー部門.[ﾒﾆｭｰ部門CD] IS NOT NULL'
	SET @agstrQuery = @agstrQuery + ' ORDER BY'
	SET @agstrQuery = @agstrQuery + '  [SESSIONID]'
	SET @agstrQuery = @agstrQuery + ' ,[作成日時]'
	SET @agstrQuery = @agstrQuery + ' ,[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' ,[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' ,メニュー部門.[ﾒﾆｭｰ部門CD]'
	-- SQL実行
	-- SELECT @agstrQuery AS [INSERTメニュー部門別状況]
	EXEC(@agstrQuery)

	-- [WTA_営業日報個別明細]へワークデータ登録（原材料小口・経費小口）
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報個別明細]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[区分]'
	SET @agstrQuery = @agstrQuery + ',[キーCD]'
	SET @agstrQuery = @agstrQuery + ',[RANK]'
	SET @agstrQuery = @agstrQuery + ',[表示用名称]'
	SET @agstrQuery = @agstrQuery + ',[金額]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[F_小口現金出金F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[F_小口現金出金F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',CASE [M_小口現金科目].[経費区分] WHEN 0 THEN 1 WHEN 1 THEN 2 END AS [区分]'
	SET @agstrQuery = @agstrQuery + ',[F_小口現金出金F].[科目CD] AS [キーCD]'
	SET @agstrQuery = @agstrQuery + ',RANK() OVER (PARTITION BY [SESSIONID],[作成日時],[F_小口現金出金F].[企業CD],[F_小口現金出金F].[店舗CD],[M_小口現金科目].[経費区分] ORDER BY [F_小口現金出金F].[科目CD]) AS [RANK]'
	SET @agstrQuery = @agstrQuery + ',[M_小口現金科目].[科目名称] AS [表示用名称]'
	SET @agstrQuery = @agstrQuery + ',SUM([F_小口現金出金F].[金額]) AS [金額]'
	SET @agstrQuery = @agstrQuery + ' FROM [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + ' INNER JOIN [F_小口現金出金F]'
	SET @agstrQuery = @agstrQuery + '  ON [F_小口現金出金F].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [F_小口現金出金F].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND [F_小口現金出金F].[年月日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_小口現金科目]'
	SET @agstrQuery = @agstrQuery + '  ON [M_小口現金科目].[企業CD] = [F_小口現金出金F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [M_小口現金科目].[科目CD] = [F_小口現金出金F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] = '''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + '   AND [M_小口現金科目].[経費区分] IN (0, 1)'
	SET @agstrQuery = @agstrQuery + ' GROUP BY'
	SET @agstrQuery = @agstrQuery + ' [SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[F_小口現金出金F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[F_小口現金出金F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[M_小口現金科目].[経費区分]'
	SET @agstrQuery = @agstrQuery + ',[F_小口現金出金F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ',[M_小口現金科目].[科目名称]'
	-- SQL実行
	-- SELECT @agstrQuery AS [INSERT原材料小口・経費小口]
	EXEC(@agstrQuery)

	-- [WTA_営業日報個別明細]へワークデータ登録（仕入明細）
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報個別明細]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[区分]'
	SET @agstrQuery = @agstrQuery + ',[キーCD]'
	SET @agstrQuery = @agstrQuery + ',[RANK]'
	SET @agstrQuery = @agstrQuery + ',[表示用名称]'
	SET @agstrQuery = @agstrQuery + ',[金額]'
	SET @agstrQuery = @agstrQuery + ',[累計]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',仕入伝票累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',3 AS [区分]'
	SET @agstrQuery = @agstrQuery + ',仕入伝票累計.[仕入先CD] AS [キーCD]'
	SET @agstrQuery = @agstrQuery + ',RANK() OVER (PARTITION BY [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID],[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時],仕入伝票累計.[企業CD],仕入伝票累計.[店舗CD] ORDER BY [仕入伝票累計].[同一企業ﾌﾗｸﾞ] desc, [仕入伝票累計].[仕入先CD]) AS [RANK]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [仕入伝票累計].[同一企業ﾌﾗｸﾞ] = 1 THEN [M_企業仕入先].[仕入先略称] ELSE ''その他（合算分）'' END AS [表示用名称]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [WTA_営業日報テンポス].[分析金額] IN (0, 2)'
	SET @agstrQuery = @agstrQuery + ' THEN 仕入伝票日別.[店舗伝票合計金額] + 仕入伝票日別.[店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + ' ELSE 仕入伝票日別.[店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + ' END AS [金額]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [WTA_営業日報テンポス].[分析金額] IN (0, 2)'
	SET @agstrQuery = @agstrQuery + ' THEN ISNULL(仕入伝票累計.[店舗伝票合計金額],0) + ISNULL(仕入伝票累計.[店舗伝票外税消費税金額],0)'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL(仕入伝票累計.[店舗伝票合計金額],0)'
	SET @agstrQuery = @agstrQuery + ' END AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM (SELECT [S_仕入伝票HF].[企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	--                                             ↓合算企業分は通常企業分とは別に合算分のみで集約
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN 1          ELSE 0 END AS [同一企業ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN [仕入先CD] ELSE 0 END AS [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票合計金額]) AS [店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票外税消費税金額]) AS [店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '         FROM [W_S_仕入伝票HF_集約参照_合算データ] AS S_仕入伝票HF WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '         LEFT JOIN'
	SET @agstrQuery = @agstrQuery + '              M_企業 WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '           ON M_企業.企業CD = S_仕入伝票HF.企業CD'
	SET @agstrQuery = @agstrQuery + '        WHERE [作成日時] ='''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + '          AND [AspitID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '          AND [精算仕入日] >= ' + @getsudoBegin
	SET @agstrQuery = @agstrQuery + '          AND [精算仕入日] <= ''' + @targetDate + ''''
	SET @agstrQuery = @agstrQuery + '          AND [経費区分] = 0'
	SET @agstrQuery = @agstrQuery + '        GROUP BY'
	SET @agstrQuery = @agstrQuery + '              [S_仕入伝票HF].[企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN 1          ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN [仕入先CD] ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '      ) AS 仕入伝票累計'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN'
	SET @agstrQuery = @agstrQuery + '      (SELECT [企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	--                                             ↓合算企業分は通常企業分とは別に合算分のみで集約
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN 1          ELSE 0 END AS [同一企業ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN [仕入先CD] ELSE 0 END AS [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票合計金額]) AS [店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票外税消費税金額]) AS [店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '         FROM [W_S_仕入伝票HF_集約参照_合算データ] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '        WHERE [作成日時] ='''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + '          AND [AspitID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '          AND [精算仕入日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + '          AND [経費区分] = 0'
	SET @agstrQuery = @agstrQuery + '        GROUP BY'
	SET @agstrQuery = @agstrQuery + '              [企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN 1          ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN [仕入先CD] ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '      ) AS 仕入伝票日別'
	SET @agstrQuery = @agstrQuery + '   ON 仕入伝票日別.[企業CD] = 仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + '  AND 仕入伝票日別.[店舗CD] = 仕入伝票累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + '  AND 仕入伝票日別.[同一企業ﾌﾗｸﾞ] = 仕入伝票累計.[同一企業ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '  AND 仕入伝票日別.[仕入先CD] = 仕入伝票累計.[仕入先CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業仕入先]'
	SET @agstrQuery = @agstrQuery + '  ON [M_企業仕入先].[企業CD] = 仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [M_企業仕入先].[仕入先CD] = 仕入伝票累計.[仕入先CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + '  ON [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD] = 仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD] = 仕入伝票累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WTA_営業日報テンポス]'
	SET @agstrQuery = @agstrQuery + '  ON [WTA_営業日報テンポス].[SESSIONID] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[作成日時] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] ='''+@varCreateDate+''''
	-- SQL実行
	-- SELECT @agstrQuery AS [INSERT仕入明細]
	EXEC(@agstrQuery)

	-- [WTA_営業日報個別明細]へワークデータ登録（経費明細）
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報個別明細]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[区分]'
	SET @agstrQuery = @agstrQuery + ',[キーCD]'
	SET @agstrQuery = @agstrQuery + ',[RANK]'
	SET @agstrQuery = @agstrQuery + ',[表示用名称]'
	SET @agstrQuery = @agstrQuery + ',[金額]'
	SET @agstrQuery = @agstrQuery + ',[累計]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' 経費明細.[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[作成日時]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',4 AS [区分]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[キーCD]'
	SET @agstrQuery = @agstrQuery + ',RANK() OVER (PARTITION BY 経費明細.[SESSIONID],経費明細.[作成日時],経費明細.[企業CD],経費明細.[店舗CD] ORDER BY 経費明細.[キーCD]) AS [RANK]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[表示用名称]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[金額]'
	SET @agstrQuery = @agstrQuery + ',経費明細.[累計]'
	SET @agstrQuery = @agstrQuery + ' FROM'
	SET @agstrQuery = @agstrQuery + ' ('
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',仕入伝票累計.[店舗CD]'
	--                                合算分は明細の最後に表示
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [仕入伝票累計].[同一企業ﾌﾗｸﾞ] = 1 THEN 100000000000 ELSE 300000000000 END + 仕入伝票累計.[仕入先CD] AS [キーCD]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [仕入伝票累計].[同一企業ﾌﾗｸﾞ] = 1 THEN [M_企業仕入先].[仕入先略称] ELSE ''その他（合算分）'' END AS [表示用名称]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [WTA_営業日報テンポス].[分析金額] IN (0, 2)'
	SET @agstrQuery = @agstrQuery + ' THEN 仕入伝票日別.[店舗伝票合計金額] + 仕入伝票日別.[店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + ' ELSE 仕入伝票日別.[店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + ' END AS [金額]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [WTA_営業日報テンポス].[分析金額] IN (0, 2)'
	SET @agstrQuery = @agstrQuery + ' THEN ISNULL(仕入伝票累計.[店舗伝票合計金額],0) + ISNULL(仕入伝票累計.[店舗伝票外税消費税金額],0)'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL(仕入伝票累計.[店舗伝票合計金額],0)'
	SET @agstrQuery = @agstrQuery + ' END AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM (SELECT [S_仕入伝票HF].[企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	--                                             ↓合算企業分は通常企業分とは別に合算分のみで集約
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN 1          ELSE 0 END AS [同一企業ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN [仕入先CD] ELSE 0 END AS [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票合計金額]) AS [店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票外税消費税金額]) AS [店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '         FROM [W_S_仕入伝票HF_集約参照_合算データ] AS S_仕入伝票HF WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '         LEFT JOIN'
	SET @agstrQuery = @agstrQuery + '              M_企業 WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '           ON M_企業.企業CD = S_仕入伝票HF.企業CD'
	SET @agstrQuery = @agstrQuery + '        WHERE [作成日時] =''' + @varCreateDate + ''''
	SET @agstrQuery = @agstrQuery + '          AND [AspitID] = ''' + @varSessionID + ''''
	SET @agstrQuery = @agstrQuery + '          AND [精算仕入日] >= ' + @getsudoBegin
	SET @agstrQuery = @agstrQuery + '          AND [精算仕入日] <= ''' + @targetDate + ''''
	SET @agstrQuery = @agstrQuery + '          AND [経費区分] = 1'
	SET @agstrQuery = @agstrQuery + '        GROUP BY'
	SET @agstrQuery = @agstrQuery + '              [S_仕入伝票HF].[企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN 1          ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN S_仕入伝票HF.[企業CD] = S_仕入伝票HF.[合算企業CD] THEN [仕入先CD] ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '      ) AS 仕入伝票累計'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN'
	SET @agstrQuery = @agstrQuery + '      (SELECT [企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	--                                             ↓合算企業分は通常企業分とは別に合算分のみで集約
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN 1          ELSE 0 END AS [同一企業ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN [仕入先CD] ELSE 0 END AS [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票合計金額]) AS [店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '            , SUM(CASE WHEN [伝票区分] = 1 THEN -1 ELSE 1 END * [店舗伝票外税消費税金額]) AS [店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '         FROM [W_S_仕入伝票HF_集約参照_合算データ] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + '        WHERE [作成日時] =''' + @varCreateDate + ''''
	SET @agstrQuery = @agstrQuery + '          AND [AspitID] = ''' + @varSessionID + ''''
	SET @agstrQuery = @agstrQuery + '          AND [精算仕入日] = ''' + @targetDate + ''''
	SET @agstrQuery = @agstrQuery + '          AND [経費区分] = 1'
	SET @agstrQuery = @agstrQuery + '        GROUP BY'
	SET @agstrQuery = @agstrQuery + '              [企業CD]'
	SET @agstrQuery = @agstrQuery + '            , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN 1          ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '            , CASE WHEN [企業CD] = [合算企業CD] THEN [仕入先CD] ELSE 0 END'
	SET @agstrQuery = @agstrQuery + '      ) AS 仕入伝票日別'
	SET @agstrQuery = @agstrQuery + '   ON 仕入伝票日別.[企業CD] = 仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + '  AND 仕入伝票日別.[店舗CD] = 仕入伝票累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + '  AND 仕入伝票日別.[同一企業ﾌﾗｸﾞ] = 仕入伝票累計.[同一企業ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '  AND 仕入伝票日別.[仕入先CD] = 仕入伝票累計.[仕入先CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業仕入先]'
	SET @agstrQuery = @agstrQuery + '  ON [M_企業仕入先].[企業CD] = 仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [M_企業仕入先].[仕入先CD] = 仕入伝票累計.[仕入先CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + '  ON [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD] = 仕入伝票累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD] = 仕入伝票累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WTA_営業日報テンポス]'
	SET @agstrQuery = @agstrQuery + '  ON [WTA_営業日報テンポス].[SESSIONID] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[作成日時] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[企業CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WTA_営業日報テンポス].[店舗CD] = [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] ='''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + 'UNION ALL'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',200000000000 + 経費実績累計.[科目CD] AS [キーCD]'
	SET @agstrQuery = @agstrQuery + ',経費実績累計.[科目名称] AS [表示用名称]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN 経費実績固定.[金額] IS NULL'
	SET @agstrQuery = @agstrQuery + ' THEN 経費実績日別.[金額]'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL(経費実績日別.[金額],0) + 経費実績固定.[金額]'
	SET @agstrQuery = @agstrQuery + ' END AS [金額]'
	SET @agstrQuery = @agstrQuery + ',ISNULL(経費実績累計.[累計], 0) AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM'
	SET @agstrQuery = @agstrQuery + ' (SELECT [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[M_科目].[科目名称]'
	SET @agstrQuery = @agstrQuery + ' ,SUM(CASE WHEN ISNULL(経費実績入力支援_店舗.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_地区.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_企業.[入力支援ﾊﾟﾀｰﾝ], [M_科目].[予算区分])))=1'
	SET @agstrQuery = @agstrQuery + ' THEN (CASE WHEN ' + @isGetsudoEnd + ' THEN ISNULL([F_経費実績F].[実績金額], 0) ELSE ISNULL(CAST(FLOOR([F_経費実績F].[実績金額]/' + @getsudoDayCount + ') AS NUMERIC), 0) * (DATEDIFF(dd, CAST(' + @getsudoBegin + ' AS DATETIME), CAST('''+@targetDate+''' AS DATETIME)) + 1) END)'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL([F_経費実績F].[実績金額], 0)'
	SET @agstrQuery = @agstrQuery + ' END) AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM [F_経費実績F]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] ON [M_店舗].[企業CD] = [F_経費実績F].[企業CD] AND [M_店舗].[店舗CD] = [F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_科目] ON [M_科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_科目].[科目CD]=[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_企業 ON 経費実績入力支援_企業.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_企業.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_企業.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_企業.[地区CD]=0 AND 経費実績入力支援_企業.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_地区 ON 経費実績入力支援_地区.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_地区.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_地区.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_地区.[地区CD]=[M_店舗].[地区CD] AND 経費実績入力支援_地区.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_店舗 ON 経費実績入力支援_店舗.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_店舗.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_店舗.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_店舗.[地区CD]=0 AND 経費実績入力支援_店舗.[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [年月日] >= ' + @getsudoBegin + ' AND [年月日] <= '''+@targetDate+''' AND [M_科目].[経費区分] = 1'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[M_科目].[科目名称]'
	SET @agstrQuery = @agstrQuery + ') AS 経費実績累計'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN'
	SET @agstrQuery = @agstrQuery + ' (SELECT [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' ,SUM([F_経費実績F].[実績金額]) AS [金額]'
	SET @agstrQuery = @agstrQuery + ' FROM [F_経費実績F]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] ON [M_店舗].[企業CD] = [F_経費実績F].[企業CD] AND [M_店舗].[店舗CD] = [F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_科目] ON [M_科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_科目].[科目CD]=[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_企業 ON 経費実績入力支援_企業.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_企業.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_企業.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_企業.[地区CD]=0 AND 経費実績入力支援_企業.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_地区 ON 経費実績入力支援_地区.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_地区.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_地区.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_地区.[地区CD]=[M_店舗].[地区CD] AND 経費実績入力支援_地区.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_店舗 ON 経費実績入力支援_店舗.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_店舗.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_店舗.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_店舗.[地区CD]=0 AND 経費実績入力支援_店舗.[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [年月日] = '''+@targetDate+''' AND [M_科目].[経費区分] = 1 AND ISNULL(経費実績入力支援_店舗.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_地区.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_企業.[入力支援ﾊﾟﾀｰﾝ], [M_科目].[予算区分])))<>1'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ') AS 経費実績日別'
	SET @agstrQuery = @agstrQuery + '  ON 経費実績日別.[企業CD] = 経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績日別.[店舗CD] = 経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績日別.[科目CD] = 経費実績累計.[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN'
	SET @agstrQuery = @agstrQuery + ' (SELECT [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' ,SUM(CASE WHEN ' + @isGetsudoEnd + ' THEN [F_経費実績F].[実績金額] - (CAST(FLOOR([F_経費実績F].[実績金額]/' + @getsudoDayCount + ') AS NUMERIC) * (' + @getsudoDayCount + ' - 1)) ELSE CAST(FLOOR([F_経費実績F].[実績金額]/' + @getsudoDayCount + ') AS NUMERIC) END) AS [金額]'
	SET @agstrQuery = @agstrQuery + ' FROM [F_経費実績F]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] ON [M_店舗].[企業CD]=[F_経費実績F].[企業CD] AND [M_店舗].[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_科目] ON [M_科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_科目].[科目CD]=[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_企業 ON 経費実績入力支援_企業.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_企業.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_企業.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_企業.[地区CD]=0 AND 経費実績入力支援_企業.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_地区 ON 経費実績入力支援_地区.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_地区.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_地区.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_地区.[地区CD]=[M_店舗].[地区CD] AND 経費実績入力支援_地区.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_店舗 ON 経費実績入力支援_店舗.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_店舗.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_店舗.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_店舗.[地区CD]=0 AND 経費実績入力支援_店舗.[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [年月日] >= ' + @getsudoBegin + ' AND [年月日] <= '''+@targetDate+''' AND [M_科目].[経費区分] = 1 AND ISNULL(経費実績入力支援_店舗.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_地区.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_企業.[入力支援ﾊﾟﾀｰﾝ], [M_科目].[予算区分])))=1'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ') AS 経費実績固定'
	SET @agstrQuery = @agstrQuery + '  ON 経費実績固定.[企業CD] = 経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績固定.[店舗CD] = 経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績固定.[科目CD] = 経費実績累計.[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + '  ON [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD] = 経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD] = 経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] ='''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ') AS 経費明細'
	-- SQL実行
	-- SELECT @agstrQuery AS [INSERT経費明細]
	EXEC(@agstrQuery)

	-- [WTA_営業日報個別明細]へワークデータ登録（販促明細）
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [WTA_営業日報個別明細]'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',[区分]'
	SET @agstrQuery = @agstrQuery + ',[キーCD]'
	SET @agstrQuery = @agstrQuery + ',[RANK]'
	SET @agstrQuery = @agstrQuery + ',[表示用名称]'
	SET @agstrQuery = @agstrQuery + ',[数量]'
	SET @agstrQuery = @agstrQuery + ',[金額]'
	SET @agstrQuery = @agstrQuery + ',[累計]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' 販促明細.[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[作成日時]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',5 AS [区分]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[キーCD]'
	SET @agstrQuery = @agstrQuery + ',RANK() OVER (PARTITION BY 販促明細.[SESSIONID],販促明細.[作成日時],販促明細.[企業CD],販促明細.[店舗CD] ORDER BY 販促明細.[キーCD],販促明細.[表示用名称]) AS [RANK]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[表示用名称]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[数量]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[金額]'
	SET @agstrQuery = @agstrQuery + ',販促明細.[累計]'
	SET @agstrQuery = @agstrQuery + ' FROM'
	SET @agstrQuery = @agstrQuery + ' ('
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',ﾁｹｯﾄ売上累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',ﾁｹｯﾄ売上累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',100000000000 + ﾁｹｯﾄ売上累計.[ﾁｹｯﾄCD] AS [キーCD]'
	SET @agstrQuery = @agstrQuery + ',ﾁｹｯﾄ売上累計.[ﾁｹｯﾄ名称] AS [表示用名称]'
	SET @agstrQuery = @agstrQuery + ',ﾁｹｯﾄ売上日別.[件数] AS [数量]'
	SET @agstrQuery = @agstrQuery + ',ﾁｹｯﾄ売上日別.[金額] AS [金額]'
	SET @agstrQuery = @agstrQuery + ',ISNULL(ﾁｹｯﾄ売上累計.[累計], 0) AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM'
	SET @agstrQuery = @agstrQuery + ' (SELECT [A_日別ﾁｹｯﾄ売上F].[企業CD],[A_日別ﾁｹｯﾄ売上F].[店舗CD],[A_日別ﾁｹｯﾄ売上F].[ﾁｹｯﾄCD], [A_日別ﾁｹｯﾄ売上F].[ﾁｹｯﾄ名称],SUM(ISNULL([A_日別ﾁｹｯﾄ売上F].[金額], 0)) AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM [A_日別ﾁｹｯﾄ売上F] LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[A_日別ﾁｹｯﾄ売上F].[企業CD] LEFT JOIN [M_売上ﾁｹｯﾄ] ON [M_売上ﾁｹｯﾄ].[企業CD]=[A_日別ﾁｹｯﾄ売上F].[企業CD] AND [M_売上ﾁｹｯﾄ].[ﾁｹｯﾄCD]=[A_日別ﾁｹｯﾄ売上F].[ﾁｹｯﾄCD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [売上日] >= ' + @getsudoBegin + ' AND [売上日] <= '''+@targetDate+''' AND [M_売上ﾁｹｯﾄ].[ﾁｹｯﾄ区分]=3'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [A_日別ﾁｹｯﾄ売上F].[企業CD],[店舗CD],[A_日別ﾁｹｯﾄ売上F].[ﾁｹｯﾄCD],[A_日別ﾁｹｯﾄ売上F].[ﾁｹｯﾄ名称]'
	SET @agstrQuery = @agstrQuery + ') AS ﾁｹｯﾄ売上累計'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [A_日別ﾁｹｯﾄ売上F] AS ﾁｹｯﾄ売上日別'
	SET @agstrQuery = @agstrQuery + '  ON ﾁｹｯﾄ売上日別.[企業CD] = ﾁｹｯﾄ売上累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND ﾁｹｯﾄ売上日別.[店舗CD] = ﾁｹｯﾄ売上累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND ﾁｹｯﾄ売上日別.[ﾁｹｯﾄCD] = ﾁｹｯﾄ売上累計.[ﾁｹｯﾄCD]'
	SET @agstrQuery = @agstrQuery + ' AND ﾁｹｯﾄ売上日別.[ﾁｹｯﾄ名称] = ﾁｹｯﾄ売上累計.[ﾁｹｯﾄ名称]'
	SET @agstrQuery = @agstrQuery + ' AND ﾁｹｯﾄ売上日別.[売上日] = '''+@targetDate+''''
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + '  ON [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD] = ﾁｹｯﾄ売上累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD] = ﾁｹｯﾄ売上累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] ='''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + 'UNION ALL'
	SET @agstrQuery = @agstrQuery + ' '
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ',経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ',200000000000 + (経費実績累計.[科目CD] * 10000) + 経費実績累計.[補助科目CD] AS [キーCD]'
	SET @agstrQuery = @agstrQuery + ',ISNULL(経費実績累計.[補助科目名称],経費実績累計.[科目名称]) AS [表示用名称]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN 経費実績固定.[数量] IS NULL'
	SET @agstrQuery = @agstrQuery + ' THEN 経費実績日別.[数量]'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL(経費実績日別.[数量],0) + 経費実績固定.[数量]'
	SET @agstrQuery = @agstrQuery + ' END AS [数量]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN 経費実績固定.[金額] IS NULL'
	SET @agstrQuery = @agstrQuery + ' THEN 経費実績日別.[金額]'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL(経費実績日別.[金額],0) + 経費実績固定.[金額]'
	SET @agstrQuery = @agstrQuery + ' END AS [金額]'
	SET @agstrQuery = @agstrQuery + ',ISNULL(経費実績累計.[累計], 0) AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM'
	SET @agstrQuery = @agstrQuery + ' (SELECT [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[F_経費実績F].[補助科目CD],[M_科目].[科目名称],[M_補助科目].[補助科目名称]'
	SET @agstrQuery = @agstrQuery + ' ,SUM(CASE WHEN ISNULL(経費実績入力支援_店舗.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_地区.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_企業.[入力支援ﾊﾟﾀｰﾝ], [M_科目].[予算区分])))=1'
	SET @agstrQuery = @agstrQuery + ' THEN (CASE WHEN ' + @isGetsudoEnd + ' THEN ISNULL([F_経費実績F].[実績金額], 0) ELSE ISNULL(CAST(FLOOR([F_経費実績F].[実績金額]/' + @getsudoDayCount + ') AS NUMERIC), 0) * (DATEDIFF(dd, CAST(' + @getsudoBegin + ' AS DATETIME), CAST('''+@targetDate+''' AS DATETIME)) + 1) END)'
	SET @agstrQuery = @agstrQuery + ' ELSE ISNULL([F_経費実績F].[実績金額], 0)'
	SET @agstrQuery = @agstrQuery + ' END) AS [累計]'
	SET @agstrQuery = @agstrQuery + ' FROM [F_経費実績F]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] ON [M_店舗].[企業CD] = [F_経費実績F].[企業CD] AND [M_店舗].[店舗CD] = [F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業修正] ON [M_企業修正].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_科目] ON [M_科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_科目].[科目CD]=[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_補助科目] ON [M_補助科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_補助科目].[科目CD]=[F_経費実績F].[科目CD] AND [M_補助科目].[補助科目CD]=[F_経費実績F].[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_企業 ON 経費実績入力支援_企業.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_企業.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_企業.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_企業.[地区CD]=0 AND 経費実績入力支援_企業.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_地区 ON 経費実績入力支援_地区.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_地区.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_地区.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_地区.[地区CD]=[M_店舗].[地区CD] AND 経費実績入力支援_地区.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_店舗 ON 経費実績入力支援_店舗.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_店舗.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_店舗.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_店舗.[地区CD]=0 AND 経費実績入力支援_店舗.[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [M_企業修正].[販促情報表示区分] = 1 AND [年月日] >= ' + @getsudoBegin + ' AND [年月日] <= '''+@targetDate+''' AND [M_科目].[経費区分] = 1 AND EXISTS (SELECT * FROM [M_販促科目] WHERE [M_販促科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_販促科目].[科目CD]=[F_経費実績F].[科目CD])'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[F_経費実績F].[補助科目CD],[M_科目].[科目名称],[M_補助科目].[補助科目名称]'
	SET @agstrQuery = @agstrQuery + ') AS 経費実績累計'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN'
	SET @agstrQuery = @agstrQuery + ' (SELECT [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[F_経費実績F].[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ' ,NULLIF(COUNT([F_経費実績F].[実績金額]), 0) AS [数量]'
	SET @agstrQuery = @agstrQuery + ' ,SUM([F_経費実績F].[実績金額]) AS [金額]'
	SET @agstrQuery = @agstrQuery + ' FROM [F_経費実績F]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] ON [M_店舗].[企業CD] = [F_経費実績F].[企業CD] AND [M_店舗].[店舗CD] = [F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_科目] ON [M_科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_科目].[科目CD]=[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_企業 ON 経費実績入力支援_企業.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_企業.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_企業.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_企業.[地区CD]=0 AND 経費実績入力支援_企業.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_地区 ON 経費実績入力支援_地区.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_地区.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_地区.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_地区.[地区CD]=[M_店舗].[地区CD] AND 経費実績入力支援_地区.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_店舗 ON 経費実績入力支援_店舗.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_店舗.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_店舗.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_店舗.[地区CD]=0 AND 経費実績入力支援_店舗.[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [年月日] = '''+@targetDate+''' AND [M_科目].[経費区分] = 1 AND ISNULL(経費実績入力支援_店舗.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_地区.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_企業.[入力支援ﾊﾟﾀｰﾝ], [M_科目].[予算区分])))<>1'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[F_経費実績F].[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ') AS 経費実績日別'
	SET @agstrQuery = @agstrQuery + '  ON 経費実績日別.[企業CD] = 経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績日別.[店舗CD] = 経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績日別.[科目CD] = 経費実績累計.[科目CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績日別.[補助科目CD] = 経費実績累計.[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN'
	SET @agstrQuery = @agstrQuery + ' (SELECT [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[F_経費実績F].[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ' ,NULLIF(COUNT([F_経費実績F].[実績金額]), 0) AS [数量]'
	SET @agstrQuery = @agstrQuery + ' ,SUM(CASE WHEN ' + @isGetsudoEnd + ' THEN [F_経費実績F].[実績金額] - (CAST(FLOOR([F_経費実績F].[実績金額]/' + @getsudoDayCount + ') AS NUMERIC) * (' + @getsudoDayCount + ' - 1)) ELSE CAST(FLOOR([F_経費実績F].[実績金額]/' + @getsudoDayCount + ') AS NUMERIC) END) AS [金額]'
	SET @agstrQuery = @agstrQuery + ' FROM [F_経費実績F]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業] ON [M_企業].[企業CD]=[F_経費実績F].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_店舗] ON [M_店舗].[企業CD]=[F_経費実績F].[企業CD] AND [M_店舗].[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_科目] ON [M_科目].[企業CD]=[F_経費実績F].[企業CD] AND [M_科目].[科目CD]=[F_経費実績F].[科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_企業 ON 経費実績入力支援_企業.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_企業.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_企業.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_企業.[地区CD]=0 AND 経費実績入力支援_企業.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_地区 ON 経費実績入力支援_地区.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_地区.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_地区.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_地区.[地区CD]=[M_店舗].[地区CD] AND 経費実績入力支援_地区.[店舗CD]=0'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_経費実績入力支援] AS 経費実績入力支援_店舗 ON 経費実績入力支援_店舗.[企業CD]=[F_経費実績F].[企業CD] AND 経費実績入力支援_店舗.[科目CD]=[F_経費実績F].[科目CD] AND 経費実績入力支援_店舗.[補助科目CD]=[F_経費実績F].[補助科目CD] AND 経費実績入力支援_店舗.[地区CD]=0 AND 経費実績入力支援_店舗.[店舗CD]=[F_経費実績F].[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [年月日] >= ' + @getsudoBegin + ' AND [年月日] <= '''+@targetDate+''' AND [M_科目].[経費区分] = 1 AND ISNULL(経費実績入力支援_店舗.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_地区.[入力支援ﾊﾟﾀｰﾝ], ISNULL(経費実績入力支援_企業.[入力支援ﾊﾟﾀｰﾝ], [M_科目].[予算区分])))=1'
	SET @agstrQuery = @agstrQuery + ' GROUP BY [F_経費実績F].[企業CD],[F_経費実績F].[店舗CD],[F_経費実績F].[科目CD],[F_経費実績F].[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ') AS 経費実績固定'
	SET @agstrQuery = @agstrQuery + '  ON 経費実績固定.[企業CD] = 経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績固定.[店舗CD] = 経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績固定.[科目CD] = 経費実績累計.[科目CD]'
	SET @agstrQuery = @agstrQuery + ' AND 経費実績固定.[補助科目CD] = 経費実績累計.[補助科目CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ]'
	SET @agstrQuery = @agstrQuery + '  ON [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[企業CD] = 経費実績累計.[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[店舗CD] = 経費実績累計.[店舗CD]'
	SET @agstrQuery = @agstrQuery + ' WHERE [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[SESSIONID] = '''+@varSessionID+''''
	SET @agstrQuery = @agstrQuery + '   AND [WZ_ﾊﾞｯﾁ処理ﾊﾟﾗﾒｰﾀ].[作成日時] ='''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ') AS 販促明細'
	-- SQL実行
	-- SELECT @agstrQuery AS [INSERT販促明細]
	EXEC(@agstrQuery)

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
