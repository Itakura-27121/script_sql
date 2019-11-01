if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K商品SPスペックリスト作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K商品SPスペックリスト作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K商品SPスペックリスト作成
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K商品SPスペックリスト作成
 *	機能概要	: WUM_K商品SPスペックリストを作成する
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	備考		: 
 *	更新履歴	: Rev 11.10.04 新規作成 by 吉村
 ************************************************************************/
DECLARE @intMaxCount	int	-- SPスペック最大数
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- 最初に最大数を取得
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	SELECT @intMaxCount=ISNULL(MAX(ＳＰスペックコード数),0)
	FROM (
		SELECT
			 [WM_DFS検索結果].[JIコード]
			,COUNT(ＳＰスペックコード) AS ＳＰスペックコード数
		FROM [WM_DFS検索結果]
		LEFT JOIN [UM_K商品マスタSPスペック属性部]
		  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
		 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND ＳＰスペックコード <> '*****'
		GROUP BY [WM_DFS検索結果].[JIコード]
	) AS TMP
	IF @@error <> 0 GOTO Error_Exit

	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- INSERT INTO WUM_K商品SPスペックリスト SELECT ...
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--

	---------------------------------------------------------
	-- 1件目
	---------------------------------------------------------
	IF @intMaxCount < 1 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD1] = [SPスペックCD]
	   ,[SPスペック出力用1] = RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=1
	IF @@error <> 0 GOTO Error_Exit
	-- 登録処理
	INSERT INTO [WUM_K商品SPスペックリスト]
		([SESSIONID]
		,[作成日時]
		,[JIコード]
		,[SPスペックCD1]
		,[SPスペック出力用1])
	SELECT
		 @varSessionID
		,@varCreateDate
		,JIコード
		,SPスペックCD
		,RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		ランク=1
	  AND NOT EXISTS (
		SELECT 'X' FROM [WUM_K商品SPスペックリスト]
		WHERE [WUM_K商品SPスペックリスト].[SESSIONID] = @varSessionID
		  AND [WUM_K商品SPスペックリスト].[作成日時] = @varCreateDate
		  AND [WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード
	)
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 2件目
	---------------------------------------------------------
	IF @intMaxCount < 2 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD2] = [SPスペックCD]
	   ,[SPスペック出力用2] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=2
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 3件目
	---------------------------------------------------------
	IF @intMaxCount < 3 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD3] = [SPスペックCD]
	   ,[SPスペック出力用3] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=3
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 4件目
	---------------------------------------------------------
	IF @intMaxCount < 4 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD4] = [SPスペックCD]
	   ,[SPスペック出力用4] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=4
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 5件目
	---------------------------------------------------------
	IF @intMaxCount < 5 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD5] = [SPスペックCD]
	   ,[SPスペック出力用5] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=5
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 6件目
	---------------------------------------------------------
	IF @intMaxCount < 6 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD6] = [SPスペックCD]
	   ,[SPスペック出力用6] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=6
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 7件目
	---------------------------------------------------------
	IF @intMaxCount < 7 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD7] = [SPスペックCD]
	   ,[SPスペック出力用7] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=7
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 8件目
	---------------------------------------------------------
	IF @intMaxCount < 8 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD8] = [SPスペックCD]
	   ,[SPスペック出力用8] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=8
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 9件目
	---------------------------------------------------------
	IF @intMaxCount < 9 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD9] = [SPスペックCD]
	   ,[SPスペック出力用9] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=9
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 10件目
	---------------------------------------------------------
	IF @intMaxCount < 10 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD10] = [SPスペックCD]
	   ,[SPスペック出力用10] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=10
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 11件目
	---------------------------------------------------------
	IF @intMaxCount < 11 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD11] = [SPスペックCD]
	   ,[SPスペック出力用11] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=11
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 12件目
	---------------------------------------------------------
	IF @intMaxCount < 12 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD12] = [SPスペックCD]
	   ,[SPスペック出力用12] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=12
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 13件目
	---------------------------------------------------------
	IF @intMaxCount < 13 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD13] = [SPスペックCD]
	   ,[SPスペック出力用13] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=13
	IF @@error <> 0 GOTO Error_Exit

	---------------------------------------------------------
	-- 14件目
	---------------------------------------------------------
	IF @intMaxCount < 14 GOTO Successful_End
	-- 更新処理
	UPDATE [WUM_K商品SPスペックリスト]
	SET [SPスペックCD14] = [SPスペックCD]
	   ,[SPスペック出力用14] = '、' + RIGHT([SPスペックCD],2) + [SPスペック名称]
	FROM (
		SELECT
			 [UM_K商品マスタSPスペック属性部].[JIコード]
			,[UM_KSPスペック].[SPスペックCD]
			,[UM_KSPスペック].[SPスペック名称]
			,RANK() OVER (PARTITION BY UM_K商品マスタSPスペック属性部.JIコード ORDER BY UM_K商品マスタSPスペック属性部.ＳＰスペックコード) AS ランク
		FROM [WM_DFS検索結果]
			LEFT JOIN [UM_K商品マスタSPスペック属性部]
			  ON [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
			 AND [UM_K商品マスタSPスペック属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			LEFT JOIN [UM_KSPスペック]
			  ON [UM_KSPスペック].[仕入先CD] = [UM_K商品マスタSPスペック属性部].[仕入先CD]
			 AND [UM_KSPスペック].[SPスペックCD] = [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード]
		WHERE [WM_DFS検索結果].[SESSIONID] = @varSessionID
		  AND [WM_DFS検索結果].[作成日時] = @varCreateDate
		  AND [UM_KSPスペック].[SPスペック名称] IS NOT NULL
	) AS SPスペックリスト
	WHERE
		[WUM_K商品SPスペックリスト].[JIコード] = SPスペックリスト.JIコード AND
		ランク=14
	IF @@error <> 0 GOTO Error_Exit

Successful_End:
Error_Exit:

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
