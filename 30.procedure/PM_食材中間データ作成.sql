if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_食材中間データ作成]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_食材中間データ作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_食材中間データ作成
	 @numKigyoCd	numeric(8,0)	/* 企業CD */
	,@numTenpoCd	numeric(4,0)	/* 店舗CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_食材中間データ作成
 *	機能概要	: 食材検索時に中間テーブルを生成するプロシージャ
 *	引数		: @numKigyoCd : 企業CD
 *				: @numTenpoCd : 店舗CD
 *	戻値		: エラーコード(正常時0)
 *	備考		: 
 *	更新履歴	: Rev 17.10.11 No.17_052 食材マスタの中間テーブル構築(s-768) 新規作成 by 吉村み
 *				: Rev 19.10.09 タイムアウトエラー対応 by 末永
 ************************************************************************/
DECLARE @intError       int             /* ｴﾗｰNO */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
	SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	/* SYSTEM日付取得 */


/*===================
	ﾄﾗﾝｻﾞｸｼｮﾝ開始
===================*/

	BEGIN TRANSACTION	/* トランザクション */

	SELECT
	  * 
	FROM
	  M_食材中間テーブル生成管理 WITH (UPDLOCK, ROWLOCK) 
	WHERE
	  企業CD = @numKigyoCd
	  AND 店舗CD = @numTenpoCd

	/* エラー判別処理 */
	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack


/*===================================
	[TMP_食材_店舗使用食材]の作成
===================================*/

	DELETE 
	FROM
	  TMP_食材_店舗使用食材 
	WHERE
	  企業CD = @numKigyoCd 
	  AND 店舗CD = @numTenpoCd

	/* エラー判別処理 */
	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack

    INSERT INTO TMP_食材_店舗使用食材(
      企業CD
      , 店舗CD
      , 業態CD
      , FC区分
      , 企業食材CD
      , 開始日
      , 終了日
      , 食材ID
      , 食材ID枝番
      , 仕入先CD
      , 自動検品区分
      , 取引終了日
      , 配送区分
      , 配送部門CD
    )
    SELECT
      WK_食材単価.企業CD
      , WK_食材単価.店舗CD
      , WK_食材単価.業態CD
      , WK_食材単価.FC区分
      , WK_食材単価.企業食材CD
      , WK_食材単価.開始日
      , WK_食材単価.終了日
      , WK_食材単価.食材ID
      , WK_食材単価.食材ID枝番
      , ISNULL(M_店舗仕入先選択.仕入先CD, 0) AS 仕入先CD
      , ISNULL(M_店舗仕入先選択.自動検品区分, 0) AS 自動検品区分
      , ISNULL(M_店舗仕入先選択.取引終了日, '9999/99/99') AS 取扱終了日
      , WK_食材単価.配送区分
      , CASE WHEN WK_食材単価.配送区分 = 1 THEN WK_食材単価.配送部門CD_店舗 ELSE WK_食材単価.配送部門CD_特定 END 配送部門CD
    FROM
      ( 
        SELECT DISTINCT
          M_店舗.企業CD
          , M_店舗.店舗CD
          , M_店舗.業態CD
          , M_店舗.FC区分
          , M_食材企業単価一覧.企業食材CD
          , M_食材企業単価一覧.配送区分
		  , IsNull(M_配送店舗設定.配送部門CD, 0) AS 配送部門CD_店舗
          , M_食材企業単価一覧.配送部門CD AS 配送部門CD_特定
          , CASE WHEN M_食材店舗単価一覧.企業CD IS NOT NULL THEN M_食材店舗単価一覧.開始日
    			 WHEN M_食材地区単価一覧.企業CD IS NOT NULL THEN M_食材地区単価一覧.開始日 
                 ELSE M_食材企業単価一覧.開始日 
            END AS 開始日
          , CASE WHEN M_食材店舗単価一覧.企業CD IS NOT NULL THEN M_食材店舗単価一覧.終了日 
    		     WHEN M_食材地区単価一覧.企業CD IS NOT NULL THEN M_食材地区単価一覧.終了日 
                 ELSE M_食材企業単価一覧.終了日 
            END AS 終了日
          , CASE WHEN M_食材店舗単価一覧.企業CD IS NOT NULL THEN M_食材店舗単価一覧.食材ID 
                 WHEN M_食材地区単価一覧.企業CD IS NOT NULL THEN M_食材地区単価一覧.食材ID 
                 ELSE M_食材企業単価一覧.食材ID 
            END AS 食材ID
          , CASE WHEN M_食材店舗単価一覧.企業CD IS NOT NULL THEN M_食材店舗単価一覧.食材ID枝番 
                 WHEN M_食材地区単価一覧.企業CD IS NOT NULL THEN M_食材地区単価一覧.食材ID枝番 
                 ELSE 0 
            END AS 食材ID枝番
          , CASE WHEN M_食材店舗単価一覧.企業CD IS NOT NULL THEN M_食材店舗単価一覧.仕入先CD 
                 WHEN M_食材地区単価一覧.企業CD IS NOT NULL THEN M_食材地区単価一覧.仕入先CD 
                 ELSE M_食材企業単価一覧.仕入先CD 
            END AS 仕入先CD 
        FROM
          M_店舗 WITH (NOLOCK) 
          LEFT JOIN M_配送店舗設定 WITH (NOLOCK) 
			ON M_配送店舗設定.企業CD = M_店舗.企業CD 
            AND M_配送店舗設定.店舗CD = M_店舗.店舗CD 
          INNER JOIN M_食材企業単価一覧 WITH (NOLOCK) 
            ON M_食材企業単価一覧.企業CD = M_店舗.企業CD 
          LEFT JOIN M_食材地区単価一覧 WITH (NOLOCK) 
            ON M_食材地区単価一覧.企業CD = M_店舗.企業CD 
            AND M_食材地区単価一覧.地区CD = M_店舗.地区CD 
            AND M_食材地区単価一覧.企業食材CD = M_食材企業単価一覧.企業食材CD 
          LEFT JOIN M_食材店舗単価一覧 WITH (NOLOCK) 
            ON M_食材店舗単価一覧.企業CD = M_店舗.企業CD 
            AND M_食材店舗単価一覧.店舗CD = M_店舗.店舗CD 
            AND M_食材店舗単価一覧.企業食材CD = M_食材企業単価一覧.企業食材CD
    	WHERE
    	  M_店舗.企業CD = @numKigyoCd
    	  AND M_店舗.店舗CD = @numTenpoCd
      ) WK_食材単価 
      LEFT JOIN M_店舗仕入先選択 WITH (NOLOCK) 
        ON WK_食材単価.食材ID <> 0 
        AND M_店舗仕入先選択.企業CD = WK_食材単価.企業CD 
        AND M_店舗仕入先選択.店舗CD = CASE WHEN WK_食材単価.配送区分 = 1 AND WK_食材単価.配送部門CD_店舗 <> 0 THEN WK_食材単価.配送部門CD_店舗
                                           WHEN WK_食材単価.配送区分 <> 1 AND WK_食材単価.配送部門CD_特定 <> 0 THEN WK_食材単価.配送部門CD_特定
                                           ELSE WK_食材単価.店舗CD 
                                      END 
        AND M_店舗仕入先選択.仕入先CD = WK_食材単価.仕入先CD 
      LEFT JOIN M_使用食材選択 業態使用食材選択 WITH (NOLOCK)
        ON 業態使用食材選択.企業CD = WK_食材単価.企業CD 
        AND 業態使用食材選択.KeyCD = WK_食材単価.業態CD 
        AND 業態使用食材選択.区分 = 0 
        AND 業態使用食材選択.企業食材CD = WK_食材単価.企業食材CD 
      LEFT JOIN M_使用食材選択 店舗使用食材選択 WITH (NOLOCK)
        ON 店舗使用食材選択.企業CD = WK_食材単価.企業CD 
        AND 店舗使用食材選択.KeyCD = WK_食材単価.店舗CD 
        AND 店舗使用食材選択.区分 = 1 
        AND 店舗使用食材選択.企業食材CD = WK_食材単価.企業食材CD 
    WHERE
      ( 
        WK_食材単価.食材ID = 0 
        OR ( 
          WK_食材単価.食材ID <> 0 
          AND M_店舗仕入先選択.企業CD IS NOT NULL
        )
      ) 
      AND 業態使用食材選択.企業CD IS NULL 
      AND 店舗使用食材選択.企業CD IS NULL

	/* エラー判別処理 */
	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack


/*========================================
	[M_食材中間テーブル生成管理]の更新
========================================*/

	UPDATE M_食材中間テーブル生成管理 
	SET
	  生成ﾌﾗｸﾞ = 0
	  , ﾕｰｻﾞID = 'stored'
	  , 更新日付 = @varSysDate 
	WHERE
	  企業CD = @numKigyoCd 
	  AND 店舗CD = @numTenpoCd

	/* エラー判別処理 */
	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_RollBack


/*===================
	ﾄﾗﾝｻﾞｸｼｮﾝ終了
===================*/

	COMMIT TRANSACTION		/* コミット */
	RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN @intError

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
