if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_売上更新処理_登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_売上更新処理_登録]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_売上更新処理_登録
/*
	■引数
*/
	@numcKigyoCd						numeric(8,0),	/* 企業CD */
	@numcTenpoCd						numeric(4,0),	/* 店舗CD */
	@strcOldYmd							varchar(10),	/* 旧売上日 */
	@strcNewYmd							varchar(10),	/* 新売上日 */
	@strcUpdCheckTime					varchar(19),	/* 他ユーザ更新チェック用時間 */
	@UserID 							varchar(8),		/* ﾕｰｻﾞID */
	@TimeStump 							varchar(19),	/* 更新日付 */
	@WkSessionId						varchar(20),	/* WKｾｯｼｮﾝID */
	@numcMenuKbn						numeric(1,0)	/* メニュー設定区分 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_売上更新処理_登録
//  機能概要  : 新売上日に妥当な年月日が設定がされている場合、各売上テーブル更新。
//  引数      : 上記参照
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError)	0：正常終了、1：重複ｴﾗｰ、2：他ﾕｰｻﾞ更新ｴﾗｰ
//  備考      : 作業中データの更新日付（WAK_履歴F：引数の更新日付）には '*' + ｾｯｼｮﾝIDが設定
//			  : ※ﾕｰｻﾞID、更新日付は更新しない(調査のため)
//  更新履歴  : Rev 13.3.26 新規作成 by 高木
//            : Rev 13.6.6 by esaki  G_売上出庫対象Fの登録処理を追加
//            : Rev 16.2.26 テーブル追加対応（A_取消ﾚｼｰﾄHF、A_取消ﾚｼｰﾄMF） by 鈴木
//            : Rev 16.12.27 No.16_063 TECPOSでメニュー設定区分正常化対応(s-3) 引数にﾒﾆｭｰ設定区分を追加 by 佐藤
//            : Rev 17.3.24  No.16_083 TECPOS 客層別売上集信対応(s-7) 日別時間別客層2017Fに関する処理を追加 by 八太
//            : Rev 18.2.27  No.17_084 売上日報、金種入力対応(s-812) by 吉村み
//            : Rev 18.7.12  No.18_034 売上データダウンロード項目追加の件②(s-853) by 八太
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------*/
/*  変数定義  */
/*------------*/
DECLARE @varSysDate						varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError						int				/* ｴﾗｰｺｰﾄﾞ */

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

DECLARE @strCheckTableUpdTime			varchar(19)		/* 他ユーザ更新チェック用各テーブル更新日付 */

DECLARE @ret		int

/* add-sta Rev 13.6.6 */
DECLARE @numRowCount					int		/* 更新件数 */
/* add-end Rev 13.6.6 */

/*------------------------*/
/*  売上更新処理（登録）  */
/*------------------------*/

	-- SYSTEM日付取得
	SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')

	-- ■新売上日に妥当な年月日が設定がされている場合、各売上テーブル更新
	IF IsDate(@strcNewYmd) = 1
	BEGIN

		/*
			◆◆◆ 重複判定 ◆◆◆
		*/
		SELECT @intwCnt = COUNT(*) FROM A_日別売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		IF @@error <> 0 GOTO Error_Back
		IF @intwCnt <> 0
		BEGIN
			SET @intError = 1
			GOTO Error_Back
		END

		/*
			◆◆◆ データ更新 ◆◆◆
		*/
		-- １）
		-- 【A_日別ﾁｹｯﾄ売上F】 更新
		UPDATE A_日別ﾁｹｯﾄ売上F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２～５）
		-- 【A_日別ﾒﾆｭｰF】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別ﾒﾆｭｰF
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別ﾒﾆｭｰF、日別時間別ﾒﾆｭｰF、A_日別INOUTﾒﾆｭｰF、A_日別INOUT時間別ﾒﾆｭｰF、A_日別ﾒﾆｭｰﾌﾘｰ集計F】 更新
		execute @ret = PZ_ﾒﾆｭｰ名称付替処理_登録 @numcKigyoCd,@numcTenpoCd,@strcOldYmd,@strcNewYmd,1,@numcMenuKbn
		IF @ret <> 0 GOTO Error_Back

		-- ６）
		-- 【A_日別時間売上F】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別時間売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別時間売上F】 更新
		UPDATE A_日別時間売上F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ７）
		-- 【A_ｻﾝｴﾊﾞｰ会計F】 更新
		UPDATE A_ｻﾝｴﾊﾞｰ会計F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ８）
		-- 【A_ｻﾝｴﾊﾞｰ日報報告F】 更新
		UPDATE A_ｻﾝｴﾊﾞｰ日報報告F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ９）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票HF】 更新
		UPDATE A_ｻﾝｴﾊﾞｰ売上伝票HF SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １０）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票MF】 更新
		UPDATE A_ｻﾝｴﾊﾞｰ売上伝票MF SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １１）
		-- 【A_日別AG売上F】 更新
		UPDATE A_日別AG売上F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １２）
		-- 【A_日別時間別客層F】 更新
		UPDATE A_日別時間別客層F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １２－２）
		-- 【A_日別時間別客層2017F】 更新
		UPDATE A_日別時間別客層2017F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １３）
		-- 【A_日別客層F】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別客層F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別客層F】 更新
		UPDATE A_日別客層F SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- 【A_日別売上F】 ※更新前処理
		--	≪企業情報取得≫
		SELECT @numKessanMm = 決算月,
		       @numKessanDd = 決算日,
		       @strSyuDd    = 週初日,
		       @numSyuWd    = 週初曜日,
		       @numNendoF   = 年度ﾌﾗｸﾞ,
		       @numGetudoF  = 月度ﾌﾗｸﾞ
		  FROM M_企業
		 WHERE 企業CD = @numcKigyoCd
		IF @@error <> 0 GOTO Error_Back

		--	≪月度取得≫
		SET @strGetudo = dbo.fn_GetGetsudo(@strcNewYmd, @numKessanDd, @numGetudoF)

		-- ≪年度取得≫
		SET @numUriNendo = dbo.fn_GetNendo(@strGetudo, @numKessanMm, @numKessanDd, @numNendoF, @numGetudoF)

		-- ≪週CD取得≫
		SET @numSyuCd = dbo.fn_GetWeekCd(@strcNewYmd, @numSyuWd, @strSyuDd, @numKessanMm, @numKessanDd, @numNendoF, @numGetudoF)

		-- ≪曜日区分≫
		SET @numYoubiKbn = DATEPART(weekday, @strcNewYmd)

		-- ≪休日区分取得≫
		SELECT @intwCnt = COUNT(*) FROM M_祝祭日
		 WHERE 年月日 = @strcNewYmd
		IF @@error <> 0 GOTO Error_Back
		IF @intwCnt = 0
			BEGIN
				SET @numKyujituKbn = CASE @numYoubiKbn
										WHEN 7 THEN 1
										WHEN 1 THEN 2
										ELSE 0
									END
			END
		ELSE
			BEGIN
				SET @numKyujituKbn = 2
			END
			
		-- １４）
		-- 【A_日別売上F】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		
		/*
			◆◆◆ 元データ存在チェック ◆◆◆
		*/
		SELECT @intwCnt = COUNT(*) FROM A_日別売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back
		IF @intwCnt = 0
			BEGIN
				SET @intError = 3
				
				-- WAK_履歴F 削除
				DELETE FROM WAK_履歴F 
				WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.旧売上日 = @strcOldYmd
				AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				
				GOTO Error_Back
			END
		
		-- 【A_日別売上F】 更新
		UPDATE A_日別売上F 
		   SET 売上日 = @strcNewYmd, 売上年度 = @numUriNendo,
		       週CD = @numSyuCd, 曜日区分 = @numYoubiKbn, 休日区分 = @numKyujituKbn
		       --ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １５）
		-- 【A_日別売上支払明細F】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別売上支払明細F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別売上支払明細F】 更新
		UPDATE A_日別売上支払明細F SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １６）
		-- 【A_日別値引明細F】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別値引明細F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別値引明細F】 更新
		UPDATE A_日別値引明細F SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １７）
		-- 【A_ｴﾗｰ日別ﾒﾆｭｰF】 更新			
		UPDATE A_ｴﾗｰ日別ﾒﾆｭｰF SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back			 
		
		-- １８）
		-- 【A_日別売上支払明細F2】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別売上支払明細F2
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別売上支払明細F2】 更新
		UPDATE A_日別売上支払明細F2 SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １９）
		-- 【A_日別値引明細F2】
		/*
			◆◆◆ 他ユーザ更新判定 ◆◆◆
		*/
	    SELECT @strCheckTableUpdTime = 更新日付
	      FROM A_日別値引明細F2
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
	    IF @@error <> 0 GOTO Error_Back
		IF @strCheckTableUpdTime > @strcUpdCheckTime
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END
		-- 【A_日別値引明細F2】 更新
		UPDATE A_日別値引明細F2 SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back	
		 
		-- ２０）
		-- 【A_日別ｸﾚｼﾞｯﾄ売上F】 更新
		UPDATE A_日別ｸﾚｼﾞｯﾄ売上F SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back	

		-- ２１）
		-- 【A_日別売上F2】 更新
		UPDATE A_日別売上F2 SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back	

		-- ２２）
		-- 【A_日別INOUT時間売上F】 更新
		UPDATE A_日別INOUT時間売上F SET 売上日 = @strcNewYmd	--, ﾕｰｻﾞID = @UserID, 更新日付 = @varSysDate
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back	

		-- ２３）
		-- 【A_取消ﾚｼｰﾄHF】 更新			
		UPDATE A_取消ﾚｼｰﾄHF SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back		

		-- ２４）
		-- 【A_取消ﾚｼｰﾄMF】 更新			
		UPDATE A_取消ﾚｼｰﾄMF SET 売上日 = @strcNewYmd
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back		

		-- ２５）
		-- A_日報事前入力Fの更新（削除した売上日の合算済み区分を0で更新）
		UPDATE A_日報事前入力F 
		SET 合算済み区分 = 0  --(未合算)
			, ﾕｰｻﾞID = @UserID
			, 更新日付 = @varSysDate
		WHERE 企業CD = @numcKigyoCd
		AND 店舗CD = @numcTenpoCd
		AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２６）
		-- AK_履歴F 他ユーザ更新チェック
	    SELECT @intwCnt = COUNT(*) FROM AK_履歴F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 旧売上日 = @strcOldYmd AND 新売上日 = @strcNewYmd AND 更新日付 >= @strcUpdCheckTime
	    IF @@error <> 0 GOTO Error_Back
		IF @intwCnt <> 0
		BEGIN
			SET @intError = 2
			GOTO Error_Back
		END

		

		SET @numRowCount = 0

		-- AK_履歴F 登録
		SELECT @intwCnt = COUNT(*) FROM AK_履歴F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 旧売上日 = @strcOldYmd AND 新売上日 = @strcNewYmd
		IF @@error <> 0 GOTO Error_Back
		IF @intwCnt = 0
			BEGIN
				INSERT INTO AK_履歴F (企業CD,店舗CD,旧売上日,新売上日,売上額,ﾕｰｻﾞｰID,更新日付)
				 SELECT WAK_履歴F.企業CD,WAK_履歴F.店舗CD,WAK_履歴F.旧売上日,WAK_履歴F.新売上日,WAK_履歴F.売上額,@UserID,@varSysDate 
				  FROM WAK_履歴F
		 			WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.旧売上日 = @strcOldYmd
				  	AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime

				SELECT @numRowCount = @@rowcount + @numRowCount

			END 
		ELSE
			BEGIN
				UPDATE AK_履歴F SET 新売上日 = WAK_履歴F.新売上日,売上額 = WAK_履歴F.売上額,ﾕｰｻﾞｰID = @UserID, 更新日付 = @varSysDate
				FROM AK_履歴F
				INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_履歴F.企業CD
				AND WAK_履歴F.店舗CD = AK_履歴F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_履歴F.旧売上日
				AND WAK_履歴F.新売上日 = AK_履歴F.新売上日
				 WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.旧売上日 = @strcOldYmd
				 AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime

				SELECT @numRowCount = @@rowcount + @numRowCount

			END
		IF @@error <> 0 GOTO Error_Back
			

		IF @numRowCount <> 0
			-- G_売上出庫対象F 登録
			BEGIN
				EXEC PG_売上出庫対象登録 @numcKigyoCd, @numcTenpoCd, @strcOldYmd

				IF @@error <> 0 GOTO Error_Back

				EXEC PG_売上出庫対象登録 @numcKigyoCd, @numcTenpoCd, @strcNewYmd

				IF @@error <> 0 GOTO Error_Back
			END

		
	END

	RETURN 0

/*
	エラー時処理
*/
Error_Back:

	IF @intError = 0
		RETURN @@error
	ELSE
		RETURN @intError
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

