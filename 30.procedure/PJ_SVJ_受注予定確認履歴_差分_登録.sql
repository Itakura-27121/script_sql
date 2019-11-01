if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_SVJ_受注予定確認履歴_差分_登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_SVJ_受注予定確認履歴_差分_登録]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE [dbo].[PJ_SVJ_受注予定確認履歴_差分_登録]
	 @numShoriID numeric(32,0)						/* 処理ID */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PJ_SVJ_受注予定確認履歴_差分_登録
 *	機能概要	: 受注予定確認履歴プレビュー用の登録プロシージャ
 *	引数		: numShoriID						: 処理ID
 *	戻値		: 0(成功) or ｴﾗｰｺｰﾄﾞ
 *	備考		: 
 *	更新履歴	: Rev 16.9.27 新規作成 by 力久.
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)		-- SQL文
	/* L_受注予定出力ログ */
	DECLARE @agnumRirekiID 			numeric(32,0)		-- 履歴ID
	/* L_受注予定検索実行履歴 */
	DECLARE @agnumKigyoCD 			numeric(8,0)		-- 企業CD
	DECLARE @agnumSabunRirekiID		numeric(32,0)		-- 差分履歴ID
	DECLARE @agvarNouhinbiFrom 		varchar(10)			-- 納品日From
	DECLARE @agnumOutputType		numeric(1,0)		-- 出力区分
	DECLARE @agnumKaiPageKubun		numeric(1,0)		-- 改ページ区分
	DECLARE @agvarUserId            varchar(8)          -- ﾕｰｻﾞID
	
    /* ************************************************* */
    /* ******** [L_受注予定出力ログ]の取得 ********* */
    /* ************************************************* */
    
	SELECT @agnumRirekiID=[履歴ID]
	FROM [L_受注予定出力ログ] WITH (NOLOCK)
	WHERE [処理ID] = @numShoriID

    /* ************************************************* */
    /* ******** [L_受注予定検索実行履歴]の取得 ********* */
    /* ************************************************* */
	
	SELECT @agnumKigyoCD=[企業CD]
	       , @agnumSabunRirekiID=[差分履歴ID]
	       , @agvarNouhinbiFrom=[納品日From]
			,@agnumOutputType=[出力区分]
			,@agnumKaiPageKubun=[改ページ区分]
		   , @agvarUserId=[検索実行ﾕｰｻﾞID]
	FROM [L_受注予定検索実行履歴] WITH (NOLOCK)
	WHERE [履歴ID] = @agnumRirekiID
	
    /* ************************************************* */
    /* ********[SVJ_受注予定確認履歴_差分]へ登録 ******* */
    /* ************************************************* */

	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO SVJ_受注予定確認履歴_差分( '
	SET @agstrQuery = @agstrQuery + '  [処理ID]'
	SET @agstrQuery = @agstrQuery + '  , [企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業名称]'
	SET @agstrQuery = @agstrQuery + '  , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '  , [店舗名称]'
	SET @agstrQuery = @agstrQuery + '  , [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '  , [営業所CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [業者食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [業者食材名称]'
	SET @agstrQuery = @agstrQuery + '  , [規格]'
	SET @agstrQuery = @agstrQuery + '  , [単価単位]'
	SET @agstrQuery = @agstrQuery + '  , [発注単位]'
	SET @agstrQuery = @agstrQuery + '  , [入数]'
	SET @agstrQuery = @agstrQuery + '  , [配送ﾊﾟﾀｰﾝCD]'
	SET @agstrQuery = @agstrQuery + '  , [配送ﾊﾟﾀｰﾝ名称]'
	SET @agstrQuery = @agstrQuery + '  , [納品日]'
	SET @agstrQuery = @agstrQuery + '  , [納品日From]'
	SET @agstrQuery = @agstrQuery + '  , [変更前数量]'
	SET @agstrQuery = @agstrQuery + '  , [変更後数量]'
	SET @agstrQuery = @agstrQuery + ') '
	SET @agstrQuery = @agstrQuery + 'SELECT '
	SET @agstrQuery = @agstrQuery + '	  ' + CONVERT(varchar,@numShoriID) + ' AS 処理ID '
	SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[企業CD] '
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
		SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[店舗CD] '
		SET @agstrQuery = @agstrQuery + '	, [M_店舗].[店舗名称] '
    End
	SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[仕入先CD] '
	SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[営業所CD] '
	SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[企業食材CD] '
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
		SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[配送ﾊﾟﾀｰﾝCD] '
    End
	
	SET @agstrQuery = @agstrQuery + '	, '''' AS 配送ﾊﾟﾀｰﾝ名称 '
	SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[納品日] '
	SET @agstrQuery = @agstrQuery + '	, ''' + @agvarNouhinbiFrom + ''' AS 納品日From '
	SET @agstrQuery = @agstrQuery + '	, SUM([SVJ_受注予定確認履歴_差分].[最新履歴数量]) '
	SET @agstrQuery = @agstrQuery + '	, SUM([SVJ_受注予定確認履歴_差分].[今回履歴数量]) '
	SET @agstrQuery = @agstrQuery + 'FROM '
	
	SET @agstrQuery = @agstrQuery + '  ( '
	SET @agstrQuery = @agstrQuery + '    SELECT '
	SET @agstrQuery = @agstrQuery + '        今回履歴.ID '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.企業CD '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.店舗CD '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.仕入先CD '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.営業所CD '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.企業食材CD '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '      , 今回履歴.納品日 '
	SET @agstrQuery = @agstrQuery + '      , ISNULL(最新履歴.数量 , 0) AS 最新履歴数量 '
	SET @agstrQuery = @agstrQuery + '      , ISNULL(今回履歴.数量 , 0) AS 今回履歴数量 '
	SET @agstrQuery = @agstrQuery + '    FROM ( '
	
	SET @agstrQuery = @agstrQuery + '        SELECT '
	SET @agstrQuery = @agstrQuery + '            今回履歴_TMP.ID '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.企業CD '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.店舗CD '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.仕入先CD '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.営業所CD '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.企業食材CD '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.納品日 '
	SET @agstrQuery = @agstrQuery + '          , 今回履歴_TMP.数量 '
	SET @agstrQuery = @agstrQuery + '        FROM L_受注予定スナップショット 今回履歴_TMP WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '        WHERE '
	SET @agstrQuery = @agstrQuery + '          今回履歴_TMP.履歴ID = ' + CONVERT(varchar,@agnumRirekiID)
	SET @agstrQuery = @agstrQuery + '      ) 今回履歴 '
	
	SET @agstrQuery = @agstrQuery + '    LEFT JOIN  ( '
	SET @agstrQuery = @agstrQuery + '        SELECT '
	SET @agstrQuery = @agstrQuery + '            最新履歴_TMP.ID '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.企業CD '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.店舗CD '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.仕入先CD '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.営業所CD '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.企業食材CD '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.納品日 '
	SET @agstrQuery = @agstrQuery + '          , 最新履歴_TMP.数量 '
	SET @agstrQuery = @agstrQuery + '        FROM L_受注予定スナップショット 最新履歴_TMP WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	     INNER JOIN L_受注予定検索実行履歴 最新履歴_検索条件 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	        ON 最新履歴_検索条件.履歴ID =  最新履歴_TMP.履歴ID '
	SET @agstrQuery = @agstrQuery + '	       AND 最新履歴_検索条件.検索実行ﾕｰｻﾞID =  ''' + @agvarUserId + ''''
	SET @agstrQuery = @agstrQuery + '	       AND 最新履歴_検索条件.削除ﾌﾗｸﾞ = 0 '
	SET @agstrQuery = @agstrQuery + '        WHERE '
	SET @agstrQuery = @agstrQuery + '          最新履歴_TMP.企業CD = ' + CONVERT(varchar,@agnumKigyoCD)
	SET @agstrQuery = @agstrQuery + '          AND 最新履歴_TMP.履歴ID <= ' + CONVERT(varchar,@agnumSabunRirekiID)
	SET @agstrQuery = @agstrQuery + '          AND NOT EXISTS ( '
	SET @agstrQuery = @agstrQuery + '            SELECT '
	SET @agstrQuery = @agstrQuery + '              * '
	SET @agstrQuery = @agstrQuery + '            FROM L_受注予定スナップショット WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	        INNER JOIN L_受注予定検索実行履歴 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	                ON L_受注予定検索実行履歴.履歴ID =  L_受注予定スナップショット.履歴ID '
	SET @agstrQuery = @agstrQuery + '            WHERE '
	SET @agstrQuery = @agstrQuery + '                  L_受注予定スナップショット.ID     = 最新履歴_TMP.ID '
	SET @agstrQuery = @agstrQuery + '              AND L_受注予定スナップショット.企業CD = 最新履歴_TMP.企業CD '
	SET @agstrQuery = @agstrQuery + '              AND L_受注予定スナップショット.店舗CD = 最新履歴_TMP.店舗CD '
	SET @agstrQuery = @agstrQuery + '              AND L_受注予定スナップショット.企業食材CD = 最新履歴_TMP.企業食材CD '
	SET @agstrQuery = @agstrQuery + '              AND L_受注予定スナップショット.配送ﾊﾟﾀｰﾝCD = 最新履歴_TMP.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '              AND L_受注予定スナップショット.納品日 = 最新履歴_TMP.納品日 '
	SET @agstrQuery = @agstrQuery + '	           AND L_受注予定検索実行履歴.検索実行ﾕｰｻﾞID = 最新履歴_検索条件.検索実行ﾕｰｻﾞID '
	SET @agstrQuery = @agstrQuery + '	           AND L_受注予定検索実行履歴.削除フラグ = 最新履歴_検索条件.削除フラグ '
	SET @agstrQuery = @agstrQuery + '      		   AND L_受注予定スナップショット.履歴ID > 最新履歴_TMP.履歴ID '
	SET @agstrQuery = @agstrQuery + '              AND L_受注予定スナップショット.履歴ID <= ' + CONVERT(varchar,@agnumSabunRirekiID)
	SET @agstrQuery = @agstrQuery + '          ) '
	SET @agstrQuery = @agstrQuery + '      ) 最新履歴 '
	
	
	SET @agstrQuery = @agstrQuery + '      ON 最新履歴.ID     = 今回履歴.ID '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.企業CD = 今回履歴.企業CD '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.店舗CD = 今回履歴.店舗CD '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.仕入先CD = 今回履歴.仕入先CD '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.営業所CD = 今回履歴.営業所CD '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.企業食材CD = 今回履歴.企業食材CD '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.配送ﾊﾟﾀｰﾝCD = 今回履歴.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '     AND 最新履歴.納品日 = 今回履歴.納品日 '
	
	SET @agstrQuery = @agstrQuery + '  ) SVJ_受注予定確認履歴_差分 '
	
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_企業] WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '    ON [M_企業].[企業CD] = [SVJ_受注予定確認履歴_差分].[企業CD] '
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_店舗] WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '    ON [M_店舗].[企業CD] = [SVJ_受注予定確認履歴_差分].[企業CD] '
	SET @agstrQuery = @agstrQuery + '    AND [M_店舗].[店舗CD] = [SVJ_受注予定確認履歴_差分].[店舗CD] '
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_配送ﾊﾟﾀｰﾝ] WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '    ON [M_配送ﾊﾟﾀｰﾝ].[企業CD] = [SVJ_受注予定確認履歴_差分].[企業CD] '
	SET @agstrQuery = @agstrQuery + '    AND [M_配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD] = [SVJ_受注予定確認履歴_差分].[配送ﾊﾟﾀｰﾝCD] '	
	
	SET @agstrQuery = @agstrQuery + '  WHERE [SVJ_受注予定確認履歴_差分].[最新履歴数量] <> [SVJ_受注予定確認履歴_差分].[今回履歴数量] '

	SET @agstrQuery = @agstrQuery + ' GROUP BY '
	SET @agstrQuery = @agstrQuery + '    [SVJ_受注予定確認履歴_差分].[企業CD] '
	SET @agstrQuery = @agstrQuery + '  , [M_企業].[企業略称] '
    IF @agnumOutputType <> 1
	BEGIN
        --出力区分が[店舗単位]の場合
		SET @agstrQuery = @agstrQuery + '  , [SVJ_受注予定確認履歴_差分].[店舗CD] '
		SET @agstrQuery = @agstrQuery + '  , [M_店舗].[店舗名称] '
	END
	SET @agstrQuery = @agstrQuery + '  , [SVJ_受注予定確認履歴_差分].[仕入先CD] '
	SET @agstrQuery = @agstrQuery + '  , [SVJ_受注予定確認履歴_差分].[営業所CD] ' 
	SET @agstrQuery = @agstrQuery + '  , [SVJ_受注予定確認履歴_差分].[企業食材CD] '
	IF @agnumKaiPageKubun = 2
	--配送ごとに改ページする場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '  , [SVJ_受注予定確認履歴_差分].[配送ﾊﾟﾀｰﾝCD] '
	END	
	SET @agstrQuery = @agstrQuery + '	, [SVJ_受注予定確認履歴_差分].[納品日] '

	-- SQL実行
	EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_SVJ_受注予定確認履歴_差分_登録'
	IF @@error <> 0 GOTO ErrorProc

	Return 0

/* エラー時処理 */
ErrorProc:
	RETURN @@error

END

GO


