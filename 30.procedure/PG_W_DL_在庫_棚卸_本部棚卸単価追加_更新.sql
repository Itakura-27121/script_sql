if exists (select * from dbo.sysobjects where id = object_id(N'[PG_W_DL_在庫_棚卸_本部棚卸単価追加_更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_W_DL_在庫_棚卸_本部棚卸単価追加_更新
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE PG_W_DL_在庫_棚卸_本部棚卸単価追加_更新
     @varCreateDateTime			varchar(19)		/* 作成日時 */
    ,@varSessionId				varchar(20)		/* SESSIONID（画面起動：セッション情報、タスク起動時：プロセスID + スレッドID） */
	,@varServerName				varchar(20)		/* サーバー名 */
	,@intStartupType			integer			/* 起動タイプ（1:画面起動、2:タスク起動、3:パターン指定起動） */
	,@intKinouKubun				integer			/* 機能区分 */
	,@numKigyoCode				numeric(8,0)	/* 企業CD */
	,@varUserId					varchar(8)		/* ﾕｰｻﾞID */
	,@numTargetKigyoCode		numeric(8,0)	/* 対象企業CD */
	,@numTargetTenpoCode		numeric(4,0)	/* 対象店舗CD */
	,@varTargetDateFrom			varchar(10)		/* 対象期間From */
	,@varTargetDateTo			varchar(10)		/* 対象期間To */
	,@intOutputTargetKubun		integer			/* 出力対象区分 */
	,@varOutputTargetDateFrom	varchar(10)		/* 出力対象開始日 */
	,@varTaskSuccessDateTime	varchar(19)		/* 定期出力成功日時 */
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PG_W_DL_在庫_棚卸_本部棚卸単価追加_更新]
 *  機能概要    : ワークテーブル[W_DL_在庫_棚卸_本部棚卸単価追加]を更新する。
 *  引数        : @varCreateDateTime		: 作成日時
 *              : @varSessionId				: SESSIONID（画面起動：セッション情報、タスク起動時：プロセスID + スレッドID）
 *              : @varServerName			: サーバー名
 *              : @intStartupType           : 起動タイプ（1:画面起動、2:タスク起動、3:パターン指定起動）  
 *				: @intKinouKubun			: 機能区分
 *				: @numKigyoCode				: 企業CD
 *				: @varUserId				: ﾕｰｻﾞID
 *				: @numTargetKigyoCode		: 対象企業CD
 *				: @numTargetTenpoCode		: 対象店舗CD
 *				: @varTargetDateFrom		: 対象期間From
 *				: @varTargetDateTo			: 対象期間To
 *				: @intOutputTargetKubun		: 出力対象区分
 *				: @varOutputTargetDateFrom	: 出力対象開始日
 *				: @varTaskSuccessDateTime	: 定期出力成功日時
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : [VG_在庫DL_棚卸_本部棚卸単価追加]の事前実行プロシージャ。
 *  更新履歴    : Rev 19.11.5  No.19_029 棚卸ダウンロードの項目追加(s-929) 新規作成 by 川村
 ************************************************************************/
 
    DECLARE @strSQL               NVARCHAR(MAX)   -- SQL文
    DECLARE @strParam             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @strWhere             NVARCHAR(MAX)   -- SQL文(WHERE句)
	DECLARE @errorCode            INT             -- エラーコード


	-- ●ワークの更新

	-- WHERE句の生成

	-- ・TGP470 -> ControlZaikoDownloadGetContents の MakeWherePhrase() を参考。
	-- ・データ種別の分岐に関して、「在庫」の場合のみの記述とする。
	-- ・G_在庫F、G_在庫履歴Fが持つ項目による判断のみ追加する。

	-- >> 機能区分によって条件(JOIN)を制御
	SET @strWhere = ''
	IF @intKinouKubun = 0		-- 通常 
	BEGIN 
		SET @strWhere = @strWhere + ' WHERE 在庫.[企業CD] = @kigyoCode '
	END
	ELSE IF @intKinouKubun = 1	-- ｼﾞｰ
	BEGIN
		SET @strWhere = @strWhere + ' LEFT JOIN [M_店舗] WITH(NOLOCK) '
	    SET @strWhere = @strWhere + '   ON [M_店舗].[企業CD] = 在庫.[企業CD] '
		SET @strWhere = @strWhere + '  AND [M_店舗].[店舗CD] = 在庫.[店舗CD] '
		SET @strWhere = @strWhere + ' WHERE [M_店舗].[FCｵｰﾅｰ企業CD] = @kigyoCode '
	END
	ELSE IF @intKinouKubun = 2	-- ｻﾞｰ
	BEGIN
		SET @strWhere = @strWhere + ' LEFT JOIN [M_店舗] WITH(NOLOCK) '
	    SET @strWhere = @strWhere + '   ON [M_店舗].[企業CD] = 在庫.[企業CD] '
		SET @strWhere = @strWhere + '  AND [M_店舗].[店舗CD] = 在庫.[店舗CD] '
		SET @strWhere = @strWhere + ' WHERE ( 在庫.[企業CD] = @kigyoCode '
		SET @strWhere = @strWhere + '         OR [M_店舗].[FCｻﾞｰ企業CD] = @kigyoCode ) '
	END
	ELSE IF @intKinouKubun = 3	-- SVR
	BEGIN
		SET @strWhere = @strWhere + ' LEFT JOIN [M_SVR担当店舗] WITH(NOLOCK) '
	    SET @strWhere = @strWhere + '   ON [M_SVR担当店舗].[企業CD] = 在庫.[企業CD] '
		SET @strWhere = @strWhere + '  AND [M_SVR担当店舗].[店舗CD] = 在庫.[店舗CD] '
		SET @strWhere = @strWhere + ' WHERE [M_SVR担当店舗].[ﾛｸﾞｲﾝ企業CD] = @kigyoCode '
		SET @strWhere = @strWhere + '   AND [M_SVR担当店舗].[ﾛｸﾞｲﾝﾕｰｻﾞID] = @userId '
	END

	-- >> 対象企業（ｼﾞｰ・ｻﾞｰ・SVRログオン時に0以外になり得る）
	IF @numTargetKigyoCode <> 0
	BEGIN
		SET @strWhere = @strWhere + ' AND 在庫.[企業CD] = @targetKigyoCode '
	END

	-- >> 対象店舗（本部ログイン時は、0固定／店舗ログオン時は、ログオン店舗CD）
	IF @numTargetTenpoCode <> 0
	BEGIN
		SET @strWhere = @strWhere + ' AND 在庫.[店舗CD] = @targetTenpoCode '
	END

		-- >> 対象期間
	IF @intStartupType = 1	--（画面起動）
	BEGIN
		IF @varTargetDateFrom IS NULL AND @varTargetDateTo IS NULL
		BEGIN
			--指定なし
			SET @strWhere = @strWhere + ' '
		END
		ELSE IF NOT @varTargetDateFrom IS NULL AND @varTargetDateTo IS NULL
		BEGIN
			--FROMのみ
			SET @strWhere = @strWhere + ' AND LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) >= @targetDateFrom '
		END
		ELSE IF @varTargetDateFrom IS NULL AND NOT @varTargetDateTo IS NULL
		BEGIN
			--TOのみ
			SET @strWhere = @strWhere + ' AND RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) <= @targetDateTo '
		END
		ELSE
		BEGIN
			--FROM・TO
			SET @strWhere = @strWhere + ' AND LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) >= @targetDateFrom '
			SET @strWhere = @strWhere + ' AND RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) <= @targetDateTo '
		END
	END
	ELSE	--（タスク起動・パターン指定起動）
	BEGIN

		SET @strWhere = @strWhere + ' AND 在庫.[年月] >= SUBSTRING(@outputTargetDateFrom, 1, 7) '

		IF @intOutputTargetKubun = 1 AND NOT @varTaskSuccessDateTime IS NULL
		BEGIN
			SET @strWhere = @strWhere + ' AND 在庫.[更新日付] >= @taskSuccessDateTime '
		END
		ELSE IF @intOutputTargetKubun = 2
		BEGIN
			IF @varTargetDateFrom IS NULL AND @varTargetDateTo IS NULL
			BEGIN
				IF @varTaskSuccessDateTime IS NULL
				BEGIN	
					--指定なし
					SET @strWhere = @strWhere + ' '
				END
				ELSE 
				BEGIN
					--全て対象外とする
					SET @strWhere = @strWhere + ' AND 在庫.[年月] <> 在庫.[年月] '
				END
			END
			ELSE IF NOT @varTargetDateFrom IS NULL AND @varTargetDateTo IS NULL
			BEGIN
				--FROMのみ
				SET @strWhere = @strWhere + ' AND LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) >= @targetDateFrom '
			END
			ELSE IF @varTargetDateFrom IS NULL AND NOT @varTargetDateTo IS NULL
			BEGIN
				--TOのみ
				SET @strWhere = @strWhere + ' AND RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) <= @targetDateTo '
			END
			ELSE  
			BEGIN
				--FROM・TO
				SET @strWhere = @strWhere + ' AND LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) >= @targetDateFrom '
				SET @strWhere = @strWhere + ' AND RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) <= @targetDateTo '
			END
		END
	END


	--当月末本部最終仕入単価のセット
	SET @strSQL = ''
	SET @strSQL = @strSQL + 'UPDATE [W_DL_在庫_棚卸_本部棚卸単価追加] SET '
	SET @strSQL = @strSQL + '  [当月末本部最終仕入単価] = TMP.[当月末本部最終仕入単価] '
	SET @strSQL = @strSQL + ' FROM ( '
	SET @strSQL = @strSQL + '	  SELECT '
	SET @strSQL = @strSQL + '       WORK.[作成日時] '
	SET @strSQL = @strSQL + '     , WORK.[SESSIONID] '
	SET @strSQL = @strSQL + '     , WORK.[サーバー名] '
	SET @strSQL = @strSQL + '     , WORK.[企業CD] '
	SET @strSQL = @strSQL + '     , WORK.[店舗CD] '
	SET @strSQL = @strSQL + '     , WORK.[部門CD] '
	SET @strSQL = @strSQL + '     , WORK.[年月日] '
	SET @strSQL = @strSQL + '     , WORK.[企業食材CD] '
	SET @strSQL = @strSQL + '     , WORK.[変換倍率] '
	SET @strSQL = @strSQL + '     , WORK.[単位CD] '
	SET @strSQL = @strSQL + '     , 在庫F.[当月末本部最終仕入単価] '	
	SET @strSQL = @strSQL + '	  FROM [W_DL_在庫_棚卸_本部棚卸単価追加] AS WORK WITH(NOLOCK) '
	SET @strSQL = @strSQL + '	  LEFT JOIN ( '
	SET @strSQL = @strSQL + '		SELECT '
	SET @strSQL = @strSQL + '		  在庫.[企業CD] '
	SET @strSQL = @strSQL + '	    , 在庫.[店舗CD] '
	SET @strSQL = @strSQL + '	    , 在庫.[部門CD] '
	SET @strSQL = @strSQL + '       , 在庫.[企業食材CD] '
	SET @strSQL = @strSQL + '       , LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 開始年月日 '
	SET @strSQL = @strSQL + '       ,RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 終了年月日 '
	SET @strSQL = @strSQL + '       , 在庫.[当月末本部最終仕入単価] '
	SET @strSQL = @strSQL + '       FROM [G_在庫履歴F] AS 在庫 WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		LEFT JOIN [M_企業] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		  ON [M_企業].[企業CD] = 在庫.[企業CD] '
	SET @strSQL = @strSQL + @strWhere
	SET @strSQL = @strSQL + '      UNION ALL '
	SET @strSQL = @strSQL + '       SELECT '
	SET @strSQL = @strSQL + '         在庫.[企業CD] '
	SET @strSQL = @strSQL + '       , 在庫.[店舗CD] '
	SET @strSQL = @strSQL + '       , 在庫.[部門CD] '
	SET @strSQL = @strSQL + '       , 在庫.[企業食材CD] '
	SET @strSQL = @strSQL + '       , LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 開始年月日 '
	SET @strSQL = @strSQL + '       ,RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 終了年月日 '
	SET @strSQL = @strSQL + '       , 在庫.[当月末本部最終仕入単価] '
	SET @strSQL = @strSQL + '       FROM [G_在庫F] AS 在庫 WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		LEFT JOIN [M_企業] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		  ON [M_企業].[企業CD] = 在庫.[企業CD] '
	SET @strSQL = @strSQL + @strWhere
	SET @strSQL = @strSQL + '	  ) AS 在庫F '
	SET @strSQL = @strSQL + '		ON 在庫F.[企業CD] = WORK.[企業CD] '
	SET @strSQL = @strSQL + '	   AND 在庫F.[店舗CD] = WORK.[店舗CD] '
	SET @strSQL = @strSQL + '	   AND 在庫F.[部門CD] = WORK.[部門CD] '
	SET @strSQL = @strSQL + '	   AND 在庫F.[企業食材CD] = WORK.[企業食材CD] '
	SET @strSQL = @strSQL + '      AND 在庫F.[開始年月日] <= WORK.[年月日] '
	SET @strSQL = @strSQL + '      AND 在庫F.[終了年月日] >= WORK.[年月日] '
	SET @strSQL = @strSQL + '	  WHERE WORK.[作成日時] = @createDateTime '
	SET @strSQL = @strSQL + '       AND WORK.[SESSIONID] = @sessionId '
	SET @strSQL = @strSQL + '       AND WORK.[サーバー名] = @serverName '
	SET @strSQL = @strSQL + '       AND WORK.[単価計算区分] = 0 '
	SET @strSQL = @strSQL + ' ) AS TMP '
	SET @strSQL = @strSQL + ' '
	SET @strSQL = @strSQL + ' WHERE TMP.[作成日時] = [W_DL_在庫_棚卸_本部棚卸単価追加].[作成日時] '
	SET @strSQL = @strSQL + '   AND TMP.[SESSIONID] = [W_DL_在庫_棚卸_本部棚卸単価追加].[SESSIONID] '
	SET @strSQL = @strSQL + '   AND TMP.[サーバー名] = [W_DL_在庫_棚卸_本部棚卸単価追加].[サーバー名] '
	SET @strSQL = @strSQL + '   AND TMP.[企業CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[企業CD] '
	SET @strSQL = @strSQL + '   AND TMP.[店舗CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[店舗CD] '
	SET @strSQL = @strSQL + '   AND TMP.[部門CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[部門CD] '
	SET @strSQL = @strSQL + '   AND TMP.[年月日] = [W_DL_在庫_棚卸_本部棚卸単価追加].[年月日] '
	SET @strSQL = @strSQL + '   AND TMP.[企業食材CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[企業食材CD] '
	SET @strSQL = @strSQL + '   AND TMP.[変換倍率] = [W_DL_在庫_棚卸_本部棚卸単価追加].[変換倍率] '
	SET @strSQL = @strSQL + '   AND TMP.[単位CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[単位CD] '
	SET @strSQL = @strSQL + '   AND [W_DL_在庫_棚卸_本部棚卸単価追加].[単価計算区分] = 0 '

	--SQL実行
	SET @strParam = ''
	SET @strParam = @strParam + '  @createDateTime			varchar(19) '
	SET @strParam = @strParam + ', @sessionId				varchar(20) '
	SET @strParam = @strParam + ', @serverName				varchar(20) '
	SET @strParam = @strParam + ', @kigyoCode				numeric(8, 0) '
	SET @strParam = @strParam + ', @userId					varchar(8) '
	SET @strParam = @strParam + ', @targetKigyoCode			numeric(8, 0) '
	SET @strParam = @strParam + ', @targetTenpoCode			numeric(4, 0) '
	SET @strParam = @strParam + ', @targetDateFrom			varchar(10) '
	SET @strParam = @strParam + ', @targetDateTo			varchar(10) '
	SET @strParam = @strParam + ', @outputTargetDateFrom	varchar(10) '
	SET @strParam = @strParam + ', @taskSuccessDateTime		varchar(19) '
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime		= @varCreateDateTime
	, @sessionId			= @varSessionId
	, @serverName			= @varServerName
	, @kigyoCode			= @numKigyoCode
	, @userId				= @varUserId
	, @targetKigyoCode		= @numTargetKigyoCode
	, @targetTenpoCode		= @numTargetTenpoCode
	, @targetDateFrom		= @varTargetDateFrom
	, @targetDateTo			= @varTargetDateTo
	, @outputTargetDateFrom	= @varOutputTargetDateFrom
	, @taskSuccessDateTime	= @varTaskSuccessDateTime
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back


	--当月末本部月別総平均単価のセット
	SET @strSQL = ''
	SET @strSQL = @strSQL + 'UPDATE [W_DL_在庫_棚卸_本部棚卸単価追加] SET '
	SET @strSQL = @strSQL + '  [当月末本部月別総平均単価] = TMP.[当月末本部月別総平均単価] '
	SET @strSQL = @strSQL + ' FROM ( '
	SET @strSQL = @strSQL + '	  SELECT '
	SET @strSQL = @strSQL + '       WORK.[作成日時] '
	SET @strSQL = @strSQL + '     , WORK.[SESSIONID] '
	SET @strSQL = @strSQL + '     , WORK.[サーバー名] '
	SET @strSQL = @strSQL + '     , WORK.[企業CD] '
	SET @strSQL = @strSQL + '     , WORK.[店舗CD] '
	SET @strSQL = @strSQL + '     , WORK.[部門CD] '
	SET @strSQL = @strSQL + '     , WORK.[年月日] '
	SET @strSQL = @strSQL + '     , WORK.[企業食材CD] '
	SET @strSQL = @strSQL + '     , WORK.[変換倍率] '
	SET @strSQL = @strSQL + '     , WORK.[単位CD] '
	SET @strSQL = @strSQL + '     , 在庫F.[当月末本部月別総平均単価] '	
	SET @strSQL = @strSQL + '	  FROM [W_DL_在庫_棚卸_本部棚卸単価追加] AS WORK WITH(NOLOCK) '
	SET @strSQL = @strSQL + '	  LEFT JOIN ( '
	SET @strSQL = @strSQL + '		SELECT '
	SET @strSQL = @strSQL + '		  在庫.[企業CD] '
	SET @strSQL = @strSQL + '	    , 在庫.[店舗CD] '
	SET @strSQL = @strSQL + '	    , 在庫.[部門CD] '
	SET @strSQL = @strSQL + '       , 在庫.[企業食材CD] '
	SET @strSQL = @strSQL + '       , LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 開始年月日 '
	SET @strSQL = @strSQL + '       ,RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 終了年月日 '
	SET @strSQL = @strSQL + '       , 在庫.[当月末本部月別総平均単価] '
	SET @strSQL = @strSQL + '       FROM [G_在庫履歴F] AS 在庫 WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		LEFT JOIN [M_企業] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		  ON [M_企業].[企業CD] = 在庫.[企業CD] '
	SET @strSQL = @strSQL + @strWhere
	SET @strSQL = @strSQL + '      UNION ALL '
	SET @strSQL = @strSQL + '       SELECT '
	SET @strSQL = @strSQL + '         在庫.[企業CD] '
	SET @strSQL = @strSQL + '	    , 在庫.[店舗CD] '
	SET @strSQL = @strSQL + '	    , 在庫.[部門CD] '
	SET @strSQL = @strSQL + '       , 在庫.[企業食材CD] '
	SET @strSQL = @strSQL + '       , LEFT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 開始年月日 '
	SET @strSQL = @strSQL + '       ,RIGHT(dbo.fn_GetGetsudoHanni2(在庫.[年月],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]),10) AS 終了年月日 '
	SET @strSQL = @strSQL + '       , CONVERT( MONEY '
	SET @strSQL = @strSQL + '                 ,CASE WHEN ( [当月仕入入庫数] + [当月本部移動入庫数] + [当月移動入庫数] - [当月移動出庫数] + [当月生産入庫数] <= 0 ) '
	SET @strSQL = @strSQL + '						  OR ( [当月仕入入庫数] + [当月本部移動入庫数] + [当月移動入庫数] - [当月移動出庫数] + [当月生産入庫数] + [前月末棚卸数] = 0 ) '
	SET @strSQL = @strSQL + '                       THEN [前月末月別総平均単価] '
	SET @strSQL = @strSQL + '                       ELSE ROUND( ([前月末棚卸数] * [前月末月別総平均単価] + [当月本部仕入入庫金額] + [当月本部移動入庫金額] + [当月移動入庫金額] - [当月移動出庫金額] + [当月生産入庫金額] )'
	SET @strSQL = @strSQL + '                                   / ([前月末棚卸数] + [当月仕入入庫数] + [当月本部移動入庫数] + [当月移動入庫数] - [当月移動出庫数] + [当月生産入庫数] )'
	SET @strSQL = @strSQL + '                                  ,2 ) '
	SET @strSQL = @strSQL + '                  END '
	SET @strSQL = @strSQL + '         ) AS 当月末本部月別総平均単価 '
	SET @strSQL = @strSQL + '       FROM [G_在庫F] AS 在庫 WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		LEFT JOIN [M_企業] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '		  ON [M_企業].[企業CD] = 在庫.[企業CD] '
	SET @strSQL = @strSQL + @strWhere
	SET @strSQL = @strSQL + '	  ) AS 在庫F '
	SET @strSQL = @strSQL + '		ON 在庫F.[企業CD] = WORK.[企業CD] '
	SET @strSQL = @strSQL + '	   AND 在庫F.[店舗CD] = WORK.[店舗CD] '
	SET @strSQL = @strSQL + '	   AND 在庫F.[部門CD] = WORK.[部門CD] '
	SET @strSQL = @strSQL + '	   AND 在庫F.[企業食材CD] = WORK.[企業食材CD] '
	SET @strSQL = @strSQL + '      AND 在庫F.[開始年月日] <= WORK.[年月日] '
	SET @strSQL = @strSQL + '      AND 在庫F.[終了年月日] >= WORK.[年月日] '
	SET @strSQL = @strSQL + '	  WHERE WORK.[作成日時] = @createDateTime '
	SET @strSQL = @strSQL + '       AND WORK.[SESSIONID] = @sessionId '
	SET @strSQL = @strSQL + '       AND WORK.[サーバー名] = @serverName '
	SET @strSQL = @strSQL + '       AND WORK.[単価計算区分] = 1 '
	SET @strSQL = @strSQL + ' ) AS TMP '
	SET @strSQL = @strSQL + ' '
	SET @strSQL = @strSQL + ' WHERE TMP.[作成日時] = [W_DL_在庫_棚卸_本部棚卸単価追加].[作成日時] '
	SET @strSQL = @strSQL + '   AND TMP.[SESSIONID] = [W_DL_在庫_棚卸_本部棚卸単価追加].[SESSIONID] '
	SET @strSQL = @strSQL + '   AND TMP.[サーバー名] = [W_DL_在庫_棚卸_本部棚卸単価追加].[サーバー名] '
	SET @strSQL = @strSQL + '   AND TMP.[企業CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[企業CD] '
	SET @strSQL = @strSQL + '   AND TMP.[店舗CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[店舗CD] '
	SET @strSQL = @strSQL + '   AND TMP.[部門CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[部門CD] '
	SET @strSQL = @strSQL + '   AND TMP.[年月日] = [W_DL_在庫_棚卸_本部棚卸単価追加].[年月日] '
	SET @strSQL = @strSQL + '   AND TMP.[企業食材CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[企業食材CD] '
	SET @strSQL = @strSQL + '   AND TMP.[変換倍率] = [W_DL_在庫_棚卸_本部棚卸単価追加].[変換倍率] '
	SET @strSQL = @strSQL + '   AND TMP.[単位CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[単位CD] '
	SET @strSQL = @strSQL + '   AND [W_DL_在庫_棚卸_本部棚卸単価追加].[単価計算区分] = 1 '

	--SQL実行
	SET @strParam = ''
	SET @strParam = @strParam + '  @createDateTime			varchar(19) '
	SET @strParam = @strParam + ', @sessionId				varchar(20) '
	SET @strParam = @strParam + ', @serverName				varchar(20) '
	SET @strParam = @strParam + ', @kigyoCode				numeric(8, 0) '
	SET @strParam = @strParam + ', @userId					varchar(8) '
	SET @strParam = @strParam + ', @targetKigyoCode			numeric(8, 0) '
	SET @strParam = @strParam + ', @targetTenpoCode			numeric(4, 0) '
	SET @strParam = @strParam + ', @targetDateFrom			varchar(10) '
	SET @strParam = @strParam + ', @targetDateTo			varchar(10) '
	SET @strParam = @strParam + ', @outputTargetDateFrom	varchar(10) '
	SET @strParam = @strParam + ', @taskSuccessDateTime		varchar(19) '
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime		= @varCreateDateTime
	, @sessionId			= @varSessionId
	, @serverName			= @varServerName
	, @kigyoCode			= @numKigyoCode
	, @userId				= @varUserId
	, @targetKigyoCode		= @numTargetKigyoCode
	, @targetTenpoCode		= @numTargetTenpoCode
	, @targetDateFrom		= @varTargetDateFrom
	, @targetDateTo			= @varTargetDateTo
	, @outputTargetDateFrom	= @varOutputTargetDateFrom
	, @taskSuccessDateTime	= @varTaskSuccessDateTime
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back


	--マスタ単価のセット
	SET @strSQL = ''
	SET @strSQL = @strSQL + 'UPDATE [W_DL_在庫_棚卸_本部棚卸単価追加] SET '
	SET @strSQL = @strSQL + '   [マスタ単価] = TMP.[マスタ単価] '
	SET @strSQL = @strSQL + ' FROM ( '
	SET @strSQL = @strSQL + '	  SELECT '
	SET @strSQL = @strSQL + '       WORK.[作成日時] '
	SET @strSQL = @strSQL + '     , WORK.[SESSIONID] '
	SET @strSQL = @strSQL + '     , WORK.[サーバー名] '
	SET @strSQL = @strSQL + '     , WORK.[企業CD] '
	SET @strSQL = @strSQL + '     , WORK.[店舗CD] '
	SET @strSQL = @strSQL + '     , WORK.[部門CD] '
	SET @strSQL = @strSQL + '     , WORK.[年月日] '
	SET @strSQL = @strSQL + '     , WORK.[企業食材CD] '
	SET @strSQL = @strSQL + '     , WORK.[変換倍率] '
	SET @strSQL = @strSQL + '     , WORK.[単位CD] '
	SET @strSQL = @strSQL + '     , CASE WHEN WORK.[年月日] < 店舗使用食材.[新単価開始日] '	
	SET @strSQL = @strSQL + '            THEN 店舗使用食材.[本部旧売価] '
	SET @strSQL = @strSQL + '            ELSE 店舗使用食材.[本部新売価] '
	SET @strSQL = @strSQL + '       END AS マスタ単価 '		
	SET @strSQL = @strSQL + '	  FROM [W_DL_在庫_棚卸_本部棚卸単価追加] AS WORK WITH(NOLOCK) '
	SET @strSQL = @strSQL + '	  LEFT JOIN VM_店舗使用食材一覧 AS 店舗使用食材 '
	SET @strSQL = @strSQL + '		ON 店舗使用食材.[企業CD] = WORK.[企業CD] '
	SET @strSQL = @strSQL + '	   AND 店舗使用食材.[店舗CD] = WORK.[店舗CD] '
	SET @strSQL = @strSQL + '	   AND 店舗使用食材.[企業食材CD] = WORK.[企業食材CD] '
	SET @strSQL = @strSQL + '	   AND 店舗使用食材.[開始日] <= WORK.[年月日] '
	SET @strSQL = @strSQL + '      AND 店舗使用食材.[終了日] >= WORK.[年月日] '
	SET @strSQL = @strSQL + '	  WHERE WORK.[作成日時] = @createDateTime '
	SET @strSQL = @strSQL + '       AND WORK.[SESSIONID] = @sessionId '
	SET @strSQL = @strSQL + '       AND WORK.[サーバー名] = @serverName '
	SET @strSQL = @strSQL + '       AND WORK.[単価計算区分] = 2 '
	SET @strSQL = @strSQL + ' ) AS TMP '
	SET @strSQL = @strSQL + ' '
	SET @strSQL = @strSQL + ' WHERE TMP.[作成日時] = [W_DL_在庫_棚卸_本部棚卸単価追加].[作成日時] '
	SET @strSQL = @strSQL + '   AND TMP.[SESSIONID] = [W_DL_在庫_棚卸_本部棚卸単価追加].[SESSIONID] '
	SET @strSQL = @strSQL + '   AND TMP.[サーバー名] = [W_DL_在庫_棚卸_本部棚卸単価追加].[サーバー名] '
	SET @strSQL = @strSQL + '   AND TMP.[企業CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[企業CD] '
	SET @strSQL = @strSQL + '   AND TMP.[店舗CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[店舗CD] '
	SET @strSQL = @strSQL + '   AND TMP.[部門CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[部門CD] '
	SET @strSQL = @strSQL + '   AND TMP.[年月日] = [W_DL_在庫_棚卸_本部棚卸単価追加].[年月日] '
	SET @strSQL = @strSQL + '   AND TMP.[企業食材CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[企業食材CD] '
	SET @strSQL = @strSQL + '   AND TMP.[変換倍率] = [W_DL_在庫_棚卸_本部棚卸単価追加].[変換倍率] '
	SET @strSQL = @strSQL + '   AND TMP.[単位CD] = [W_DL_在庫_棚卸_本部棚卸単価追加].[単位CD] '
	SET @strSQL = @strSQL + '   AND [W_DL_在庫_棚卸_本部棚卸単価追加].[単価計算区分] = 2 '

	--SQL実行
	SET @strParam = ''
	SET @strParam = @strParam + '  @createDateTime			varchar(19) '
	SET @strParam = @strParam + ', @sessionId				varchar(20) '
	SET @strParam = @strParam + ', @serverName				varchar(20) '
	EXECUTE sp_executesql @strSQL, @strParam
	, @createDateTime		= @varCreateDateTime
	, @sessionId			= @varSessionId
	, @serverName			= @varServerName
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back


	--正常終了
    RETURN 0

/* エラー時処理 */
Error_Back:
	IF @errorCode = 1205 RETURN 2003	--デッドロック
	IF @errorCode = -2   RETURN 2002	--タイムアウト
	RETURN 2001							--その他エラー
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
