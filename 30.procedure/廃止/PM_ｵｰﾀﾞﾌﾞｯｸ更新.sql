if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_ｵｰﾀﾞﾌﾞｯｸ更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_ｵｰﾀﾞﾌﾞｯｸ更新]
GO
--SET QUOTED_IDENTIFIER ON 
--GO
--SET ANSI_NULLS ON 
--GO

--CREATE   PROCEDURE PM_ｵｰﾀﾞﾌﾞｯｸ更新
--	 @SessionID varchar(20)		/* ｾｯｼｮﾝＩＤ */
--	,@SysDate varchar(19)		/* 作成日時 */
--	,@KigyouCd int			/* 企業CD */
--	,@TenpoCd int			/* 店舗CD OR 業態CD*/
--	,@HacchuCd int			/* 発注分類 */
--	,@UserID varchar(8)			/* ユーザーＩＤ */
--	,@Jyouken int				/* 検索条件(店舗=0or業態=1) */
--AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PM_ｵｰﾀﾞﾌﾞｯｸ更新
//  版数	: 001
//  機能概要	: M_ｵｰﾀﾞﾌﾞｯｸを更新
//  引数	: 	@SessionID 		ｾｯｼｮﾝＩＤ
			@SysDate		作成日時
			@KigyouCd 		企業CD
			@TenpoCd 		店舗CD
			@HacchuCd 		発注分類CD
			@UserID		ユーザーＩＤ
			@Jyouken		検索条件  by miyagi
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/15 	Ver 001 by 大谷
//		:  2001/04/20	Ver 002 by 山村　削除条件の修正
//  更新履歴　: 2001/11/19 	Ver 1.1.0 by 宮城　検索条件変更に対応 ( "IF(@Jyouken)" 部分)
//  更新履歴　: 2006/11/17 	Ver 6.11.17 by 山村　廃止
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

--SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/

--DECLARE @varSysDate varchar(19)			/* ｼｽﾃﾑ日付 */
--DECLARE @numChkCd 	 numeric(8,0)		/* 存在チェック用CD */


/*------------------*/
/*       処理      	     */
/*------------------*/
--IF (@Jyouken=0)
--BEGIN
	/*  発注分類存在チェック  */
--	SET @numChkCd = NULL
--	SELECT 
--		@numChkCd = 企業CD 
--	FROM 
--		M_発注分類 
--	WHERE 
--		企業CD = @KigyouCd
--	and	店舗CD = @TenpoCd
--	and	発注分類CD = @HacchuCd
	
	
--	IF @numChkCd IS NULL 
--		RETURN 100	
--END
/*---------------------追加2001/11/19------------------------------*/	
--IF(@Jyouken=1)
--BEGIN
	/*  業態発注分類存在チェック  */
--	SET @numChkCd = NULL
--	SELECT 
--		@numChkCd = 企業CD 
--	FROM 
--		M_業態発注分類 
--	WHERE 
--		企業CD = @KigyouCd
--	and	業態CD = @TenpoCd
--	and	発注分類CD = @HacchuCd
	
--	IF @numChkCd IS NULL 
--		RETURN 110
--END 
/*------------------------------ここまで------------------------------*/



--BEGIN TRANSACTION	/* トランザクション */
	
	/* システム日付取得 */
--	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

--IF (@Jyouken=0)
--BEGIN
	/* 削除 ・・修正 2001/04/20 by 山村*/
--	DELETE M_ｵｰﾀﾞﾌﾞｯｸ
--	FROM 
--		M_ｵｰﾀﾞﾌﾞｯｸ INNER JOIN WM_ｵｰﾀﾞﾌﾞｯｸ 
--	ON	WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD=M_ｵｰﾀﾞﾌﾞｯｸ.企業CD 
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD=M_ｵｰﾀﾞﾌﾞｯｸ.店舗CD
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD=M_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.食材CD=M_ｵｰﾀﾞﾌﾞｯｸ.食材CD
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.SESSIONID = @SessionID 
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.作成日時   = @SysDate



	/* 追加 */
--	INSERT INTO 	M_ｵｰﾀﾞﾌﾞｯｸ ( 
--			企業CD, 
--			店舗CD, 
--			発注分類CD, 
--			食材CD, 
--			優先順位, 
--			ﾕｰｻﾞID, 
--			更新日付 )
--	SELECT 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.食材CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.新優先順位, 
--			@UserID, 
--			@varSysDate
--	FROM 
--			WM_ｵｰﾀﾞﾌﾞｯｸ
--	WHERE 	
--			WM_ｵｰﾀﾞﾌﾞｯｸ.SESSIONID = @SessionID 
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.作成日時   = @SysDate
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD   = @KigyouCd
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD   = @TenpoCd
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.選択   = 1

--	IF @@error <> 0 GOTO Error_RollBack
--END

/*--------------------2001/11/20  追加  MIYAGI--------------------*/
--IF (@Jyouken=1)
--BEGIN
	/* 削除 ・・修正 2001/04/20 by 山村*/
--	DELETE M_業態ｵｰﾀﾞﾌﾞｯｸ
--	FROM 
--		M_業態ｵｰﾀﾞﾌﾞｯｸ INNER JOIN WM_ｵｰﾀﾞﾌﾞｯｸ 
--	ON	WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD=M_業態ｵｰﾀﾞﾌﾞｯｸ.企業CD 
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD=M_業態ｵｰﾀﾞﾌﾞｯｸ.業態CD
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD=M_業態ｵｰﾀﾞﾌﾞｯｸ.発注分類CD
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.食材CD=M_業態ｵｰﾀﾞﾌﾞｯｸ.食材CD
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.SESSIONID = @SessionID 
--	and WM_ｵｰﾀﾞﾌﾞｯｸ.作成日時   = @SysDate



	/* 追加 */
--	INSERT INTO 	M_業態ｵｰﾀﾞﾌﾞｯｸ ( 
--			企業CD, 
--			業態CD, 
--			発注分類CD, 
--			食材CD, 
--			優先順位, 
--			ﾕｰｻﾞID, 
--			更新日付 )
--	SELECT 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.発注分類CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.食材CD, 
--			WM_ｵｰﾀﾞﾌﾞｯｸ.新優先順位, 
--			@UserID, 
--			@varSysDate
--	FROM 
--			WM_ｵｰﾀﾞﾌﾞｯｸ
--	WHERE 	
--			WM_ｵｰﾀﾞﾌﾞｯｸ.SESSIONID = @SessionID 
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.作成日時   = @SysDate
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.企業CD   = @KigyouCd
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.店舗CD   = @TenpoCd
--		AND 	WM_ｵｰﾀﾞﾌﾞｯｸ.選択   = 1

--	IF @@error <> 0 GOTO Error_RollBack
--END
/*--------------------------        END        --------------------------*/

--COMMIT TRANSACTION		/* コミット */
--RETURN 0

/* エラー時処理 */
--Error_RollBack:
--	ROLLBACK TRANSACTION	/* ロールバック */

--GO
--SET QUOTED_IDENTIFIER OFF 
--GO
--SET ANSI_NULLS ON 
--GO

