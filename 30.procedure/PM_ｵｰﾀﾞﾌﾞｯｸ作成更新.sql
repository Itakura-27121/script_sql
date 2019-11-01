if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_ｵｰﾀﾞﾌﾞｯｸ作成更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_ｵｰﾀﾞﾌﾞｯｸ作成更新]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE   PROCEDURE PM_ｵｰﾀﾞﾌﾞｯｸ作成更新
	 @KigyouCd int			/* 企業CD */
	,@TenpoCd int			/* 店舗CD */
	,@MeisaiData varchar(250)		/* 仕入先CD（8）・出力区分（1）・改ページ区分（1） */
	,@MeisaiCnt int			/* 明細カウント */
	,@UserID varchar(8)			/* ユーザーＩＤ */
	,@JyokenKbn int			/* 検索条件 1:業態 2:店舗 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PM_ｵｰﾀﾞﾌﾞｯｸWK更新
//  版数	: 002
//  機能概要	:  WM_ｵｰﾀﾞﾌﾞｯｸに新優先順位を更新
//  引数	: 	@KigyouCd 		企業CD
			@TenpoCd 		店舗CD
			@MeisaiData		仕入先CD（8）・出力区分（1）・改ページ区分（1）
			@MeisaiCnt		明細カウント
			@UserID		ユーザーＩＤ
			@JyokenKbn		検索条件 1:業態 2:店舗
//  戻り値	:
//  備考	:
//  更新履歴　: 2001/03/15 	Ver 001 by 大谷
//  　　　　　: 2001/11/21 	Rev 1.1.0 by 高松 業態によるｵｰﾀﾞｰﾌﾞｯｸ登録を可能に
//  　　　　　: 2002/08/12    Rev 1.1.1 by 宮城 業態ｵｰﾀﾞﾌﾞｯｸ出力の初期化
//  　　　　　: 2003/05/13    Rev 3.5.13 by 山村 業態ｵｰﾀﾞﾌﾞｯｸ出力の更新処理の修正(DELETEを仕入先単位)
//  　　　　　: 2003/08/27    Rev 3.8.27 by B4判対応（選択なし） by 藤田
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/
DECLARE @numShiiresakiCd 	numeric(8,0)		/* 仕入先CD */
DECLARE @numShuturyokuKbn 	numeric(1,0)		/* 出力区分 */
DECLARE @numKaipageKbn	 	numeric(1,0)		/* 改ページ区分 */

DECLARE @numIdx int					/* ループカウンタ */
DECLARE @numStart int					/* 開始文字位置 */
DECLARE @varSysDate varchar(19)				/* ｼｽﾃﾑ日付 */


/*------------------*/
/*       処理      	     */
/*------------------*/

BEGIN TRANSACTION	/* トランザクション */

SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @MeisaiCnt
BEGIN

	/* システム日付取得 */
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

	SET @numShiiresakiCd	=CONVERT(numeric,SUBSTRING(@MeisaiData,@numStart,8))	/* 仕入先CD */
	SET @numShuturyokuKbn	=CONVERT(int,SUBSTRING(@MeisaiData,@numStart+8,1))	/* 出力区分 */
	SET @numKaipageKbn	=CONVERT(int,SUBSTRING(@MeisaiData,@numStart+9,1))	/* 改ページ区分 */

	IF @JyokenKbn = 1
	BEGIN
		DELETE
			M_業態ｵｰﾀﾞﾌﾞｯｸ出力
		WHERE
			M_業態ｵｰﾀﾞﾌﾞｯｸ出力.企業CD     		= @KigyouCd
		and 	M_業態ｵｰﾀﾞﾌﾞｯｸ出力.業態CD     		= @TenpoCd
		and 	M_業態ｵｰﾀﾞﾌﾞｯｸ出力.仕入先CD		= @numShiiresakiCd

		INSERT INTO 
			M_業態ｵｰﾀﾞﾌﾞｯｸ出力
		VALUES (
			@KigyouCd,
			@TenpoCd,
			@numShiiresakiCd,
			@numKaipageKbn,
			@numShuturyokuKbn,
			@UserID,
			@varSysDate
		)
	END
	ELSE
	BEGIN
		IF @TenpoCD = 0
		BEGIN
			DELETE
				M_店舗仕入先選択
			WHERE
				M_店舗仕入先選択.企業CD     		= @KigyouCd
			and 	M_店舗仕入先選択.店舗CD     		= @TenpoCd
			and 	M_店舗仕入先選択.仕入先CD		= @numShiiresakiCd
			
			INSERT INTO 
				M_店舗仕入先選択
			VALUES (
				@KigyouCd,
				@TenpoCd,
				@numShiiresakiCd,
				99,
				@numKaipageKbn,
				@numShuturyokuKbn,
				0,
				@UserID,
				@varSysDate
			)
		END
		ELSE
		BEGIN
			UPDATE
				M_店舗仕入先選択
			SET
				M_店舗仕入先選択.OB表改ﾍﾟｰｼﾞ有無	= @numKaipageKbn,
				M_店舗仕入先選択.OB表出力有無		= @numShuturyokuKbn,
				M_店舗仕入先選択.ﾕｰｻﾞID			= @UserID,
				M_店舗仕入先選択.更新日付		= @varSysDate
			WHERE
				M_店舗仕入先選択.企業CD     		= @KigyouCd
			and 	M_店舗仕入先選択.店舗CD     		= @TenpoCd
			and 	M_店舗仕入先選択.仕入先CD		= @numShiiresakiCd
		END
	END

	IF @@error <> 0 GOTO Error_RollBack

	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 10

END



COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

