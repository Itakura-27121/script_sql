if exists (select * from dbo.sysobjects where id = object_id(N'[PG_W_DL_在庫_棚卸_本部棚卸単価追加_作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PG_W_DL_在庫_棚卸_本部棚卸単価追加_作成
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE PG_W_DL_在庫_棚卸_本部棚卸単価追加_作成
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
 *  オブジェクト: [PG_W_DL_在庫_棚卸_本部棚卸単価追加_作成]
 *  機能概要    : ワークテーブル[W_DL_在庫_棚卸_本部棚卸単価追加]を登録する。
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
 *              : Rev 22.2.22  No.240 棚卸入力における半製品の評価単価自動更新（s-1100） by 鈴木
 ************************************************************************/
 
    DECLARE @strSQL               NVARCHAR(MAX)   -- SQL文
    DECLARE @strParam             NVARCHAR(MAX)   -- SQLパラメータ定義
    DECLARE @strWhere             NVARCHAR(MAX)   -- SQL文(WHERE句)
	DECLARE @errorCode            INT             -- エラーコード

	-- ●ワークの事前削除
	DELETE FROM [W_DL_在庫_棚卸_本部棚卸単価追加]
	WHERE [作成日時] = @varCreateDateTime
	  AND [SESSIONID] = @varSessionId
	  AND [サーバー名] = @varServerName
	SET @errorCode = @@error
	IF @errorCode <> 0 GOTO Error_Back 


	-- ●ワークテーブルの登録   

	-- WHERE句の生成

	-- ・TGP470 -> ControlZaikoDownloadGetContents の MakeWherePhrase() を参考。
	-- ・データ種別の分岐に関して、「棚卸」の場合のみの記述とする。
	-- ・G_棚卸F、G_中間棚卸Fが持つ項目による判断のみ追加する。

	-- >> 機能区分によって条件(JOIN)を制御
	SET @strWhere = ''
	IF @intKinouKubun = 0		-- 通常 
	BEGIN 
		SET @strWhere = @strWhere + ' WHERE 棚卸.[企業CD] = @kigyoCode '
	END
	ELSE IF @intKinouKubun = 1	-- ｼﾞｰ
	BEGIN
		SET @strWhere = @strWhere + ' LEFT JOIN [M_店舗] WITH(NOLOCK) '
	    SET @strWhere = @strWhere + '   ON [M_店舗].[企業CD] = 棚卸.[企業CD] '
		SET @strWhere = @strWhere + '  AND [M_店舗].[店舗CD] = 棚卸.[店舗CD] '
		SET @strWhere = @strWhere + ' WHERE [M_店舗].[FCｵｰﾅｰ企業CD] = @kigyoCode '
	END
	ELSE IF @intKinouKubun = 2	-- ｻﾞｰ
	BEGIN
		SET @strWhere = @strWhere + ' LEFT JOIN [M_店舗] WITH(NOLOCK) '
	    SET @strWhere = @strWhere + '   ON [M_店舗].[企業CD] = 棚卸.[企業CD] '
		SET @strWhere = @strWhere + '  AND [M_店舗].[店舗CD] = 棚卸.[店舗CD] '
		SET @strWhere = @strWhere + ' WHERE ( 棚卸.[企業CD] = @kigyoCode '
		SET @strWhere = @strWhere + '         OR [M_店舗].[FCｻﾞｰ企業CD] = @kigyoCode ) '
	END
	ELSE IF @intKinouKubun = 3	-- SVR
	BEGIN
		SET @strWhere = @strWhere + ' LEFT JOIN [M_SVR担当店舗] WITH(NOLOCK) '
	    SET @strWhere = @strWhere + '   ON [M_SVR担当店舗].[企業CD] = 棚卸.[企業CD] '
		SET @strWhere = @strWhere + '  AND [M_SVR担当店舗].[店舗CD] = 棚卸.[店舗CD] '
		SET @strWhere = @strWhere + ' WHERE [M_SVR担当店舗].[ﾛｸﾞｲﾝ企業CD] = @kigyoCode '
		SET @strWhere = @strWhere + '   AND [M_SVR担当店舗].[ﾛｸﾞｲﾝﾕｰｻﾞID] = @userId '
	END

	-- >> 対象企業（ｼﾞｰ・ｻﾞｰ・SVRログオン時に0以外になり得る）
	IF @numTargetKigyoCode <> 0
	BEGIN
		SET @strWhere = @strWhere + ' AND 棚卸.[企業CD] = @targetKigyoCode '
	END

	-- >> 対象店舗（本部ログイン時は、0固定／店舗ログオン時は、ログオン店舗CD）
	IF @numTargetTenpoCode <> 0
	BEGIN
		SET @strWhere = @strWhere + ' AND 棚卸.[店舗CD] = @targetTenpoCode '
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
			SET @strWhere = @strWhere + ' AND 棚卸.[年月日] >= @targetDateFrom '
		END
		ELSE IF @varTargetDateFrom IS NULL AND NOT @varTargetDateTo IS NULL
		BEGIN
			--TOのみ
			SET @strWhere = @strWhere + ' AND 棚卸.[年月日] <= @targetDateTo '
		END
		ELSE
		BEGIN
			--FROM・TO
			SET @strWhere = @strWhere + ' AND 棚卸.[年月日] >= @targetDateFrom '
			SET @strWhere = @strWhere + ' AND 棚卸.[年月日] <= @targetDateTo '
		END
	END
	ELSE	--（タスク起動・パターン指定起動）
	BEGIN

		SET @strWhere = @strWhere + ' AND 棚卸.[年月日] >= @outputTargetDateFrom '

		IF @intOutputTargetKubun = 1 AND NOT @varTaskSuccessDateTime IS NULL
		BEGIN
			SET @strWhere = @strWhere + ' AND 棚卸.[更新日付] >= @taskSuccessDateTime '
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
					SET @strWhere = @strWhere + ' AND 棚卸.[年月日] <> 棚卸.[年月日] '
				END
			END
			ELSE IF NOT @varTargetDateFrom IS NULL AND @varTargetDateTo IS NULL
			BEGIN
				--FROMのみ
				SET @strWhere = @strWhere + ' AND 棚卸.[年月日] >= @targetDateFrom '
			END
			ELSE IF @varTargetDateFrom IS NULL AND NOT @varTargetDateTo IS NULL
			BEGIN
				--TOのみ
				SET @strWhere = @strWhere + ' AND 棚卸.[年月日] <= @targetDateTo '
			END
			ELSE  
			BEGIN
				--FROM・TO
				SET @strWhere = @strWhere + ' AND 棚卸.[年月日] >= @targetDateFrom '
				SET @strWhere = @strWhere + ' AND 棚卸.[年月日] <= @targetDateTo '
			END
		END
	END


	-- 棚卸ファイルとマスタ情報を登録
	SET @strSQL = ''
	SET @strSQL = @strSQL + 'INSERT INTO [W_DL_在庫_棚卸_本部棚卸単価追加] '
	SET @strSQL = @strSQL + ' ( '
	SET @strSQL = @strSQL + '  [作成日時] '
	SET @strSQL = @strSQL + ' ,[SESSIONID] '
	SET @strSQL = @strSQL + ' ,[サーバー名] '
	SET @strSQL = @strSQL + ' ,[企業CD] '
	SET @strSQL = @strSQL + ' ,[店舗CD] '
	SET @strSQL = @strSQL + ' ,[部門CD] '
	SET @strSQL = @strSQL + ' ,[年月日] '
	SET @strSQL = @strSQL + ' ,[年月] '
	SET @strSQL = @strSQL + ' ,[企業食材CD] '
	SET @strSQL = @strSQL + ' ,[棚卸数量] '
	SET @strSQL = @strSQL + ' ,[棚卸金額] '
	SET @strSQL = @strSQL + ' ,[棚卸単価] '
	SET @strSQL = @strSQL + ' ,[変換倍率] '
	SET @strSQL = @strSQL + ' ,[単位CD] '
	SET @strSQL = @strSQL + ' ,[棚卸数量（単価単位）] '
	SET @strSQL = @strSQL + ' ,[更新日付] '
	SET @strSQL = @strSQL + ' ,[単価計算区分] '
	SET @strSQL = @strSQL + ' ) '
	SET @strSQL = @strSQL + ' SELECT '
	SET @strSQL = @strSQL + '  @createDateTime AS 作成日時 '
	SET @strSQL = @strSQL + ' ,@sessionId AS SESSIONID '
	SET @strSQL = @strSQL + ' ,@serverName AS サーバー名 '
	SET @strSQL = @strSQL + ' ,棚卸F.[企業CD] '
	SET @strSQL = @strSQL + ' ,棚卸F.[店舗CD] '
	SET @strSQL = @strSQL + ' ,棚卸F.[部門CD] '
	SET @strSQL = @strSQL + ' ,棚卸F.[年月日] '
	SET @strSQL = @strSQL + ' ,dbo.fn_GetGetsudo(棚卸F.[年月日],[M_企業].[決算日],[M_企業].[月度ﾌﾗｸﾞ]) AS 年月 '
	SET @strSQL = @strSQL + ' ,棚卸F.[企業食材CD] '
	SET @strSQL = @strSQL + ' ,棚卸F.[棚卸数量] '
	SET @strSQL = @strSQL + ' ,棚卸F.[棚卸金額] '
	SET @strSQL = @strSQL + ' ,棚卸F.[棚卸単価] '
	SET @strSQL = @strSQL + ' ,棚卸F.[変換倍率] '
	SET @strSQL = @strSQL + ' ,棚卸F.[単位CD] '
	SET @strSQL = @strSQL + ' ,棚卸F.[棚卸数量（単価単位）] '
	SET @strSQL = @strSQL + ' ,棚卸F.[更新日付] '
	SET @strSQL = @strSQL + ' , CASE WHEN [M_在庫ｺﾝﾄﾛｰﾙ].[単価計算区分_半製品] <> 2 '
	SET @strSQL = @strSQL + '        THEN [M_在庫ｺﾝﾄﾛｰﾙ].[単価計算区分]'
	SET @strSQL = @strSQL + '        ELSE CASE WHEN [M_企業食材].[半製品区分] = 0'
	SET @strSQL = @strSQL + '                  THEN [M_在庫ｺﾝﾄﾛｰﾙ].[単価計算区分]'
	SET @strSQL = @strSQL + '                  ELSE 2' --マスタ単価
	SET @strSQL = @strSQL + '              END '
	SET @strSQL = @strSQL + '    END '
	SET @strSQL = @strSQL + ' FROM ( '
	SET @strSQL = @strSQL + '   SELECT '
	SET @strSQL = @strSQL + '     棚卸.[企業CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[店舗CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[部門CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[年月日]'
	SET @strSQL = @strSQL + '   , 棚卸.[企業食材CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸数] AS 棚卸数量 '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸金額] '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸単価] '
	SET @strSQL = @strSQL + '   , 1 AS 変換倍率 '
	SET @strSQL = @strSQL + '   , -1 AS 単位CD '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸数] AS [棚卸数量（単価単位）] '
	SET @strSQL = @strSQL + '   , 棚卸.[更新日付] '
	SET @strSQL = @strSQL + '   FROM [G_棚卸F] AS 棚卸 WITH(NOLOCK) '
	SET @strSQL = @strSQL + @strWhere
	SET @strSQL = @strSQL + '   AND NOT EXISTS ( '
	SET @strSQL = @strSQL + '             SELECT * '
	SET @strSQL = @strSQL + '             FROM [G_中間棚卸F] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '             WHERE [G_中間棚卸F].[企業CD] = 棚卸.[企業CD] '
	SET @strSQL = @strSQL + '               AND [G_中間棚卸F].[店舗CD] = 棚卸.[店舗CD] '
	SET @strSQL = @strSQL + '               AND [G_中間棚卸F].[部門CD] = 棚卸.[部門CD] '
	SET @strSQL = @strSQL + '               AND [G_中間棚卸F].[年月日] = 棚卸.[年月日] '
	SET @strSQL = @strSQL + '               AND [G_中間棚卸F].[企業食材CD] = 棚卸.[企業食材CD] '
	SET @strSQL = @strSQL + '   ) '

	SET @strSQL = @strSQL + '  UNION ALL '

	SET @strSQL = @strSQL + '   SELECT '
	SET @strSQL = @strSQL + '     棚卸.[企業CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[店舗CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[部門CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[年月日]'
	SET @strSQL = @strSQL + '   , 棚卸.[企業食材CD] '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸数] AS 棚卸数量 '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸金額] '
	SET @strSQL = @strSQL + '   , 棚卸.[棚卸単価] '
	SET @strSQL = @strSQL + '   , 棚卸.[変換倍率] '
	SET @strSQL = @strSQL + '   , 棚卸.[単位CD] '
	SET @strSQL = @strSQL + '   , CASE WHEN 変換倍率 = 0 '
	SET @strSQL = @strSQL + '          THEN 0 '
	SET @strSQL = @strSQL + '          ELSE 棚卸.[棚卸数] / 棚卸.[変換倍率] '
	SET @strSQL = @strSQL + '     END AS [棚卸数量（単価単位）] '
	SET @strSQL = @strSQL + '   , 棚卸.[更新日付] '
	SET @strSQL = @strSQL + '   FROM [G_中間棚卸F] AS 棚卸 WITH(NOLOCK) '
	SET @strSQL = @strSQL + @strWhere

	SET @strSQL = @strSQL + ' ) AS 棚卸F'
	SET @strSQL = @strSQL + ''
	SET @strSQL = @strSQL + ' LEFT JOIN [M_企業] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '   ON [M_企業].[企業CD] = 棚卸F.[企業CD] '
	SET @strSQL = @strSQL + ' LEFT JOIN [M_在庫ｺﾝﾄﾛｰﾙ] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '   ON [M_在庫ｺﾝﾄﾛｰﾙ].[企業CD] = 棚卸F.[企業CD] '
	SET @strSQL = @strSQL + ' LEFT JOIN [M_企業食材] WITH(NOLOCK) '
	SET @strSQL = @strSQL + '   ON [M_企業食材].[企業CD] = 棚卸F.[企業CD] '
	SET @strSQL = @strSQL + '  AND [M_企業食材].[企業食材CD] = 棚卸F.[企業食材CD] '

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
