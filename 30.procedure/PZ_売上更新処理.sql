if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_売上更新処理]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_売上更新処理]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_売上更新処理
	@UserID 							varchar(8),		/* ﾕｰｻﾞID */
	@TimeStump 							varchar(19)		/* 更新日付 */
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_売上更新処理
//  機能概要  : 新売上日に妥当な年月日が設定がされている場合、
//            : 各売上テーブル更新・AK_履歴F更新。
//            : 新売上日が'9999/99/99'設定されている(削除)場合、
//            : 各売上テーブル削除・AK_履歴F更新。
//            : 新売上日が''設定されている(未設定)場合、
//            : 処理なし。
//  引数      : ﾕｰｻﾞID(@UserID), 更新日付(@TimeStump)
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError)
//  備考      : 作業中のAK_履歴Fの更新日付には '*' + ｾｯｼｮﾝIDが設定
//            : 2003/03/07 Ver 001 by 不老
//            : 2003/06/06 Rev 3.6.6 by 山村 更新日付、ﾕｰｻﾞIDは更新しないように修正
//            : 2004/11/10 Rev 4.11.10 by 山村 ｻﾝｴﾊﾞｰ対応
//            : 2005/02/09 Rev 5.2.9 by 山村 値引明細対応
//            : 2006/05/16 Rev 6.5.16 by 山村 AG,時間別ﾒﾆｭｰ,客層,時間別客層 対応
//            : 2007/03/12 Rev 7.3.12 by 山村 削除時のバグ修正 
//            : 2008/10/30 Rec 8.10.30 by 大庭 NEC-i連携に伴うA_日別売上支払明細F2,A_日別値引明細F2,A_ｴﾗｰ日別ﾒﾆｭｰFの追加対応
//            : Rev 12.2.15 クレジット集計追加対応 by 土井
//            : Rev 13.2.12 A_日別売上F2集計追加対応 by 土井
//            : Rev 16.2.26 テーブル追加対応（A_取消ﾚｼｰﾄHF、A_取消ﾚｼｰﾄMF） by 鈴木
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------*/
/*  変数定義  */
/*------------*/
DECLARE @varSysDate						varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError						int				/* ｴﾗｰｺｰﾄﾞ */

DECLARE @numcKigyoCd					numeric(8,0)	/* 企業CD */
DECLARE @numcTenpoCd					numeric(4,0)	/* 店舗CD */
DECLARE @strcOldYmd						varchar(10)		/* 旧売上日 */
DECLARE @strcNewYmd						varchar(10)		/* 新売上日 */

DECLARE @intwCnt						int				/* ﾚｺｰﾄﾞ件数 */

DECLARE @numKessanMm					numeric(2,0)	/* 決算月 */
DECLARE @numKessanDd					numeric(2,0)	/* 決算日 */
DECLARE @strSyuDd						varchar(5)		/* 週初日 */
DECLARE @numSyuWd						numeric(1,0)	/* 週初曜日 */
DECLARE @numNendoF						numeric(1,0)	/* 年度ﾌﾗｸﾞ */
DECLARE @numGetudoF						numeric(1,0)	/* 月度ﾌﾗｸﾞ */
DECLARE @strGetudo						varchar(7)		/* 月度 */
DECLARE @numUriNendo					numeric(4,0)	/* 売上年度 */
DECLARE @numSyuCd						numeric(6,0)	/* 週CD */
DECLARE @numYoubiKbn					numeric(1,0)	/* 曜日区分 */
DECLARE @numKyujituKbn					numeric(1,0)	/* 休日区分 */

DECLARE @ret		int

/*----------------*/
/*  売上更新処理  */
/*----------------*/

	-- SYSTEM日付取得
	SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')

	-- AK_履歴Fカーソル定義
	DECLARE csrRireki CURSOR FOR 
		SELECT 企業CD, 店舗CD, 旧売上日, 新売上日
		  FROM AK_履歴F
		 WHERE ﾕｰｻﾞｰID = @UserID AND 更新日付 = @TimeStump

	-- AK_履歴Fカーソルのオープン
	OPEN csrRireki	

	-- AK_履歴Fレコードの初期読込み
	FETCH NEXT FROM csrRireki
		INTO @numcKigyoCd,
		     @numcTenpoCd,
		     @strcOldYmd,
		     @strcNewYmd

	-- トランザクション処理開始
	BEGIN TRANSACTION

	-- カーソルENDまで繰り返し
	WHILE @@FETCH_STATUS = 0
	BEGIN

		-- 新売上日に妥当な年月日が設定がされている場合、各売上テーブル更新
		IF IsDate(@strcNewYmd) = 1
		BEGIN

			-- 重複判定
			SELECT @intwCnt = COUNT(*) FROM A_日別売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
			IF @@error <> 0 GOTO Error_RollBack
			IF @intwCnt <> 0
			BEGIN
				SET @intError = 1
				GOTO Error_RollBack
			END

			-- A_日別ﾁｹｯﾄ売上F 更新
			UPDATE A_日別ﾁｹｯﾄ売上F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別ﾒﾆｭｰF 更新
			execute @ret = PZ_ﾒﾆｭｰ名称付替処理 @numcKigyoCd,@numcTenpoCd,@strcOldYmd,@strcNewYmd,1
			IF @ret <> 0 GOTO Error_RollBack

			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間売上F 更新
			UPDATE A_日別時間売上F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ会計F 更新
			UPDATE A_ｻﾝｴﾊﾞｰ会計F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ日報報告F 更新
			UPDATE A_ｻﾝｴﾊﾞｰ日報報告F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ売上伝票HF 更新
			UPDATE A_ｻﾝｴﾊﾞｰ売上伝票HF SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ売上伝票MF 更新
			UPDATE A_ｻﾝｴﾊﾞｰ売上伝票MF SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別AG売上F 登録
			UPDATE A_日別AG売上F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間別客層F 登録
			UPDATE A_日別時間別客層F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別客層F 登録
			UPDATE A_日別客層F SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上F 更新前処理(企業情報取得)
			SELECT @numKessanMm = 決算月,
			       @numKessanDd = 決算日,
			       @strSyuDd    = 週初日,
			       @numSyuWd    = 週初曜日,
			       @numNendoF   = 年度ﾌﾗｸﾞ,
			       @numGetudoF  = 月度ﾌﾗｸﾞ
			  FROM M_企業
			 WHERE 企業CD = @numcKigyoCd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上F 更新前処理(月度取得)
			SET @strGetudo = dbo.fn_GetGetsudo(@strcNewYmd, @numKessanDd, @numGetudoF)

			-- A_日別売上F 更新前処理(年度取得)
			SET @numUriNendo = dbo.fn_GetNendo(@strGetudo, @numKessanMm, @numKessanDd, @numNendoF, @numGetudoF)

			-- A_日別売上F 更新前処理(週CD取得)
			SET @numSyuCd = dbo.fn_GetWeekCd(@strcNewYmd, @numSyuWd, @strSyuDd, @numKessanMm, @numKessanDd, @numNendoF, @numGetudoF)

			-- A_日別売上F 更新前処理(曜日区分)
			SET @numYoubiKbn = DATEPART(weekday, @strcNewYmd)

			-- A_日別売上F 更新前処理(休日区分取得)
			SELECT @intwCnt = COUNT(*) FROM M_祝祭日
			 WHERE 年月日 = @strcNewYmd
			IF @@error <> 0 GOTO Error_RollBack
			IF @intwCnt = 0
				SET @numKyujituKbn = CASE @numYoubiKbn
										WHEN 7 THEN 1
										WHEN 1 THEN 2
										ELSE 0
									END
			ELSE
				SET @numKyujituKbn = 2

			-- A_日別売上F 更新
			UPDATE A_日別売上F 
			   SET 売上日 = @strcNewYmd, 売上年度 = @numUriNendo,
			       週CD = @numSyuCd, 曜日区分 = @numYoubiKbn, 休日区分 = @numKyujituKbn,
			       ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上支払明細F 更新
			UPDATE A_日別売上支払明細F SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別値引明細F 更新
			UPDATE A_日別値引明細F SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｴﾗｰ日別ﾒﾆｭｰF 更新			
			UPDATE A_ｴﾗｰ日別ﾒﾆｭｰF SET 売上日 = @strcNewYmd
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack			 
			
			-- A_日別売上支払明細F2 更新
			UPDATE A_日別売上支払明細F2 SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別値引明細F2 更新
			UPDATE A_日別値引明細F2 SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack	

			-- A_日別ｸﾚｼﾞｯﾄ売上F 更新
			UPDATE A_日別ｸﾚｼﾞｯﾄ売上F SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack	

			-- A_日別売上F2 更新
			UPDATE A_日別売上F2 SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_取消ﾚｼｰﾄHF 更新
			UPDATE A_取消ﾚｼｰﾄHF SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_取消ﾚｼｰﾄMF 更新
			UPDATE A_取消ﾚｼｰﾄMF SET 売上日 = @strcNewYmd, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack	

		END

		-- 新売上日が'9999/99/99'設定されている(削除)場合、各売上テーブル削除
		IF @strcNewYmd = '9999/99/99'
		BEGIN

			-- A_日別ﾁｹｯﾄ売上F 削除
			DELETE FROM A_日別ﾁｹｯﾄ売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別ﾒﾆｭｰF 削除
			DELETE FROM A_日別ﾒﾆｭｰF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間売上F 削除
			DELETE FROM A_日別時間売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上F 削除
			DELETE FROM A_日別売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上支払明細F 削除
			DELETE FROM A_日別売上支払明細F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別値引明細F 削除
			DELETE FROM A_日別値引明細F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別AG売上F 削除
			DELETE FROM A_日別AG売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間別客層F 削除
			DELETE FROM A_日別時間別客層F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別客層F 削除
			DELETE FROM A_日別客層F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間別ﾒﾆｭｰF 削除
			DELETE FROM A_日別時間別ﾒﾆｭｰF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ会計F 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ会計F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ日報報告F 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ日報報告F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ売上伝票HF 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ売上伝票MF 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｴﾗｰ日別ﾒﾆｭｰF 削除
			DELETE FROM A_ｴﾗｰ日別ﾒﾆｭｰF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack
			
			-- A_日別売上支払明細F2 削除
			DELETE FROM A_日別売上支払明細F2
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別値引明細F2 削除
			DELETE FROM A_日別値引明細F2
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別ｸﾚｼﾞｯﾄ売上F 削除
			DELETE FROM A_日別ｸﾚｼﾞｯﾄ売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上F2 削除
			DELETE FROM A_日別売上F2
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_取消ﾚｼｰﾄHF 削除
			DELETE FROM A_取消ﾚｼｰﾄHF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_取消ﾚｼｰﾄMF 削除
			DELETE FROM A_取消ﾚｼｰﾄMF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

		END

		-- 新売上日が設定されている場合、AK_履歴F更新
		IF @strcNewYmd <> ''
		BEGIN

			-- AK_履歴F 更新
			UPDATE AK_履歴F SET ﾕｰｻﾞｰID = @UserID, 更新日付 = @varSysDate
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 旧売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack
		END

		/* AK_履歴Fレコードの読込み */
		FETCH NEXT FROM csrRireki
			INTO @numcKigyoCd,
			     @numcTenpoCd,
			     @strcOldYmd,
			     @strcNewYmd
	END

	-- AK_履歴Fカーソルを閉じる
	CLOSE csrRireki

	-- AK_履歴Fカーソルを削除
	DEALLOCATE csrRireki

	-- コミット
	COMMIT TRANSACTION
	
	RETURN 0

/* エラー時処理 */
Error_RollBack:

	-- ロールバック
	ROLLBACK TRANSACTION

	IF @intError = 0
		RETURN @@error
	ELSE
		RETURN @intError
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

