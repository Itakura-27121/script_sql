if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PB_勤怠ｻﾌﾞ更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PB_勤怠ｻﾌﾞ更新]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PB_勤怠ｻﾌﾞ更新
	 @KigyoCd int				/* 企業CD */
	,@ShainCd int				/* 社員CD */
	,@Nengapi varchar(10)		/* 年月日 */
	,@UserID  varchar(8)		/* ﾕｰｻﾞID */

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PB_勤怠ｻﾌﾞ更新
//  版数		: 001
//  機能概要	: 勤怠ｻﾌﾞ更新処理
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2011/05/10 Rev 11.5.10 by oisi
//  更新履歴　	: Rev 11.8.5 勤務区分取得SQLのバグ修正 by 鈴木
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 共通変数 */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError		int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @varSQL			varchar(2000)	/* SQL */
DECLARE @intResult		int				/* 検索結果 */
DECLARE @varResult		varchar(7)		/* 検索結果 */
DECLARE @TenpoCd		int				/* 店舗CD */

DECLARE @intShainKbn	int				/* 社員区分 */
DECLARE @intKyuyoKbn	int				/* 給与区分 */
DECLARE @intKotsuhiKbn	int				/* 交通費区分 */
DECLARE @intKotsuhiKeijo int			/* 交通費計上 */
DECLARE @intKotsuhi		money			/* 交通費 */
DECLARE @intShime		int				/* 締日 */
DECLARE @intNissu		int				/* 日数 */
DECLARE @intCount1		int				/* カウント1金額 */
DECLARE @intCount2		int				/* カウント2金額 */
DECLARE @intCount3		int				/* カウント3金額 */
DECLARE @intUpdFlg		int				/* 更新ﾌﾗｸﾞ */

	-- 負荷回避の暫定処置としてウィンズジャパン以外は処理対象外とする
	IF @KigyoCd <> 2851003
		RETURN 0

/*------------------------------------------------------*/
/*		社員データ取得									*/
/*------------------------------------------------------*/
	SELECT
		 @TenpoCd = (CASE WHEN 新店舗開始日 > @Nengapi THEN 店舗CD ELSE 新店舗CD END)
		,@intShainKbn = 社員区分
		,@intKyuyoKbn = 給与区分
		,@intKotsuhiKbn = 交通費区分
		,@intKotsuhi = 交通費
	FROM
		M_社員
	WHERE
		企業CD = @KigyoCd
	AND 社員CD = @ShainCd

	IF @TenpoCd IS NULL
		RETURN @@error

/*------------------------------------------------------*/
/*		勤怠データ取得									*/
/*------------------------------------------------------*/
	SELECT
		 @intShime = CASE WHEN @intShainKbn = 0 THEN 締日 ELSE 締日PA END
		,@intKotsuhiKeijo = 交通費計上
	FROM
		M_勤怠基本
	WHERE
		企業CD = @KigyoCd

	IF @TenpoCd IS NULL
		RETURN @@error

/*------------------------------------------------------*/
/*		交通費計算										*/
/*------------------------------------------------------*/
	SET @intResult = 0

	SELECT TOP 1
		@intResult = M_勤怠基本勤務区分設定.種別
	FROM
		B_勤怠F
		INNER JOIN
		M_勤怠基本勤務区分設定
		ON B_勤怠F.勤務区分 = M_勤怠基本勤務区分設定.区分
	WHERE
		M_勤怠基本勤務区分設定.企業CD IN ( 0 , @KigyoCd )
	AND B_勤怠F.企業CD = @KigyoCd
	AND B_勤怠F.社員CD = @ShainCd
	AND B_勤怠F.年月日 = @Nengapi
	ORDER BY
		M_勤怠基本勤務区分設定.企業CD DESC

	IF @@error <> 0
		RETURN @@error

	SELECT
		@intNissu = CASE WHEN DATEPART(d,@Nengapi) > @intShime OR 99 = @intShime
					THEN DATEPART(d,DATEADD(d,-1,LEFT(CONVERT(varchar,DATEADD(m,1,@Nengapi),111),8)+'01'))
					ELSE DATEPART(d,DATEADD(d,-1,LEFT(@Nengapi,8)+'01')) END

	IF @intNissu IS NULL
		RETURN @@error
	IF @intNissu = 0
		RETURN @@error

	IF @intKotsuhiKbn = 0				/* 月単位 */
	BEGIN
		IF @intKotsuhiKeijo = 0			/* 日割 */
			SET @intKotsuhi = ROUND(@intKotsuhi / @intNissu, 0)
		IF @intKotsuhiKeijo = 1			/* 月末一括 */
			SET @intKotsuhi = 0
	END
	ELSE								/* 日単位 */
	BEGIN
		If @intResult = 1				/* 休暇 */
			SET @intKotsuhi = 0
	END

/*------------------------------------------------------*/
/*		カウント金額取得								*/
/*------------------------------------------------------*/
	SELECT TOP 1
		 @intCount1 = B_勤怠F.ｶｳﾝﾄ1 * M_勤怠基本ｶｳﾝﾄ単価設定.ｶｳﾝﾄ1単価
		,@intCount2 = B_勤怠F.ｶｳﾝﾄ2 * M_勤怠基本ｶｳﾝﾄ単価設定.ｶｳﾝﾄ2単価
		,@intCount3 = B_勤怠F.ｶｳﾝﾄ3 * M_勤怠基本ｶｳﾝﾄ単価設定.ｶｳﾝﾄ3単価
	FROM
		B_勤怠F
		INNER JOIN
		M_勤怠基本ｶｳﾝﾄ単価設定
		 ON B_勤怠F.企業CD = M_勤怠基本ｶｳﾝﾄ単価設定.企業CD
	WHERE
		B_勤怠F.企業CD = @KigyoCd
	AND M_勤怠基本ｶｳﾝﾄ単価設定.店舗CD IN ( 0 , @TenpoCd )
	AND B_勤怠F.社員CD = @ShainCd
	AND B_勤怠F.年月日 = @Nengapi
	ORDER BY
		M_勤怠基本ｶｳﾝﾄ単価設定.店舗CD DESC

	IF @@error <> 0
		RETURN @@error


--BEGIN TRANSACTION	/* トランザクション */

	SELECT
		 @intResult = COUNT(*)
	FROM
		B_勤怠ｻﾌﾞF
	WHERE
		企業CD = @KigyoCd
	AND 社員CD = @ShainCd
	AND 年月日 = @Nengapi

	IF @@error <> 0
		GOTO Error_RollBack

	/* 勤怠ｻﾌﾞF更新 */
	SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	/* 処理対象ﾌﾗｸﾞ */
	SET @intUpdFlg = 1
	IF (@intKyuyoKbn <> 0 AND @intKotsuhiKbn = 1)
		SET @intUpdFlg = 0

	IF @intResult = 0
	BEGIN
		INSERT INTO B_勤怠ｻﾌﾞF (
			 企業CD
			,社員CD
			,年月日
			,処理対象ﾌﾗｸﾞ
			,交通費
			,交通費ｻﾌﾞ
			,ｶｳﾝﾄ金額1
			,ｶｳﾝﾄ金額2
			,ｶｳﾝﾄ金額3
			,月給人件費
			,ﾕｰｻﾞID
			,更新日付
		) VALUES (
			 @KigyoCd
			,@ShainCd
			,@Nengapi
			,@intUpdFlg
			,@intKotsuhi
			,@intKotsuhi
			,@intCount1
			,@intCount2
			,@intCount3
			,0
			,@UserID
			,@varSysDate
		)
	END
	ELSE
	BEGIN
		UPDATE B_勤怠ｻﾌﾞF
		SET 
			 処理対象ﾌﾗｸﾞ = @intUpdFlg
			,交通費 = @intKotsuhi
			,交通費ｻﾌﾞ = @intKotsuhi
			,ｶｳﾝﾄ金額1 = @intCount1
			,ｶｳﾝﾄ金額2 = @intCount2
			,ｶｳﾝﾄ金額3 = @intCount3
			,月給人件費 = 0
			,ﾕｰｻﾞID = @UserID
			,更新日付 = @varSysDate
		WHERE
			企業CD = @KigyoCd
		AND 社員CD = @ShainCd
		AND 年月日 = @Nengapi
	END

	IF @@error <> 0
		GOTO Error_RollBack

--COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
--	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN @@error

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

