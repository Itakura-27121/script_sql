if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_W_DL_S_仕入伝票MF作成1_EatAnd]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_W_DL_S_仕入伝票MF作成1_EatAnd]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PS_W_DL_S_仕入伝票MF作成1_EatAnd
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@numPatternCode			numeric(5, 0)
	,@numKigyoCode				numeric(8, 0)
	,@numStartup				numeric(1, 0)
	,@varDateColName			varchar(50)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
	,@varOutputBeginDate		varchar(10)
	,@varProcessStartDateTime	varchar(19)
	,@numChushutsuKubun			numeric(1, 0)
	,@numDenpyoKubun			numeric(1, 0)
	,@numExistsShiiresaki		numeric(1, 0)
	,@numExistsBumon			numeric(1, 0)
	,@numExistsKamoku			numeric(1, 0)
	,@numExistsDaiBunrui		numeric(1, 0)
	,@numExistsChuBunrui		numeric(1, 0)
	,@numShokuzaiCodeKubun		numeric(1, 0)
	,@varShokuzaiCodeFrom		varchar(13)
	,@varShokuzaiCodeTo			varchar(13)
	,@numExistsShokuzaiCode		numeric(1, 0)
	,@varShokuzaiName			varchar(50)
	,@varJishaKanriKoumoku		varchar(50)
	,@varJisshiDateF			varchar(10)
	,@varJisshiDateT			varchar(10)
	,@numTeikyoTimeCode			numeric(8, 0)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PS_W_DL_S_仕入伝票MF作成1_EatAnd]
 *  機能概要    : S_仕入伝票MFのデータをW_DL_S_仕入伝票MFへ登録
 *  引数        : @varSessionId		: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @numPatternCode			: パターンCD
 *              : @numKigyoCode				: 企業CD
 *              : @numStartup				: 起動タイプ（1:仕入実績DL画面起動）
 *              : @varDateColName			: 対象期間項目名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *              : @varOutputBeginDate		: 出力対象開始日
 *              : @varProcessStartDateTime	: 処理開始日時
 *              : @numChushutsuKubun		: 抽出区分
 *              : @numDenpyoKubun			: 伝票区分
 *              : @numExistsShiiresaki		: 抽出条件選択有無（仕入先）
 *              : @numExistsBumon			: 抽出条件選択有無（部門）
 *              : @numExistsKamoku			: 抽出条件選択有無（科目）
 *              : @numExistsDaiBunrui		: 抽出条件選択有無（大分類）
 *              : @numExistsChuBunrui		: 抽出条件選択有無（中分類）
 *              : @numShokuzaiCodeKubun		: 食材コード区分
 *              : @varShokuzaiCodeFrom		: 食材コードFrom
 *              : @varShokuzaiCodeTo		: 食材コードTo
 *              : @numExistsShokuzaiCode	: 抽出条件選択有無（食材CD(複数)）
 *              : @varShokuzaiName			: 食材名称
 *              : @varJishaKanriKoumoku		: 自社管理項目
 *              : @varJisshiDateF			: 実施日From
 *              : @varJisshiDateT			: 実施日To
 *              : @numTeikyoTimeCode		: 提供時間CD
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.6.15   No.16_007 ホンダ開発(#208) 新規作成 by 吉村
 *              : Rev 16.10.7   引数に企業CD追加(レスポンス対応) by 福岡
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_S_仕入伝票MF]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	AND [パターンCD] = @numPatternCode
	

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL文
	
	-- SQL構築
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_DL_S_仕入伝票MF]'
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[サーバー名]'
	SET @agstrQuery = @agstrQuery + ',[パターンCD]'
	SET @agstrQuery = @agstrQuery + ',[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[企業伝票番号]'
	SET @agstrQuery = @agstrQuery + ',[行番号]'
	SET @agstrQuery = @agstrQuery + ',[大分類CD]'
	SET @agstrQuery = @agstrQuery + ',[中分類CD]'
	SET @agstrQuery = @agstrQuery + ',[企業食材CD]'
	SET @agstrQuery = @agstrQuery + ',[企業食材名称]'
	SET @agstrQuery = @agstrQuery + ',[業者CD]'
	SET @agstrQuery = @agstrQuery + ',[業者食材CD]'
	SET @agstrQuery = @agstrQuery + ',[店舗仕入単価]'
	SET @agstrQuery = @agstrQuery + ',[仕入単価]'
	SET @agstrQuery = @agstrQuery + ',[発注数量]'
	SET @agstrQuery = @agstrQuery + ',[仕入数量]'
	SET @agstrQuery = @agstrQuery + ',[店舗仕入金額]'
	SET @agstrQuery = @agstrQuery + ',[仕入金額]'
	SET @agstrQuery = @agstrQuery + ',[自社管理項目]'
	SET @agstrQuery = @agstrQuery + ') '
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [W_DL_S_仕入伝票HF].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_S_仕入伝票HF].[作成日時]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_S_仕入伝票HF].[サーバー名]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_S_仕入伝票HF].[パターンCD]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[企業CD]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[企業伝票番号]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[行番号]'
	SET @agstrQuery = @agstrQuery + ',[M_企業食材].[大分類CD]'
	SET @agstrQuery = @agstrQuery + ',[M_企業食材].[中分類CD]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[企業食材CD]'
	SET @agstrQuery = @agstrQuery + ',[M_企業食材].[企業食材名称]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_S_仕入伝票HF].[仕入先CD] AS [業者CD]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[業者食材CD]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[店舗仕入単価]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[仕入単価]'
	SET @agstrQuery = @agstrQuery + ',[S_仕入伝票MF].[発注数量]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [W_DL_S_仕入伝票HF].[伝票区分]=1 THEN -[S_仕入伝票MF].[仕入数量] ELSE [S_仕入伝票MF].[仕入数量] END AS [仕入数量]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [W_DL_S_仕入伝票HF].[伝票区分]=1 THEN -[S_仕入伝票MF].[店舗仕入金額] ELSE [S_仕入伝票MF].[店舗仕入金額] END AS [店舗仕入金額]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [W_DL_S_仕入伝票HF].[伝票区分]=1 THEN -[S_仕入伝票MF].[仕入金額] ELSE [S_仕入伝票MF].[仕入金額] END AS [仕入金額]'
	SET @agstrQuery = @agstrQuery + ',[M_企業食材].[自社管理項目]'
	SET @agstrQuery = @agstrQuery + ' FROM [S_仕入伝票MF] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + ' INNER JOIN [W_DL_S_仕入伝票HF] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + ' ON [W_DL_S_仕入伝票HF].[企業CD] = [S_仕入伝票MF].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_S_仕入伝票HF].[企業伝票番号] = [S_仕入伝票MF].[企業伝票番号]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [M_企業食材] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + ' ON [M_企業食材].[企業CD] = [S_仕入伝票MF].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [M_企業食材].[企業食材CD] = [S_仕入伝票MF].[企業食材CD]'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN [S_仕入伝票ｻﾌﾞMF] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + ' ON [S_仕入伝票ｻﾌﾞMF].[企業CD] = [S_仕入伝票MF].[企業CD]'
	SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票ｻﾌﾞMF].[企業伝票番号] = [S_仕入伝票MF].[企業伝票番号]'
	SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票ｻﾌﾞMF].[行番号] = [S_仕入伝票MF].[行番号]'
	SET @agstrQuery = @agstrQuery + ' WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = '''+@varSessionId+''''
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_S_仕入伝票HF].[作成日時] = '''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_S_仕入伝票HF].[サーバー名] = '''+@varServerName+''''
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_S_仕入伝票HF].[パターンCD] = '+CONVERT(varchar, @numPatternCode)
	IF @numKigyoCode <> 0 --企業指定有
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [W_DL_S_仕入伝票HF].[企業CD] = '+CONVERT(varchar, @numKigyoCode)
	END
	SET @agstrQuery = @agstrQuery + ' AND Right(S_仕入伝票MF.企業食材CD, 4) BETWEEN ''6000'' AND ''6999'''
	-- 企業食材CDによる絞り込み
	IF @numShokuzaiCodeKubun = 1 --値指定
	BEGIN
		IF @varShokuzaiCodeFrom <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票MF].[企業食材CD] = '''+@varShokuzaiCodeFrom+''''
	END
	IF @numShokuzaiCodeKubun = 3 --前方一致
	BEGIN
		IF @varShokuzaiCodeFrom <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票MF].[企業食材CD] LIKE '''+@varShokuzaiCodeFrom+'%'''
	END
	IF @numShokuzaiCodeKubun = 4 --範囲指定
	BEGIN
		IF @varShokuzaiCodeFrom <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票MF].[企業食材CD] >= '''+@varShokuzaiCodeFrom+''''
		IF @varShokuzaiCodeTo <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票MF].[企業食材CD] <= '''+@varShokuzaiCodeTo+''''
	END
	IF @numShokuzaiCodeKubun = 2 --複数指定
	BEGIN
		IF @numExistsShokuzaiCode = 1
		BEGIN
			SET @agstrQuery = @agstrQuery + ' AND EXISTS '
			IF @numStartup = 1 --仕入実績DL画面起動
			BEGIN
				SET @agstrQuery = @agstrQuery + '(SELECT * FROM [WS_仕入実績DL_検索条件_入力コード] WITH(NOLOCK)'
				SET @agstrQuery = @agstrQuery + ' WHERE [WS_仕入実績DL_検索条件_入力コード].[SESSIONID] = [W_DL_S_仕入伝票HF].[SESSIONID]'
				SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_入力コード].[作成日時] = [W_DL_S_仕入伝票HF].[作成日時]'
				SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_入力コード].[サーバー名] = [W_DL_S_仕入伝票HF].[サーバー名]'
				SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_入力コード].[入力コード] = [S_仕入伝票MF].[企業食材CD]'
				SET @agstrQuery = @agstrQuery + ')'
			END
			ELSE
			BEGIN
				SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_仕入実績DL_検索条件_入力コード] WITH(NOLOCK)'
				SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入実績DL_検索条件_入力コード].[ﾊﾟﾀｰﾝCD] = [W_DL_S_仕入伝票HF].[パターンCD]'
				SET @agstrQuery = @agstrQuery + ' AND [M_仕入実績DL_検索条件_入力コード].[入力コード] = [S_仕入伝票MF].[企業食材CD]'
				SET @agstrQuery = @agstrQuery + ')'
			END
		END
	END
	-- 食材名称による絞り込み
	IF @varShokuzaiName <> ''
		SET @agstrQuery = @agstrQuery + ' AND [M_企業食材].[企業食材名称] LIKE ''%'+@varShokuzaiName+'%'''
	-- 選択大分類による絞り込み
	IF @numExistsDaiBunrui = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND EXISTS '
		IF @numStartup = 1 --仕入実績DL画面起動
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [WS_仕入実績DL_検索条件_選択大分類] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [WS_仕入実績DL_検索条件_選択大分類].[SESSIONID] = [W_DL_S_仕入伝票HF].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択大分類].[作成日時] = [W_DL_S_仕入伝票HF].[作成日時]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択大分類].[サーバー名] = [W_DL_S_仕入伝票HF].[サーバー名]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択大分類].[選択企業CD] = [M_企業食材].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択大分類].[選択大分類CD] = [M_企業食材].[大分類CD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
		ELSE
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_仕入実績DL_検索条件_選択大分類] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入実績DL_検索条件_選択大分類].[ﾊﾟﾀｰﾝCD] = [W_DL_S_仕入伝票HF].[パターンCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_仕入実績DL_検索条件_選択大分類].[選択企業CD] = [M_企業食材].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_仕入実績DL_検索条件_選択大分類].[選択大分類CD] = [M_企業食材].[大分類CD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
	END
	-- 選択中分類による絞り込み
	IF @numExistsChuBunrui = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND EXISTS '
		IF @numStartup = 1 --仕入実績DL画面起動
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [WS_仕入実績DL_検索条件_選択中分類] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [WS_仕入実績DL_検索条件_選択中分類].[SESSIONID] = [W_DL_S_仕入伝票HF].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択中分類].[作成日時] = [W_DL_S_仕入伝票HF].[作成日時]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択中分類].[サーバー名] = [W_DL_S_仕入伝票HF].[サーバー名]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択中分類].[選択企業CD] = [M_企業食材].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択中分類].[選択大分類CD] = [M_企業食材].[大分類CD]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_仕入実績DL_検索条件_選択中分類].[選択中分類CD] = [M_企業食材].[中分類CD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
		ELSE
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_仕入実績DL_検索条件_選択中分類] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入実績DL_検索条件_選択中分類].[ﾊﾟﾀｰﾝCD] = [W_DL_S_仕入伝票HF].[パターンCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_仕入実績DL_検索条件_選択中分類].[選択企業CD] = [M_企業食材].[企業CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_仕入実績DL_検索条件_選択中分類].[選択大分類CD] = [M_企業食材].[大分類CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_仕入実績DL_検索条件_選択中分類].[選択中分類CD] = [M_企業食材].[中分類CD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
	END
	-- メーカー名 （※DB上の自社管理項目）による絞り込み
	IF @varJishaKanriKoumoku <> ''
		SET @agstrQuery = @agstrQuery + ' AND [M_企業食材].[自社管理項目] LIKE ''%'+@varJishaKanriKoumoku+'%'''
	-- 実施日による絞り込み
	IF @varJisshiDateF <> ''
		SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票ｻﾌﾞMF].[実施日] >= '''+@varJisshiDateF+''''
	IF @varJisshiDateT <> ''
		SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票ｻﾌﾞMF].[実施日] <= '''+@varJisshiDateT+''''
	-- 提供時間CDによる絞り込み
	IF @numTeikyoTimeCode > 0
		SET @agstrQuery = @agstrQuery + ' AND [S_仕入伝票ｻﾌﾞMF].[提供時間CD] = '+CONVERT(varchar, @numTeikyoTimeCode)
	
	EXEC dbo.P_EXECSQL @agstrQuery, 'PS_W_DL_S_仕入伝票MF作成1_EatAnd'
	
	IF @@error = 0
	BEGIN
		RETURN 0
	END
	ELSE
	BEGIN
		RETURN -1
	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
