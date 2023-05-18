if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_L_受注予定スナップショット_登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_L_受注予定スナップショット_登録]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE [dbo].[PJ_L_受注予定スナップショット_登録]
	 @numShoriID numeric(32,0)						/* 処理ID */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PJ_L_受注予定スナップショット_登録
 *	機能概要	: 受注予定確認履歴プレビュー用の登録プロシージャ
 *	引数		: numRirekiID						: 履歴ID
		        : numShiiresakiCD                   : 検索実行ﾕｰｻﾞ仕入先CD
		        : numEigyoCD                   		: 検索実行ﾕｰｻ営業所CD
		        : numUserID                   		: 検索実行ﾕｰｻﾞID
		        : varNouhinbiFrom                   : 納品日From
		        : numKigyoCD                   		: 企業CD
		        : numDisplayCriteria                : 表示条件
		        : numOutputKubun                   	: 出力区分
		        : numDisplayUnit                   	: 表示単位
		        : numSabunOutput                   	: 差分出力
		        : numShokuzaiCDKubun                : 食材コード区分
		        : numShokuzaiCDFrom                 : 食材コードFrom
		        : numShokuzaiCDTo                   : 食材コードTo
		        : varShokuzaiCDName                 : 食材名称
		        : numHaisouRouteGroup               : 配送ルートグループ
		        : numHaisouRoute                   	: 配送ルート
		        : numShiwakeGroup                   : 仕分グループ
		        : numHaisouPattern                  : 配送パターン
		        : numKaiPageKubun                   : 改ページ区分
 *	戻値		: 0(成功) or ｴﾗｰｺｰﾄﾞ
 *	備考		: 
 *	更新履歴	: Rev 16.9.27 新規作成 by 力久.
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)		-- SQL文
	DECLARE @agstrNouhinbiTo		varchar(10)			-- 納品日To
	
	/* 検索条件 */
	DECLARE @agnumRirekiID 			numeric(32,0)		-- 履歴ID
	DECLARE @agnumShiiresakiCD 		numeric(8,0) 		-- 検索実行ﾕｰｻﾞ仕入先CD
	DECLARE @agnumEigyoCD 			numeric(8,0)		-- 検索実行ﾕｰｻ営業所CD
	DECLARE @agnumUserID 			varchar(8)			-- 検索実行ﾕｰｻﾞID
	DECLARE @agvarNouhinbiFrom 		varchar(10)			-- 納品日From
	DECLARE @agnumKigyoCD 			numeric(8,0)		-- 企業CD
	DECLARE @agnumDisplayCriteria 	numeric(1,0)		-- 表示条件
	DECLARE @agnumOutputKubun 		numeric(1,0)		-- 出力区分
	DECLARE @agnumDisplayUnit 		numeric(1,0)		-- 表示単位
	DECLARE @agnumSabunOutput 		numeric(1,0)		-- 差分出力
	DECLARE @agnumShokuzaiCDKubun 	numeric(1,0)		-- 食材コード区分
	DECLARE @agvarShokuzaiCDFrom 	varchar(13)			-- 食材コードFrom
	DECLARE @agvarShokuzaiCDTo 		varchar(13)			-- 食材コードTo
	DECLARE @agvarShokuzaiCDName 	varchar(50)			-- 食材名称
	DECLARE @agnumHaisouRouteGroup 	numeric(4,0)		-- 配送ルートグループ
	DECLARE @agnumHaisouRoute 		numeric(4,0)		-- 配送ルート
	DECLARE @agnumShiwakeGroup 		numeric(4,0)		-- 仕分グループ
	DECLARE @agnumHaisouPattern 	numeric(4,0)		-- 配送パターン
	
    /* ************************************************* */
    /* ******** [L_受注予定出力ログ]の取得 ********* */
    /* ************************************************* */
    
	SELECT @agnumRirekiID=[履歴ID]
	FROM [L_受注予定出力ログ] WITH(NOLOCK)
	WHERE [処理ID] = @numShoriID
	
    /* ************************************************* */
    /* ******** [L_受注予定検索実行履歴]の取得 ********* */
    /* ************************************************* */
	
	SELECT @agnumShiiresakiCD=[検索実行ﾕｰｻﾞ仕入先CD]
		  ,@agnumEigyoCD=[検索実行ﾕｰｻﾞ営業所CD]
		  ,@agnumUserID=[検索実行ﾕｰｻﾞID]
		  ,@agvarNouhinbiFrom=[納品日From]
		  ,@agnumKigyoCD=[企業CD]
		  ,@agnumDisplayCriteria=[表示条件]
		  ,@agnumOutputKubun=[出力区分]
		  ,@agnumDisplayUnit=[表示単位]
		  ,@agnumSabunOutput=[差分出力]
		  ,@agnumShokuzaiCDKubun=[食材コード区分]
		  ,@agvarShokuzaiCDFrom=[食材コードFrom]
		  ,@agvarShokuzaiCDTo=[食材コードTo]
		  ,@agvarShokuzaiCDName=[食材名称]
		  ,@agnumHaisouRouteGroup=[配送ルートグループ]
		  ,@agnumHaisouRoute=[配送ルート]
		  ,@agnumShiwakeGroup=[仕分グループ]
		  ,@agnumHaisouPattern=[配送パターン]
	FROM [L_受注予定検索実行履歴] WITH(NOLOCK)
	WHERE [履歴ID] = @agnumRirekiID

	SET @agstrNouhinbiTo=CONVERT(varchar,DATEADD(day, 6, @agvarNouhinbiFrom),111)
	
	
	
    /* ************************************************* */
    /* *******[L_受注予定スナップショット]へ登録 ******* */
    /* ************************************************* */
	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [L_受注予定スナップショット] ( '
	SET @agstrQuery = @agstrQuery + '  [履歴ID] '
	SET @agstrQuery = @agstrQuery + '  , [ID] '
	SET @agstrQuery = @agstrQuery + '  , [企業CD] '
	SET @agstrQuery = @agstrQuery + '  , [店舗CD] '
	SET @agstrQuery = @agstrQuery + '  , [仕入先CD] '
	SET @agstrQuery = @agstrQuery + '  , [営業所CD] '
	SET @agstrQuery = @agstrQuery + '  , [納品日] '
	SET @agstrQuery = @agstrQuery + '  , [企業食材CD] '
	SET @agstrQuery = @agstrQuery + '  , [配送ﾊﾟﾀｰﾝCD] '
	SET @agstrQuery = @agstrQuery + '  , [数量] '
	SET @agstrQuery = @agstrQuery + ') '

    /* *******[H_発注F] ******* */
	SET @agstrQuery = @agstrQuery + 'SELECT '
	SET @agstrQuery = @agstrQuery + '	' + CONVERT(varchar,@agnumRirekiID) + ' AS [履歴ID] '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.ID '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.企業CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.店舗CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.仕入先CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.営業所CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.納品日 '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.企業食材CD '
	SET @agstrQuery = @agstrQuery + '  , ISNULL(H_発注F.配送ﾊﾟﾀｰﾝCD,0) AS 配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '  , H_発注F.発注数量 '
	SET @agstrQuery = @agstrQuery + 'FROM H_発注F WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '  INNER JOIN M_業者企業食材 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '    ON M_業者企業食材.企業CD = H_発注F.企業CD '
	SET @agstrQuery = @agstrQuery + '    AND M_業者企業食材.業者CD = H_発注F.仕入先CD '
	SET @agstrQuery = @agstrQuery + '    AND M_業者企業食材.企業食材CD = H_発注F.企業食材CD '
	SET @agstrQuery = @agstrQuery + 'WHERE '
	SET @agstrQuery = @agstrQuery + '  H_発注F.納品日 BETWEEN ''' + @agvarNouhinbiFrom +  ''' AND ''' + @agstrNouhinbiTo +  ''''
	SET @agstrQuery = @agstrQuery + '  AND H_発注F.企業CD = ' + CONVERT(varchar,@agnumKigyoCD)
	SET @agstrQuery = @agstrQuery + '  AND H_発注F.仕入先CD = ' + CONVERT(varchar,@agnumShiiresakiCD)

	IF @agnumEigyoCD <> 9999 /* 検索条件:「全ての営業所」以外を選択 */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND H_発注F.営業所CD = ' + CONVERT(varchar,@agnumEigyoCD)
	END

	If @agnumHaisouPattern <> -999 /* 検索条件:配送パターン */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND H_発注F.配送ﾊﾟﾀｰﾝCD = ' + CONVERT(varchar,@agnumHaisouPattern)
	End

	
	If @agnumHaisouRouteGroup <> 0 Or @agnumHaisouRoute <> 0 /* 検索条件:配送ルートグループ */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND EXISTS ( '
		SET @agstrQuery = @agstrQuery + '    SELECT '
		SET @agstrQuery = @agstrQuery + '      * '
		SET @agstrQuery = @agstrQuery + '    FROM M_配送ﾙｰﾄ設定 WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '      INNER JOIN M_配送ﾙｰﾄﾊﾟﾀｰﾝ WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '        ON M_配送ﾙｰﾄ設定.仕入先CD = M_配送ﾙｰﾄﾊﾟﾀｰﾝ.仕入先CD '
		SET @agstrQuery = @agstrQuery + '        AND M_配送ﾙｰﾄ設定.営業所CD = M_配送ﾙｰﾄﾊﾟﾀｰﾝ.営業所CD '
		SET @agstrQuery = @agstrQuery + '        AND M_配送ﾙｰﾄ設定.配送ﾙｰﾄCD = M_配送ﾙｰﾄﾊﾟﾀｰﾝ.配送ﾙｰﾄCD '
		SET @agstrQuery = @agstrQuery + '    WHERE '
		SET @agstrQuery = @agstrQuery + '      M_配送ﾙｰﾄ設定.仕入先CD = ' + CONVERT(varchar,@agnumShiiresakiCD)

		IF @agnumEigyoCD <> 9999 /* 検索条件:「全ての営業所」以外を選択 */
		BEGIN
			SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄ設定.営業所CD = ' + CONVERT(varchar,@agnumEigyoCD)
		END

		If @agnumHaisouRouteGroup <> 0 /* 配送ﾙｰﾄｸﾞﾙｰﾌﾟ設定時 */
		BEGIN
			SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄ設定.配送ﾙｰﾄｸﾞﾙｰﾌﾟCD = ' + CONVERT(varchar,@agnumHaisouRouteGroup)
		End

		If @agnumHaisouRoute <> 0 /* 配送ﾙｰﾄ設定時 */
		BEGIN
			SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄ設定.配送ﾙｰﾄCD = ' + CONVERT(varchar,@agnumHaisouRoute)
		End

		SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄﾊﾟﾀｰﾝ.企業CD = H_発注F.企業CD '
		SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄﾊﾟﾀｰﾝ.店舗CD = H_発注F.店舗CD '
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	
	If @agnumShiwakeGroup <> 0 /* 検索条件:仕分グループ */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND EXISTS ( '
		SET @agstrQuery = @agstrQuery + '    SELECT '
		SET @agstrQuery = @agstrQuery + '      * '
		SET @agstrQuery = @agstrQuery + '    FROM M_仕分ｸﾞﾙｰﾌﾟ設定 WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '    WHERE '
		SET @agstrQuery = @agstrQuery + '      M_仕分ｸﾞﾙｰﾌﾟ設定.仕入先CD = H_発注F.仕入先CD '
		SET @agstrQuery = @agstrQuery + '      AND M_仕分ｸﾞﾙｰﾌﾟ設定.営業所CD = H_発注F.営業所CD ' /*※仕分ｸﾞﾙｰﾌﾟｺｰﾄﾞからどうするのか*/
		SET @agstrQuery = @agstrQuery + '      AND M_仕分ｸﾞﾙｰﾌﾟ設定.仕分ｸﾞﾙｰﾌﾟCD = ' + CONVERT(varchar,@agnumShiwakeGroup)
		SET @agstrQuery = @agstrQuery + '      AND M_仕分ｸﾞﾙｰﾌﾟ設定.食材CD = M_業者企業食材.業者食材CD '
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	
	If @agnumShokuzaiCDKubun = 1 /* 検索条件:業者食材[値指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD = ''' + @agvarShokuzaiCDFrom +  ''''
	End
	
	If @agnumShokuzaiCDKubun = 2 /* 検索条件:業者食材[複数指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD IN ( '
		SET @agstrQuery = @agstrQuery + '    SELECT '
		SET @agstrQuery = @agstrQuery + '      入力コード '
		SET @agstrQuery = @agstrQuery + '    FROM L_受注予定検索実行履歴_検索条件_入力コード '
		SET @agstrQuery = @agstrQuery + '    WHERE '
		SET @agstrQuery = @agstrQuery + '      履歴ID = ' + CONVERT(varchar,@agnumRirekiID)
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	
	If @agnumShokuzaiCDKubun = 3 /* 検索条件:業者食材[前方一致] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD LIKE ''' + @agvarShokuzaiCDFrom + '%' + ''''
	End
	
	If @agnumShokuzaiCDKubun = 4 And @agvarShokuzaiCDFrom <> '' /* 検索条件:業者食材From[範囲指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND ''' + @agvarShokuzaiCDFrom +  ''' <= M_業者企業食材.業者食材CD'
	End
	
	If @agnumShokuzaiCDKubun = 4 And @agvarShokuzaiCDTo <> '' /* 検索条件:業者食材To[範囲指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD <= ''' + @agvarShokuzaiCDTo +  ''''
	End
	
	If @agvarShokuzaiCDName <> '' /* 検索条件:業者食材名称 */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND ( '
		SET @agstrQuery = @agstrQuery + '    M_業者企業食材.業者食材名称 LIKE  ''' + '%' + @agvarShokuzaiCDName + '%' + ''''
		SET @agstrQuery = @agstrQuery + '    OR M_業者企業食材.業者食材ｶﾅ名称 LIKE ''' + '%' + @agvarShokuzaiCDName + '%' + ''''
		SET @agstrQuery = @agstrQuery + '  ) '
	End	
	
	SET @agstrQuery = @agstrQuery + ' UNION '	
	
    /* *******[H_発注予定F] ******* */
	SET @agstrQuery = @agstrQuery + 'SELECT '
	SET @agstrQuery = @agstrQuery + '	' + CONVERT(varchar,@agnumRirekiID) + ' AS [履歴ID] '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.ID '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.企業CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.店舗CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.仕入先CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.営業所CD '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.納品日 '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.企業食材CD '
	SET @agstrQuery = @agstrQuery + '  , ISNULL(H_発注予定F.配送ﾊﾟﾀｰﾝCD,0) AS 配送ﾊﾟﾀｰﾝCD '
	SET @agstrQuery = @agstrQuery + '  , H_発注予定F.発注予定数量 '
	SET @agstrQuery = @agstrQuery + 'FROM '
	SET @agstrQuery = @agstrQuery + '  H_発注予定F WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '  INNER JOIN M_業者企業食材 WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '    ON M_業者企業食材.企業CD = H_発注予定F.企業CD '
	SET @agstrQuery = @agstrQuery + '    AND M_業者企業食材.業者CD = H_発注予定F.仕入先CD '
	SET @agstrQuery = @agstrQuery + '    AND M_業者企業食材.企業食材CD = H_発注予定F.企業食材CD '
	SET @agstrQuery = @agstrQuery + 'WHERE '
	SET @agstrQuery = @agstrQuery + '  H_発注予定F.納品日 BETWEEN ''' + @agvarNouhinbiFrom +  ''' AND ''' + @agstrNouhinbiTo +  ''''
	SET @agstrQuery = @agstrQuery + '  AND H_発注予定F.企業CD = ' + CONVERT(varchar,@agnumKigyoCD)
	SET @agstrQuery = @agstrQuery + '  AND H_発注予定F.仕入先CD = ' + CONVERT(varchar,@agnumShiiresakiCD)

	IF @agnumEigyoCD <> 9999 /* 検索条件:「全ての営業所」以外を選択 */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND H_発注予定F.営業所CD = ' + CONVERT(varchar,@agnumEigyoCD)
	END
	
	If @agnumHaisouPattern <> -999 /* 検索条件:配送パターン */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND H_発注予定F.配送ﾊﾟﾀｰﾝCD = ' + CONVERT(varchar,@agnumHaisouPattern)
	End
	
	If @agnumHaisouRouteGroup <> 0 Or @agnumHaisouRoute <> 0 /* 検索条件:配送ルートグループ */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND EXISTS ( '
		SET @agstrQuery = @agstrQuery + '    SELECT '
		SET @agstrQuery = @agstrQuery + '      * '
		SET @agstrQuery = @agstrQuery + '    FROM '
		SET @agstrQuery = @agstrQuery + '      M_配送ﾙｰﾄ設定 WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '      INNER JOIN M_配送ﾙｰﾄﾊﾟﾀｰﾝ WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '        ON M_配送ﾙｰﾄ設定.仕入先CD = M_配送ﾙｰﾄﾊﾟﾀｰﾝ.仕入先CD '
		SET @agstrQuery = @agstrQuery + '        AND M_配送ﾙｰﾄ設定.営業所CD = M_配送ﾙｰﾄﾊﾟﾀｰﾝ.営業所CD '
		SET @agstrQuery = @agstrQuery + '        AND M_配送ﾙｰﾄ設定.配送ﾙｰﾄCD = M_配送ﾙｰﾄﾊﾟﾀｰﾝ.配送ﾙｰﾄCD '
		SET @agstrQuery = @agstrQuery + '    WHERE '
		SET @agstrQuery = @agstrQuery + '      M_配送ﾙｰﾄ設定.仕入先CD = ' + CONVERT(varchar,@agnumShiiresakiCD)

		IF @agnumEigyoCD <> 9999 /* 検索条件:「全ての営業所」以外を選択 */
		BEGIN
			SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄ設定.営業所CD = ' + CONVERT(varchar,@agnumEigyoCD)
		END

		If @agnumHaisouRouteGroup <> 0 /* 配送ﾙｰﾄｸﾞﾙｰﾌﾟ設定時 */
		BEGIN
			SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄ設定.配送ﾙｰﾄｸﾞﾙｰﾌﾟCD = ' + CONVERT(varchar,@agnumHaisouRouteGroup)
		End

		If @agnumHaisouRoute <> 0 /* 配送ﾙｰﾄ設定時 */
		BEGIN
			SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄ設定.配送ﾙｰﾄCD = ' + CONVERT(varchar,@agnumHaisouRoute)
		End

		SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄﾊﾟﾀｰﾝ.企業CD = H_発注予定F.企業CD '
		SET @agstrQuery = @agstrQuery + '      AND M_配送ﾙｰﾄﾊﾟﾀｰﾝ.店舗CD = H_発注予定F.店舗CD '
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	
	If @agnumShiwakeGroup <> 0 /* 検索条件:仕分グループ */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND EXISTS ( '
		SET @agstrQuery = @agstrQuery + '    SELECT '
		SET @agstrQuery = @agstrQuery + '      * '
		SET @agstrQuery = @agstrQuery + '    FROM '
		SET @agstrQuery = @agstrQuery + '      M_仕分ｸﾞﾙｰﾌﾟ設定 WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '    WHERE '
		SET @agstrQuery = @agstrQuery + '      M_仕分ｸﾞﾙｰﾌﾟ設定.仕入先CD = H_発注予定F.仕入先CD '
		SET @agstrQuery = @agstrQuery + '      AND M_仕分ｸﾞﾙｰﾌﾟ設定.営業所CD = H_発注予定F.営業所CD ' /*※仕分ｸﾞﾙｰﾌﾟｺｰﾄﾞからどうするのか*/
		SET @agstrQuery = @agstrQuery + '      AND M_仕分ｸﾞﾙｰﾌﾟ設定.仕分ｸﾞﾙｰﾌﾟCD = ' + CONVERT(varchar,@agnumShiwakeGroup)
		SET @agstrQuery = @agstrQuery + '      AND M_仕分ｸﾞﾙｰﾌﾟ設定.食材CD = M_業者企業食材.業者食材CD '
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	If @agnumShokuzaiCDKubun = 1 /* 検索条件:業者食材[値指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD = ''' + @agvarShokuzaiCDFrom +  ''''
	End
	
	If @agnumShokuzaiCDKubun = 2 /* 検索条件:業者食材[複数指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD IN ( '
		SET @agstrQuery = @agstrQuery + '    SELECT '
		SET @agstrQuery = @agstrQuery + '      入力コード '
		SET @agstrQuery = @agstrQuery + '    FROM '
		SET @agstrQuery = @agstrQuery + '      L_受注予定検索実行履歴_検索条件_入力コード '
		SET @agstrQuery = @agstrQuery + '    WHERE '
		SET @agstrQuery = @agstrQuery + '      履歴ID = ' + CONVERT(varchar,@agnumRirekiID)
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	
	If @agnumShokuzaiCDKubun = 3 /* 検索条件:業者食材[前方一致] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD LIKE ''' + @agvarShokuzaiCDFrom + '%' + ''''
	End
	
	If @agnumShokuzaiCDKubun = 4 And @agvarShokuzaiCDFrom <> '' /* 検索条件:業者食材From[範囲指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND ''' + @agvarShokuzaiCDFrom +  ''' <= M_業者企業食材.業者食材CD'
	End
	
	If @agnumShokuzaiCDKubun = 4 And @agvarShokuzaiCDTo <> '' /* 検索条件:業者食材To[範囲指定] */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND M_業者企業食材.業者食材CD <= ''' + @agvarShokuzaiCDTo +  ''''
	End
	
	If @agvarShokuzaiCDName <> '' /* 検索条件:業者食材名称 */
	BEGIN
		SET @agstrQuery = @agstrQuery + '  AND ( '
		SET @agstrQuery = @agstrQuery + '    M_業者企業食材.業者食材名称 LIKE ''' + '%' + @agvarShokuzaiCDName + '%' + ''''
		SET @agstrQuery = @agstrQuery + '    OR M_業者企業食材.業者食材ｶﾅ名称 LIKE ''' + '%' + @agvarShokuzaiCDName + '%' + ''''
		SET @agstrQuery = @agstrQuery + '  ) '
	End
	
	-- SQL実行
	EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_L_受注予定スナップショット_登録'
	IF @@error <> 0 GOTO ErrorProc

	Return 0

/* エラー時処理 */
ErrorProc:
	RETURN @@error

END

GO


