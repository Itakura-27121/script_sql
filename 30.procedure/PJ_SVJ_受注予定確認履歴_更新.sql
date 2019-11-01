if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_SVJ_受注予定確認履歴_更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_SVJ_受注予定確認履歴_更新]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE [dbo].[PJ_SVJ_受注予定確認履歴_更新]
	 @numShoriID numeric(32,0)						/* 処理ID */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PJ_SVJ_受注予定確認履歴_更新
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
	DECLARE @agvarNouhinbiTo		varchar(10)			-- 納品日To
	DECLARE @agnumOutputType		numeric(1,0)		-- 出力区分
	DECLARE @agnumKaiPageKubun		numeric(1,0)		-- 改ページ区分
	DECLARE @agvarUserId            varchar(8)          -- ﾕｰｻﾞID
	/* L_受注予定スナップショット */
	DECLARE @agvarCreateDate 		varchar(10)			-- 作成日時	
	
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
	       , @agnumOutputType=[出力区分]
		   , @agnumKaiPageKubun=[改ページ区分]
		   , @agvarUserId=[検索実行ﾕｰｻﾞID]
	FROM [L_受注予定検索実行履歴] WITH (NOLOCK)
	WHERE [履歴ID] = @agnumRirekiID

	--納品日Toを納品日Fromより算出する(納品日Toは納品日Fromから当日含めて1週間後)
	SET @agvarNouhinbiTo=CONVERT(varchar,DATEADD(day, 6, @agvarNouhinbiFrom),111)
	
    /* ******************************************* */
    /* *******[SVJ_受注予定確認履歴]の更新 ******* */
    /* ******************************************* */

	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'UPDATE SVJ_受注予定確認履歴 '
	SET @agstrQuery = @agstrQuery + 'SET '
	SET @agstrQuery = @agstrQuery + '数量1 = SVJ_受注予定確認履歴.数量1 - 差分用最新履歴.数量1 '
	SET @agstrQuery = @agstrQuery + ',数量2 = SVJ_受注予定確認履歴.数量2 - 差分用最新履歴.数量2 '
	SET @agstrQuery = @agstrQuery + ',数量3 = SVJ_受注予定確認履歴.数量3 - 差分用最新履歴.数量3 '
	SET @agstrQuery = @agstrQuery + ',数量4 = SVJ_受注予定確認履歴.数量4 - 差分用最新履歴.数量4 '
	SET @agstrQuery = @agstrQuery + ',数量5 = SVJ_受注予定確認履歴.数量5 - 差分用最新履歴.数量5 '
	SET @agstrQuery = @agstrQuery + ',数量6 = SVJ_受注予定確認履歴.数量6 - 差分用最新履歴.数量6 '
	SET @agstrQuery = @agstrQuery + ',数量7 = SVJ_受注予定確認履歴.数量7 - 差分用最新履歴.数量7 '
	
	SET @agstrQuery = @agstrQuery + ',前回数量計 = CASE WHEN '
	SET @agstrQuery = @agstrQuery + 'SVJ_受注予定確認履歴.数量1 - 差分用最新履歴.数量1 '
	SET @agstrQuery = @agstrQuery + '+ SVJ_受注予定確認履歴.数量2 - 差分用最新履歴.数量2 '
	SET @agstrQuery = @agstrQuery + '+ SVJ_受注予定確認履歴.数量3 - 差分用最新履歴.数量3 '
	SET @agstrQuery = @agstrQuery + '+ SVJ_受注予定確認履歴.数量4 - 差分用最新履歴.数量4 '
	SET @agstrQuery = @agstrQuery + '+ SVJ_受注予定確認履歴.数量5 - 差分用最新履歴.数量5 '
	SET @agstrQuery = @agstrQuery + '+ SVJ_受注予定確認履歴.数量6 - 差分用最新履歴.数量6 '
	SET @agstrQuery = @agstrQuery + '+ SVJ_受注予定確認履歴.数量7 - 差分用最新履歴.数量7 '
	SET @agstrQuery = @agstrQuery + '<> 0 '

	SET @agstrQuery = @agstrQuery + 'THEN 差分用最新履歴.前回数量計 '
	SET @agstrQuery = @agstrQuery + 'ELSE 0 END '
	SET @agstrQuery = @agstrQuery + ' FROM SVJ_受注予定確認履歴 '
	SET @agstrQuery = @agstrQuery + ' INNER JOIN '
	
	/* 取得した数量1～数量7の合計 */
	SET @agstrQuery = @agstrQuery + '   ( '	
	SET @agstrQuery = @agstrQuery + '    SELECT '
	SET @agstrQuery = @agstrQuery + '      差分用最新履歴_前回数量計.企業CD '
	IF @agnumOutputType = 2	
	--出力区分が[店舗単位]の場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.店舗CD '
	END
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.企業食材CD '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量1 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量2 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量3 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量4 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量5 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量6 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量7 '
	SET @agstrQuery = @agstrQuery + '          , 差分用最新履歴_前回数量計.数量1 '
	SET @agstrQuery = @agstrQuery + '		   + 差分用最新履歴_前回数量計.数量2 '
	SET @agstrQuery = @agstrQuery + '		    + 差分用最新履歴_前回数量計.数量3 '
	SET @agstrQuery = @agstrQuery + '			 + 差分用最新履歴_前回数量計.数量4 '
	SET @agstrQuery = @agstrQuery + '			  + 差分用最新履歴_前回数量計.数量5 '
	SET @agstrQuery = @agstrQuery + '			   + 差分用最新履歴_前回数量計.数量6 '
	SET @agstrQuery = @agstrQuery + '			    + 差分用最新履歴_前回数量計.数量7 AS 前回数量計 '
	SET @agstrQuery = @agstrQuery + '    FROM '

	/* 数量1～数量7の取得 */
	SET @agstrQuery = @agstrQuery + '	( SELECT '
	SET @agstrQuery = @agstrQuery + '	  最新履歴.企業CD '

	IF @agnumOutputType = 2
	--出力区分が[店舗単位]の場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '	  , 最新履歴.店舗CD '
	END

	SET @agstrQuery = @agstrQuery + '	  , 最新履歴.企業食材CD '

	IF @agnumKaiPageKubun = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + '	, -999 AS 配送ﾊﾟﾀｰﾝCD '
	END
	Else
	BEGIN
		SET @agstrQuery = @agstrQuery + '	, 最新履歴.配送ﾊﾟﾀｰﾝCD '
    End


	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,0,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量1'
	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,1,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量2 '
	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,2,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量3 '
	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,3,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量4 '
	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,4,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量5 '
	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,5,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量6 '
	SET @agstrQuery = @agstrQuery + '	  , SUM(CASE '
	SET @agstrQuery = @agstrQuery + '	      WHEN 最新履歴.納品日 = CONVERT(varchar,DATEADD(d,6,''' + @agvarNouhinbiFrom + '''),111) '
	SET @agstrQuery = @agstrQuery + '	      THEN 最新履歴.数量 '
	SET @agstrQuery = @agstrQuery + '	      ELSE 0 '
	SET @agstrQuery = @agstrQuery + '	      END) AS 数量7 '
	SET @agstrQuery = @agstrQuery + '	FROM L_受注予定スナップショット 最新履歴 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	INNER JOIN L_受注予定検索実行履歴 最新履歴_検索条件 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	        ON 最新履歴_検索条件.履歴ID =  最新履歴.履歴ID '
	SET @agstrQuery = @agstrQuery + '	       AND 最新履歴_検索条件.検索実行ﾕｰｻﾞID =  ''' + @agvarUserId + ''''
	SET @agstrQuery = @agstrQuery + '	       AND 最新履歴_検索条件.削除ﾌﾗｸﾞ = 0 '
	SET @agstrQuery = @agstrQuery + '	WHERE '
	SET @agstrQuery = @agstrQuery + '	  最新履歴.納品日 BETWEEN ''' + @agvarNouhinbiFrom + ''' AND ''' + @agvarNouhinbiTo + ''''
	SET @agstrQuery = @agstrQuery + '	  AND 最新履歴.企業CD = ' + CONVERT(varchar,@agnumKigyoCD)
	--履歴に関しては差分履歴ID分の履歴までを含む過去履歴を持ってくる
	SET @agstrQuery = @agstrQuery + '	  AND 最新履歴.履歴ID <= ' + CONVERT(varchar,@agnumSabunRirekiID)
	--さらにその中で納品日,企業食材ごとにおける最新の履歴に絞り込む
	SET @agstrQuery = @agstrQuery + '	  AND NOT EXISTS ( '
	SET @agstrQuery = @agstrQuery + '	    SELECT '
	SET @agstrQuery = @agstrQuery + '	      * '
	SET @agstrQuery = @agstrQuery + '	    FROM L_受注予定スナップショット WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	    INNER JOIN L_受注予定検索実行履歴 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '	            ON L_受注予定検索実行履歴.履歴ID =  L_受注予定スナップショット.履歴ID '
	SET @agstrQuery = @agstrQuery + '	    WHERE '
	SET @agstrQuery = @agstrQuery + '	          L_受注予定スナップショット.企業CD = 最新履歴.企業CD '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定スナップショット.店舗CD = 最新履歴.店舗CD '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定スナップショット.配送ﾊﾟﾀｰﾝCD = 最新履歴.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定スナップショット.納品日 = 最新履歴.納品日 '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定スナップショット.企業食材CD = 最新履歴.企業食材CD '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定検索実行履歴.検索実行ﾕｰｻﾞID = 最新履歴_検索条件.検索実行ﾕｰｻﾞID '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定検索実行履歴.削除フラグ = 最新履歴_検索条件.削除フラグ '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定スナップショット.履歴ID > 最新履歴.履歴ID '
	SET @agstrQuery = @agstrQuery + '	      AND L_受注予定スナップショット.履歴ID <= ' + CONVERT(varchar,@agnumSabunRirekiID)
	SET @agstrQuery = @agstrQuery + '	  ) '
	SET @agstrQuery = @agstrQuery + '	GROUP BY   最新履歴.企業CD '

	IF @agnumOutputType = 2	
	--出力区分が[店舗単位]の場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '	, 最新履歴.店舗CD '
	END

	SET @agstrQuery = @agstrQuery + '	, 最新履歴.企業食材CD '
	SET @agstrQuery = @agstrQuery + '	, 最新履歴.配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '      ) 差分用最新履歴_前回数量計 '

	SET @agstrQuery = @agstrQuery + '	) 差分用最新履歴 '
	SET @agstrQuery = @agstrQuery + '   ON SVJ_受注予定確認履歴.企業CD = 差分用最新履歴.企業CD '

	IF @agnumOutputType = 2
	--出力区分が[店舗単位]の場合
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND SVJ_受注予定確認履歴.店舗CD = 差分用最新履歴.店舗CD '
	END

	SET @agstrQuery = @agstrQuery + '  AND SVJ_受注予定確認履歴.企業食材CD = 差分用最新履歴.企業食材CD '
	SET @agstrQuery = @agstrQuery + '  AND SVJ_受注予定確認履歴.配送ﾊﾟﾀｰﾝCD = 差分用最新履歴.配送ﾊﾟﾀｰﾝCD '
	
	SET @agstrQuery = @agstrQuery + 'WHERE 処理ID = ' + CONVERT(varchar,@numShoriID)

	-- SQL実行
	EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_SVJ_受注予定確認履歴_更新'
	IF @@error <> 0 GOTO ErrorProc

	Return 0

/* エラー時処理 */
ErrorProc:
	RETURN @@error

END

GO


