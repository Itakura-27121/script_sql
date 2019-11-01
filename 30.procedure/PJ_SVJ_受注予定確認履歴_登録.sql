if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_SVJ_受注予定確認履歴_登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_SVJ_受注予定確認履歴_登録]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE [dbo].[PJ_SVJ_受注予定確認履歴_登録]
	 @numShoriID numeric(32,0)						/* 処理ID */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PJ_SVJ_受注予定確認履歴_登録
 *	機能概要	: 受注予定確認履歴プレビュー用の登録プロシージャ
 *	引数		: numRirekiID						: 履歴ID
 *	戻値		: 0(成功) or ｴﾗｰｺｰﾄﾞ
 *	備考		: 
 *	更新履歴	: Rev 16.9.27 新規作成 by 力久.
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)		-- SQL文
	DECLARE @agvarNouhinbiFrom 		varchar(10)			-- 納品日From
	DECLARE @agnumRirekiID 			numeric(32,0)		-- 履歴ID
	DECLARE @agnumOutputType		numeric(1,0)		-- 出力区分
	DECLARE @agnumKaiPageKubun		numeric(1,0)		-- 改ページ区分
	
	
    /* ************************************************* */
    /* ******** [L_受注予定出力ログ]の取得 ********* */
    /* ************************************************* */
    
	SELECT @agnumRirekiID=[履歴ID]
	FROM [L_受注予定出力ログ] WITH(NOLOCK)
	WHERE [処理ID] = @numShoriID


    /* ************************************************* */
    /* ******** [L_受注予定検索実行履歴]の取得 ********* */
    /* ************************************************* */
	
	SELECT @agvarNouhinbiFrom=[納品日From]
			,@agnumOutputType=[出力区分]
			,@agnumKaiPageKubun=[改ページ区分]
	FROM [L_受注予定検索実行履歴] WITH(NOLOCK)
	WHERE [履歴ID] = @agnumRirekiID


    /* **************************************** */
    /* *******[SVJ_受注予定確認履歴]へ登録 ******* */
    /* **************************************** */
	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [SVJ_受注予定確認履歴] ( '
	SET @agstrQuery = @agstrQuery + '  [処理ID]'
	SET @agstrQuery = @agstrQuery + '  , [企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業名称]'
	SET @agstrQuery = @agstrQuery + '  , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '  , [店舗名称]'
	SET @agstrQuery = @agstrQuery + '  , [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '  , [営業所CD]'
	SET @agstrQuery = @agstrQuery + '  , [大分類CD]'
	SET @agstrQuery = @agstrQuery + '  , [大分類名称]'
	SET @agstrQuery = @agstrQuery + '  , [企業食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [業者食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [業者食材名称]'
	SET @agstrQuery = @agstrQuery + '  , [規格]'
	SET @agstrQuery = @agstrQuery + '  , [単価単位]'
	SET @agstrQuery = @agstrQuery + '  , [発注単位]'
	SET @agstrQuery = @agstrQuery + '  , [入数]'
	SET @agstrQuery = @agstrQuery + '  , [配送ﾊﾟﾀｰﾝCD]'
	SET @agstrQuery = @agstrQuery + '  , [配送ﾊﾟﾀｰﾝ名称]'
	SET @agstrQuery = @agstrQuery + '  , [納品日From]'
	SET @agstrQuery = @agstrQuery + '  , [数量1]'
	SET @agstrQuery = @agstrQuery + '  , [数量2]'
	SET @agstrQuery = @agstrQuery + '  , [数量3]'
	SET @agstrQuery = @agstrQuery + '  , [数量4]'
	SET @agstrQuery = @agstrQuery + '  , [数量5]'
	SET @agstrQuery = @agstrQuery + '  , [数量6]'
	SET @agstrQuery = @agstrQuery + '  , [数量7]'
	SET @agstrQuery = @agstrQuery + '  , [前回数量計]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + 'SELECT '
	SET @agstrQuery = @agstrQuery + '	  ' + CONVERT(varchar,@numShoriID) + ' AS 処理ID '
	SET @agstrQuery = @agstrQuery + '	, [L_受注予定スナップショット].[企業CD] '
	SET @agstrQuery = @agstrQuery + '	, [M_企業].[企業略称] '

    IF @agnumOutputType = 1
	BEGIN
        --出力区分が[企業単位]の場合
		SET @agstrQuery = @agstrQuery + '	, 0 AS 店舗CD '
		SET @agstrQuery = @agstrQuery + '	, '''' AS 店舗名称 '
	END
    Else
	BEGIN
        --出力区分が[店舗単位]の場合
		SET @agstrQuery = @agstrQuery + '	, [L_受注予定スナップショット].[店舗CD] '
		SET @agstrQuery = @agstrQuery + '	, [M_店舗].[店舗名称] '
    End

	SET @agstrQuery = @agstrQuery + '	, [L_受注予定スナップショット].[仕入先CD] '
	SET @agstrQuery = @agstrQuery + '	, [L_受注予定スナップショット].[営業所CD] '
	SET @agstrQuery = @agstrQuery + '	, 0 AS 大分類CD '
	SET @agstrQuery = @agstrQuery + '	, '''' AS 大分類名称 '
	SET @agstrQuery = @agstrQuery + '	, [L_受注予定スナップショット].[企業食材CD] '
	SET @agstrQuery = @agstrQuery + '	, '''' AS 業者食材CD '
	SET @agstrQuery = @agstrQuery + '	, '''' AS 業者食材名称 '
	SET @agstrQuery = @agstrQuery + '	, '''' AS 規格 '
	SET @agstrQuery = @agstrQuery + '	, 0 AS 単価単位 '
	SET @agstrQuery = @agstrQuery + '	, 0 AS 発注単位 '
	SET @agstrQuery = @agstrQuery + '	, 0 AS 入数 '

	IF @agnumKaiPageKubun = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + '	, -999 AS 配送ﾊﾟﾀｰﾝCD '
	END
	Else
	BEGIN
		SET @agstrQuery = @agstrQuery + '	, [L_受注予定スナップショット].[配送ﾊﾟﾀｰﾝCD] '
    End
	
	SET @agstrQuery = @agstrQuery + '	, '''' AS 配送ﾊﾟﾀｰﾝ名称 '
	SET @agstrQuery = @agstrQuery + '	, ''' + @agvarNouhinbiFrom + ''' AS 納品日From '
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,0,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量1'
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,1,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量2'
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,2,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量3'
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,3,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量4'
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,4,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量5'
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,5,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量6'
	SET @agstrQuery = @agstrQuery + '  , SUM(CASE WHEN 納品日 = CONVERT(varchar,DATEADD(d,6,''' + @agvarNouhinbiFrom + '''),111) THEN 数量 ELSE 0 END) AS 数量7'
	SET @agstrQuery = @agstrQuery + '	, 0 AS [前回数量計]  '
	SET @agstrQuery = @agstrQuery + 'FROM [L_受注予定スナップショット] WITH(NOLOCK) '
	SET @agstrQuery = @agstrQuery + 'LEFT JOIN [M_企業] WITH(NOLOCK) '
	SET @agstrQuery = @agstrQuery + ' ON [M_企業].[企業CD] = [L_受注予定スナップショット].[企業CD] '
	SET @agstrQuery = @agstrQuery + 'LEFT JOIN [M_店舗] WITH(NOLOCK) '
	SET @agstrQuery = @agstrQuery + '  ON [M_店舗].[企業CD] = [L_受注予定スナップショット].[企業CD] '
	SET @agstrQuery = @agstrQuery + ' AND  [M_店舗].[店舗CD] = [L_受注予定スナップショット].[店舗CD] '
	SET @agstrQuery = @agstrQuery + 'WHERE [L_受注予定スナップショット].[履歴ID] = ' + CONVERT(varchar,@agnumRirekiID)
	SET @agstrQuery = @agstrQuery + ' GROUP BY'
	SET @agstrQuery = @agstrQuery + '    [L_受注予定スナップショット].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業].[企業略称]'

	IF @agnumOutputType = 2	
	--出力区分が[店舗単位]の場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '  , [L_受注予定スナップショット].[店舗CD]'
		SET @agstrQuery = @agstrQuery + '  , [M_店舗].[店舗名称]'
	END

	SET @agstrQuery = @agstrQuery + '  , [L_受注予定スナップショット].[仕入先CD]'
	SET @agstrQuery = @agstrQuery + '  , [L_受注予定スナップショット].[営業所CD]'
	SET @agstrQuery = @agstrQuery + '  , [L_受注予定スナップショット].[企業食材CD]'
	IF @agnumKaiPageKubun = 2
	--配送ごとに改ページする場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '  , [L_受注予定スナップショット].[配送ﾊﾟﾀｰﾝCD]'
	END

	-- SQL実行
	EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_SVJ_受注予定確認履歴_登録'
	IF @@error <> 0 GOTO ErrorProc



	Return 0

/* エラー時処理 */
ErrorProc:
	RETURN @@error

END

GO


