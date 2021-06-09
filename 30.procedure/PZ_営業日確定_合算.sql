if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_営業日確定_合算]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_営業日確定_合算]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_営業日確定_合算
--◆◆◆◆◆引数(始)◆◆◆◆◆
	@numcKigyoCd					numeric(8,0),		/* 企業CD */
	@numcTenpoCd					numeric(4,0),		/* 店舗CD */
	@strcOldYmd						varchar(10),		/* 旧売上日 */
	@strcNewYmd						varchar(10),		/* 新売上日 */
	@strcUpdCheckTime				varchar(19),		/* 他ユーザ更新チェック用時間 */
	@UserID 						varchar(8),			/* ﾕｰｻﾞID */
	@TimeStump 						varchar(19),		/* 更新日付 */
	@WkSessionId					varchar(20),		/* WKｾｯｼｮﾝID */
	@numcMenuKbn					numeric(1,0)		/* メニュー設定区分 */
	
--◆◆◆◆◆引数(終)◆◆◆◆◆
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_営業日確定_合算
//  版数      : 001
//  機能概要  : 新売上日に妥当な年月日が設定がされている場合、
//            : 各売上テーブル登録・各売上保留テーブル削除・AK_履歴F更新。
//            : 新売上日が'9999/99/99'設定されている(削除)場合、
//            : 各売上保留テーブル削除・AK_履歴F更新。
//            : 新売上日が''設定されている場合、処理なし。
//  引数      : 上記
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError 1:重複 2:他ユーザ更新)
//  備考      : 作業中のWAK_履歴Fの更新日付には '*' + ｾｯｼｮﾝIDが設定
//  更新履歴  : Rev 13.3.19  by tamura
//            : Rev 13.6.6   by esaki  G_売上出庫対象Fの登録処理を追加
//            : Rev 16.2.26  テーブル追加対応（A_取消ﾚｼｰﾄHF、A_取消ﾚｼｰﾄMF）、項目追加対応（A_日別売上F2） by 鈴木
//            : Rev 16.12.27 No.16_063 TECPOSでメニュー設定区分正常化対応(s-3) 引数にﾒﾆｭｰ設定区分を追加 by 佐藤
//            : Rev 17.3.24  No.16_083 TECPOS 客層別売上集信対応(s-7) 日別時間別客層2017Fに関する処理を追加 by 八太
//            : Rev 18.1.19  No.17_084 売上日報、金種入力対応(s-812) by 吉村み
//            : Rev 18.4.12  No.18_019 売上データダウンロード項目追加の件(s-843) by 藤本
//            : Rev 18.7.12  No.18_034 売上データダウンロード項目追加の件②(s-853) by 八太
//            : Rev 19.7.29  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
//            : Rev 21.6.8   No.208 NEC集信売上区分取込処理拡張の件（s-1087） by 倉元
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------*/
/*  変数定義  */
/*------------*/
DECLARE @varSysDate						varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError						int				/* ｴﾗｰｺｰﾄﾞ */

DECLARE @strCheckTableUpdTime			varchar(19)		/* 他ユーザ更新チェック用各テーブル更新日付 */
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

DECLARE @numMenuSetteiKbn				numeric(1,0)	/* ﾒﾆｭｰ設定区分 (0:ﾛｰｶﾙ優先、1:ｻｰﾊﾞ優先) */
DECLARE @intFlg							int				/* ﾌﾗｸﾞ*/

DECLARE @ret		int

/* add-sta Rev 13.6.6 */
DECLARE @numRowCount					int				/* 更新件数 */
DECLARE @numKigyoCdUriage				numeric(8,0)	/* 企業CD(フェッチ用) */ 
DECLARE @numTenpoCdUriage				numeric(4,0)	/* 店舗CD(フェッチ用) */ 
DECLARE @strYmdUriageUriage				varchar(10)		/* 売上日(フェッチ用) */ 
/* add-end Rev 13.6.6 */

/*------------*/
/* 営業日確定 */
/*------------*/

	-- SYSTEM日付取得
	SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')
	
	SET @ret = 0

		-- 新売上日に妥当な年月日が設定がされている場合、各売上テーブル登録更新
		IF IsDate(@strcNewYmd) = 1
		BEGIN
			SET @numMenuSetteiKbn = 0
			SELECT @numMenuSetteiKbn = ﾒﾆｭｰ設定区分
			 FROM M_企業修正
			 WHERE 企業CD = @numcKigyoCd
			 IF @@error <> 0 GOTO Error_Back

		/*
			◆◆◆ データ更新 ◆◆◆
			【処理の流れ】
			０他のユーザ更新チェック
			①新売上日の実績データが存在するか確認
			②①にてデータが存在しない場合：登録処理
			③①にてデータが存在する場合：更新処理
			　※WAK_履歴Fにて新売上日が@strcNewYmdで、処理ﾌﾗｸﾞ=1(合算)となるデータから
			　　合算対象のデータを取得する
			　-1　実績データが存在する場合は、上記と対象の実績データとの集計値
			　-2　実績データが存在しない場合は、insert処理
		*/
		
			-- ◆◆◆◆◆A_日別ﾁｹｯﾄ売上F◆◆◆◆◆			
			--① A_日別ﾁｹｯﾄ売上F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別ﾁｹｯﾄ売上F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
		     
			IF @intwCnt = 0
				BEGIN
					--② A_日別ﾁｹｯﾄ売上F 登録 （登録時 または 合算時反映先データがない場合）
					INSERT INTO A_日別ﾁｹｯﾄ売上F
						SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD, @strcNewYmd
						,AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD,AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称
						,WK_SUM_AK_日別ﾁｹｯﾄ売上F.件数,WK_SUM_AK_日別ﾁｹｯﾄ売上F.金額 
						, @UserID, @varSysDate
						FROM AK_日別ﾁｹｯﾄ売上F
						INNER JOIN
						(
							SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,MAX(売上日) AS MAX売上日,ﾁｹｯﾄCD 
							FROM AK_日別ﾁｹｯﾄ売上F
						      INNER JOIN WAK_履歴F
						      ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
							GROUP BY AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
						) AS WK_TICKETNM
						ON AK_日別ﾁｹｯﾄ売上F.企業CD = WK_TICKETNM.企業CD
						AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WK_TICKETNM.店舗CD
						AND AK_日別ﾁｹｯﾄ売上F.売上日 = WK_TICKETNM.MAX売上日
						AND AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_TICKETNM.ﾁｹｯﾄCD
						INNER JOIN 
						(
							SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD,SUM(件数) AS 件数,SUM(金額) AS 金額 
							FROM AK_日別ﾁｹｯﾄ売上F
						      INNER JOIN WAK_履歴F
						      ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
							GROUP BY AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
						) AS WK_SUM_AK_日別ﾁｹｯﾄ売上F
						ON AK_日別ﾁｹｯﾄ売上F.企業CD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.企業CD
						AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.店舗CD
						AND AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別ﾁｹｯﾄ売上F 更新
					UPDATE A_日別ﾁｹｯﾄ売上F SET 
					A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称 = (CASE WHEN A_日別ﾁｹｯﾄ売上F.売上日 > WK_AK_日別ﾁｹｯﾄ売上F.MAX売上日 THEN A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称 ELSE WK_AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称 END),
					A_日別ﾁｹｯﾄ売上F.件数 = (A_日別ﾁｹｯﾄ売上F.件数 + WK_AK_日別ﾁｹｯﾄ売上F.件数),
					A_日別ﾁｹｯﾄ売上F.金額 = (A_日別ﾁｹｯﾄ売上F.金額 + WK_AK_日別ﾁｹｯﾄ売上F.金額),
					A_日別ﾁｹｯﾄ売上F.ﾕｰｻﾞID = @UserID,
					A_日別ﾁｹｯﾄ売上F.更新日付 = @varSysDate
					FROM A_日別ﾁｹｯﾄ売上F 
					INNER JOIN 
					(
						SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,WK_TICKETNM.MAX売上日
						,AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD,AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称,WK_SUM_AK_日別ﾁｹｯﾄ売上F.件数,WK_SUM_AK_日別ﾁｹｯﾄ売上F.金額 
						FROM AK_日別ﾁｹｯﾄ売上F
						INNER JOIN
						(
							SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,MAX(売上日) AS MAX売上日,ﾁｹｯﾄCD 
							FROM AK_日別ﾁｹｯﾄ売上F
						      INNER JOIN WAK_履歴F
						      ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
							GROUP BY AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
					) AS WK_TICKETNM
					ON AK_日別ﾁｹｯﾄ売上F.企業CD = WK_TICKETNM.企業CD
					AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WK_TICKETNM.店舗CD
					AND AK_日別ﾁｹｯﾄ売上F.売上日 = WK_TICKETNM.MAX売上日
					AND AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_TICKETNM.ﾁｹｯﾄCD
					INNER JOIN 
					(
						SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD,SUM(件数) AS 件数,SUM(金額) AS 金額 
						FROM AK_日別ﾁｹｯﾄ売上F
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
						GROUP BY AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
					) AS WK_SUM_AK_日別ﾁｹｯﾄ売上F
					ON AK_日別ﾁｹｯﾄ売上F.企業CD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.企業CD
					AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.店舗CD
					AND AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					) AS WK_AK_日別ﾁｹｯﾄ売上F
					ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_AK_日別ﾁｹｯﾄ売上F.企業CD
					AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_AK_日別ﾁｹｯﾄ売上F.店舗CD
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd AND A_日別ﾁｹｯﾄ売上F.売上日 = @strcNewYmd 
					IF @@error <> 0 GOTO Error_Back

					--③-2 反映先データにないチケットCDが存在する場合は登録
					INSERT INTO A_日別ﾁｹｯﾄ売上F
						SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD, @strcNewYmd
						,AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD,AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称
						,WK_SUM_AK_日別ﾁｹｯﾄ売上F.件数,WK_SUM_AK_日別ﾁｹｯﾄ売上F.金額 
						, @UserID, @varSysDate
						FROM AK_日別ﾁｹｯﾄ売上F
						INNER JOIN
						(
							SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,MAX(売上日) AS MAX売上日,ﾁｹｯﾄCD 
							FROM AK_日別ﾁｹｯﾄ売上F
						      INNER JOIN WAK_履歴F
						      ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
							GROUP BY AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
						) AS WK_TICKETNM
						ON AK_日別ﾁｹｯﾄ売上F.企業CD = WK_TICKETNM.企業CD
						AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WK_TICKETNM.店舗CD
						AND AK_日別ﾁｹｯﾄ売上F.売上日 = WK_TICKETNM.MAX売上日
						AND AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_TICKETNM.ﾁｹｯﾄCD
						INNER JOIN 
						(
							SELECT AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD,SUM(件数) AS 件数,SUM(金額) AS 金額 
							FROM AK_日別ﾁｹｯﾄ売上F
						      INNER JOIN WAK_履歴F
						      ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
							GROUP BY AK_日別ﾁｹｯﾄ売上F.企業CD,AK_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
						) AS WK_SUM_AK_日別ﾁｹｯﾄ売上F
						ON AK_日別ﾁｹｯﾄ売上F.企業CD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.企業CD
						AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.店舗CD
						AND AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_SUM_AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					WHERE NOT EXISTS 
					(SELECT * FROM A_日別ﾁｹｯﾄ売上F 
					WHERE A_日別ﾁｹｯﾄ売上F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD 
					AND A_日別ﾁｹｯﾄ売上F.店舗CD =  AK_日別ﾁｹｯﾄ売上F.店舗CD 
					AND A_日別ﾁｹｯﾄ売上F.売上日 = @strcNewYmd
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD =  AK_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					)
				END
		
	
			-- ◆◆◆◆◆A_日別ﾒﾆｭｰF,A_日別時間別ﾒﾆｭｰF,A_日別ﾒﾆｭｰﾌﾘｰ集計F◆◆◆◆◆
			-- A_日別ﾒﾆｭｰF 他ユーザチェック
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別ﾒﾆｭｰF
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			-- A_日別ﾒﾆｭｰF,A_日別時間別ﾒﾆｭｰF,A_日別ﾒﾆｭｰﾌﾘｰ集計 登録
			execute @ret=PZ_ﾒﾆｭｰ名称付替処理_合算 @numcKigyoCd,@numcTenpoCd,@strcOldYmd,@strcNewYmd,0,@UserID, @TimeStump,@strcUpdCheckTime, @WkSessionId,@numcMenuKbn
			IF @ret <> 0 GOTO Error_Back

			IF @@error <> 0 GOTO Error_Back
		
		
			-- ◆◆◆◆◆A_日別時間売上F◆◆◆◆◆
			--０ 【A_日別時間売上F】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別時間売上F
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			--① A_日別時間売上F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別時間売上F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別時間売上F 登録
					INSERT INTO A_日別時間売上F
					    SELECT AK_日別時間売上F.企業CD, AK_日別時間売上F.店舗CD, @strcNewYmd,
					           時間, 分, SUM(O組数) AS O組数,SUM(O客数) AS O客数,SUM(O金額) AS O金額,SUM(S組数) AS S組数,SUM(S客数) AS S客数,SUM(S金額) AS S金額, @UserID, @varSysDate
					      FROM AK_日別時間売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間売上F.企業CD = @numcKigyoCd AND AK_日別時間売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間売上F.企業CD ,AK_日別時間売上F.店舗CD, WAK_履歴F.新売上日 ,AK_日別時間売上F.時間 ,AK_日別時間売上F.分
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別時間売上F 更新
					UPDATE A_日別時間売上F SET 
					A_日別時間売上F.O組数 = (A_日別時間売上F.O組数 + WK_AK_日別時間売上F.O組数), 
					A_日別時間売上F.O客数 = (A_日別時間売上F.O客数 + WK_AK_日別時間売上F.O客数), 
					A_日別時間売上F.O金額 = (A_日別時間売上F.O金額 + WK_AK_日別時間売上F.O金額), 
					A_日別時間売上F.S組数 = (A_日別時間売上F.S組数 + WK_AK_日別時間売上F.S組数), 
					A_日別時間売上F.S客数 = (A_日別時間売上F.S客数 + WK_AK_日別時間売上F.S客数), 
					A_日別時間売上F.S金額 = (A_日別時間売上F.S金額 + WK_AK_日別時間売上F.S金額), 
					ﾕｰｻﾞID = @UserID,
					更新日付 = @varSysDate
					FROM A_日別時間売上F
					INNER JOIN 
					(
					    SELECT AK_日別時間売上F.企業CD, AK_日別時間売上F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           時間, 分, SUM(O組数) AS O組数,SUM(O客数) AS O客数,SUM(O金額) AS O金額,SUM(S組数) AS S組数,SUM(S客数) AS S客数,SUM(S金額) AS S金額
					      FROM AK_日別時間売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間売上F.企業CD = @numcKigyoCd AND AK_日別時間売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間売上F.企業CD ,AK_日別時間売上F.店舗CD, WAK_履歴F.新売上日 ,AK_日別時間売上F.時間 ,AK_日別時間売上F.分
					) AS WK_AK_日別時間売上F
					ON A_日別時間売上F.企業CD  =  WK_AK_日別時間売上F.企業CD
					AND A_日別時間売上F.店舗CD  =  WK_AK_日別時間売上F.店舗CD
					AND A_日別時間売上F.売上日  =  WK_AK_日別時間売上F.売上日
					AND A_日別時間売上F.時間  =  WK_AK_日別時間売上F.時間
					AND A_日別時間売上F.分  =  WK_AK_日別時間売上F.分
					WHERE A_日別時間売上F.企業CD = @numcKigyoCd AND A_日別時間売上F.店舗CD = @numcTenpoCd AND A_日別時間売上F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録					
					INSERT INTO A_日別時間売上F
					    SELECT 企業CD, 店舗CD, @strcNewYmd,
					           時間, 分, O組数, O客数, O金額, S組数, S客数, S金額, @UserID, @varSysDate
					      FROM 
					(
					    SELECT AK_日別時間売上F.企業CD, AK_日別時間売上F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           時間, 分, SUM(O組数) AS O組数,SUM(O客数) AS O客数,SUM(O金額) AS O金額,SUM(S組数) AS S組数,SUM(S客数) AS S客数,SUM(S金額) AS S金額
					      FROM AK_日別時間売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間売上F.企業CD = @numcKigyoCd AND AK_日別時間売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間売上F.企業CD ,AK_日別時間売上F.店舗CD, WAK_履歴F.新売上日 ,AK_日別時間売上F.時間 ,AK_日別時間売上F.分
					) AS WK_AK_日別時間売上F
					    WHERE NOT EXISTS 
						(SELECT * FROM A_日別時間売上F 
						WHERE A_日別時間売上F.企業CD  =  WK_AK_日別時間売上F.企業CD
						AND A_日別時間売上F.店舗CD  =  WK_AK_日別時間売上F.店舗CD
						AND A_日別時間売上F.売上日 = WK_AK_日別時間売上F.売上日
						AND A_日別時間売上F.時間  =  WK_AK_日別時間売上F.時間
						AND A_日別時間売上F.分  =  WK_AK_日別時間売上F.分
						)
					IF @@error <> 0 GOTO Error_Back
				END

			-- ◆◆◆◆◆A_ｻﾝｴﾊﾞｰ会計F◆◆◆◆◆			
			--① A_ｻﾝｴﾊﾞｰ会計F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_ｻﾝｴﾊﾞｰ会計F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
		     
			IF @intwCnt = 0
				BEGIN
					--② A_ｻﾝｴﾊﾞｰ会計F 登録
					INSERT INTO A_ｻﾝｴﾊﾞｰ会計F
					    SELECT WK_AK_ｻﾝｴﾊﾞｰ会計F.企業CD, WK_AK_ｻﾝｴﾊﾞｰ会計F.店舗CD, @strcNewYmd, WK_AK_ｻﾝｴﾊﾞｰ会計F.送料, WK_SYAIN.社員CD, @UserID, @varSysDate
					    FROM 
					    (SELECT AK_ｻﾝｴﾊﾞｰ会計F.企業CD, AK_ｻﾝｴﾊﾞｰ会計F.店舗CD, SUM(送料) AS 送料
					      FROM AK_ｻﾝｴﾊﾞｰ会計F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ会計F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｻﾝｴﾊﾞｰ会計F.企業CD ,AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
					    ) AS WK_AK_ｻﾝｴﾊﾞｰ会計F
					    LEFT JOIN 
					    (SELECT AK_ｻﾝｴﾊﾞｰ会計F.企業CD, AK_ｻﾝｴﾊﾞｰ会計F.店舗CD, 社員CD
					    FROM AK_ｻﾝｴﾊﾞｰ会計F
					    WHERE AK_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
					    AND 売上日 = 
					    	(SELECT MAX(旧売上日) FROM WAK_履歴F 
					    	INNER JOIN AK_ｻﾝｴﾊﾞｰ会計F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ会計F.売上日
					    	WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND 新売上日 = @strcNewYmd AND 処理ﾌﾗｸﾞ = 1
					    	AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					    	)				    
					    ) AS WK_SYAIN
					    ON WK_AK_ｻﾝｴﾊﾞｰ会計F.企業CD = WK_SYAIN.企業CD
					    AND WK_AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = WK_SYAIN.店舗CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_ｻﾝｴﾊﾞｰ会計F 更新
					UPDATE A_ｻﾝｴﾊﾞｰ会計F SET
					A_ｻﾝｴﾊﾞｰ会計F.送料 = (A_ｻﾝｴﾊﾞｰ会計F.送料 + WK_AK_ｻﾝｴﾊﾞｰ会計F.送料),
					A_ｻﾝｴﾊﾞｰ会計F.社員CD = (CASE WHEN A_ｻﾝｴﾊﾞｰ会計F.売上日 > WK_SYAIN.売上日 THEN A_ｻﾝｴﾊﾞｰ会計F.社員CD ELSE WK_SYAIN.社員CD END),
					A_ｻﾝｴﾊﾞｰ会計F.ﾕｰｻﾞID = @UserID,
					A_ｻﾝｴﾊﾞｰ会計F.更新日付 = @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ会計F
					INNER JOIN 
					    (SELECT AK_ｻﾝｴﾊﾞｰ会計F.企業CD, AK_ｻﾝｴﾊﾞｰ会計F.店舗CD,SUM(送料) AS 送料
					      FROM AK_ｻﾝｴﾊﾞｰ会計F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ会計F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｻﾝｴﾊﾞｰ会計F.企業CD ,AK_ｻﾝｴﾊﾞｰ会計F.店舗CD,WAK_履歴F.新売上日
					    ) AS WK_AK_ｻﾝｴﾊﾞｰ会計F
					ON A_ｻﾝｴﾊﾞｰ会計F.企業CD = WK_AK_ｻﾝｴﾊﾞｰ会計F.企業CD
					AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = WK_AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
				    LEFT JOIN 
				    (SELECT AK_ｻﾝｴﾊﾞｰ会計F.企業CD, AK_ｻﾝｴﾊﾞｰ会計F.売上日,AK_ｻﾝｴﾊﾞｰ会計F.店舗CD, 社員CD
				    FROM AK_ｻﾝｴﾊﾞｰ会計F
				    WHERE AK_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
				    AND 売上日 = 
					    	(SELECT MAX(旧売上日) FROM WAK_履歴F 
					    	INNER JOIN AK_ｻﾝｴﾊﾞｰ会計F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ会計F.売上日
					    	WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND 新売上日 = @strcNewYmd AND 処理ﾌﾗｸﾞ = 1
					    	AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					    	)				    
				    ) AS WK_SYAIN
				    ON WK_AK_ｻﾝｴﾊﾞｰ会計F.企業CD = WK_SYAIN.企業CD
				    AND WK_AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = WK_SYAIN.店舗CD				    
					WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd AND A_ｻﾝｴﾊﾞｰ会計F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END



			-- ◆◆◆◆◆A_ｻﾝｴﾊﾞｰ日報報告F◆◆◆◆◆			
			--① A_ｻﾝｴﾊﾞｰ日報報告 データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_ｻﾝｴﾊﾞｰ日報報告F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_ｻﾝｴﾊﾞｰ日報報告F 登録
					INSERT INTO A_ｻﾝｴﾊﾞｰ日報報告F
					    SELECT AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD, AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, @strcNewYmd, 
					           SUM(ｺｰﾋｰﾁｹｯﾄ販売枚数) AS ｺｰﾋｰﾁｹｯﾄ販売枚数, SUM(ｺｰﾋｰﾁｹｯﾄ回収枚数) AS ｺｰﾋｰﾁｹｯﾄ回収枚数, SUM(DMﾁｹｯﾄ回収枚数) AS DMﾁｹｯﾄ回収枚数
					           , SUM(別注ｷﾞﾌﾄｾｯﾄ数) AS 別注ｷﾞﾌﾄｾｯﾄ数, SUM(別注ｷﾞﾌﾄ金額) AS 別注ｷﾞﾌﾄ金額,SUM(無料試飲券回収枚数) AS 無料試飲券回収枚数,SUM(その他販促券回収枚数) AS その他販促券回収枚数
					           ,@UserID, @varSysDate
					      FROM AK_ｻﾝｴﾊﾞｰ日報報告F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ日報報告F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD, AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_ｻﾝｴﾊﾞｰ日報報告F 更新
					UPDATE A_ｻﾝｴﾊﾞｰ日報報告F SET
					A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数 = (A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数),
					A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数 = (A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数),
					A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数 = (A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数),
					A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数 = (A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数),
					A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額 = (A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額),
					A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数 = (A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数),
					A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数 = (A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数 + WK_AK_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数),
					A_ｻﾝｴﾊﾞｰ日報報告F.ﾕｰｻﾞID = @UserID,
					A_ｻﾝｴﾊﾞｰ日報報告F.更新日付 = @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ日報報告F
					INNER JOIN 
					(
					    SELECT AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD, AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					           SUM(ｺｰﾋｰﾁｹｯﾄ販売枚数) AS ｺｰﾋｰﾁｹｯﾄ販売枚数, SUM(ｺｰﾋｰﾁｹｯﾄ回収枚数) AS ｺｰﾋｰﾁｹｯﾄ回収枚数, SUM(DMﾁｹｯﾄ回収枚数) AS DMﾁｹｯﾄ回収枚数
					           , SUM(別注ｷﾞﾌﾄｾｯﾄ数) AS 別注ｷﾞﾌﾄｾｯﾄ数, SUM(別注ｷﾞﾌﾄ金額) AS 別注ｷﾞﾌﾄ金額,SUM(無料試飲券回収枚数) AS 無料試飲券回収枚数,SUM(その他販促券回収枚数) AS その他販促券回収枚数
					      FROM AK_ｻﾝｴﾊﾞｰ日報報告F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ日報報告F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD, AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, WAK_履歴F.新売上日
					) AS WK_AK_ｻﾝｴﾊﾞｰ日報報告F
					ON A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = WK_AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD
					AND A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = WK_AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
					AND A_ｻﾝｴﾊﾞｰ日報報告F.売上日 = WK_AK_ｻﾝｴﾊﾞｰ日報報告F.売上日
					WHERE A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd AND A_ｻﾝｴﾊﾞｰ日報報告F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END
	
			-- ◆◆◆◆◆A_ｻﾝｴﾊﾞｰ売上伝票HF◆◆◆◆◆			
			--① A_ｻﾝｴﾊﾞｰ売上伝票HF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_ｻﾝｴﾊﾞｰ売上伝票HF 登録
					INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票HF
					    SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,@strcNewYmd, AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						,AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分,AK_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法
						,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.客数,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額
						,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数
						, @UserID, @varSysDate
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
						INNER JOIN 
						(SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,MAX(売上日) AS MAX売上日,AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) WK_MAX
						ON AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_MAX.企業CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_MAX.店舗CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日=WK_MAX.MAX売上日
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_MAX.伝票時間帯
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_MAX.連番
						INNER JOIN 
						(
						SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 AS 売上日, AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			    		, SUM(客数) AS 客数, SUM(伝票ﾏｽﾀ合計金額) AS 伝票ﾏｽﾀ合計金額, SUM(伝票合計金額) AS 伝票合計金額
			    		, SUM(ﾁｹｯﾄ枚数) AS ﾁｹｯﾄ枚数, SUM(ｾｯﾄ数) AS ｾｯﾄ数 
					      FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 , AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) AS WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF
						ON AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番

					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_ｻﾝｴﾊﾞｰ売上伝票HF 更新
					UPDATE A_ｻﾝｴﾊﾞｰ売上伝票HF SET
					A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分 = (CASE WHEN A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 > WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.MAX売上日 THEN A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分 ELSE WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分 END),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法 = (CASE WHEN A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 > WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.MAX売上日 THEN A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法 ELSE WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法 END),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.客数 = (A_ｻﾝｴﾊﾞｰ売上伝票HF.客数 + WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.客数),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額 = (A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額 + WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額 = (A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額 + WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数 = (A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数 + WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数 = (A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数 + WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数),
					A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾕｰｻﾞID = @UserID,
					A_ｻﾝｴﾊﾞｰ売上伝票HF.更新日付 = @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
					INNER JOIN 
						(SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, MAX売上日, AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						,AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分,AK_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法
						,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.客数,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額
						,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数						
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
						INNER JOIN 
						(SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,MAX(売上日) AS MAX売上日,AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) WK_MAX
						ON AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_MAX.企業CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_MAX.店舗CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日=WK_MAX.MAX売上日
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_MAX.伝票時間帯
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_MAX.連番
						INNER JOIN 
						(
						SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 AS 売上日, AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			    		, SUM(客数) AS 客数, SUM(伝票ﾏｽﾀ合計金額) AS 伝票ﾏｽﾀ合計金額, SUM(伝票合計金額) AS 伝票合計金額
			    		, SUM(ﾁｹｯﾄ枚数) AS ﾁｹｯﾄ枚数, SUM(ｾｯﾄ数) AS ｾｯﾄ数 
					      FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 , AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) AS WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF
						ON AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					) AS WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF
					ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
					AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
				    AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
				    AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録					
					INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票HF
					    SELECT WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, @strcNewYmd, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					    	 , WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.客数, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額
					    	 , WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数, WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数, @UserID, @varSysDate
					FROM 
						(SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, MAX売上日, AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						,AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分,AK_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法
						,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.客数,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額
						,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数,WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数						
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
						INNER JOIN 
						(SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,MAX(売上日) AS MAX売上日,AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) WK_MAX
						ON AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_MAX.企業CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_MAX.店舗CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日=WK_MAX.MAX売上日
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_MAX.伝票時間帯
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_MAX.連番
						INNER JOIN 
						(
						SELECT AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 AS 売上日, AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			    		, SUM(客数) AS 客数, SUM(伝票ﾏｽﾀ合計金額) AS 伝票ﾏｽﾀ合計金額, SUM(伝票合計金額) AS 伝票合計金額
			    		, SUM(ﾁｹｯﾄ枚数) AS ﾁｹｯﾄ枚数, SUM(ｾｯﾄ数) AS ｾｯﾄ数 
					      FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 , AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) AS WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF
						ON AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
						AND AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_SUM_AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					) AS WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF
						WHERE WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
							AND NOT EXISTS (
									SELECT * FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
									WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD 
									AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD 
									AND A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 = @strcNewYmd
									AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
									AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						)
					IF @@error <> 0 GOTO Error_Back
				END

			-- ◆◆◆◆◆A_ｻﾝｴﾊﾞｰ売上伝票MF◆◆◆◆◆					
			--① A_ｻﾝｴﾊﾞｰ売上伝票MF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_ｻﾝｴﾊﾞｰ売上伝票MF 登録  ※行番号は対象データで振り直し
					INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票MF
						SELECT	AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 売上日,
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票MF.連番, 
								ROW_NUMBER() OVER (
									PARTITION BY AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 
									ORDER BY AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日, 
											AK_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票MF.連番, AK_ｻﾝｴﾊﾞｰ売上伝票MF.行番号
									) 行番号, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門名称, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰCD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ名称, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.数量, AK_ｻﾝｴﾊﾞｰ売上伝票MF.増量, AK_ｻﾝｴﾊﾞｰ売上伝票MF.内容量, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾏｽﾀ単価, AK_ｻﾝｴﾊﾞｰ売上伝票MF.単価, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.原価, AK_ｻﾝｴﾊﾞｰ売上伝票MF.金額, @UserID, @varSysDate
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票MF
						INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId
							AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = @numcTenpoCd

					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_ｻﾝｴﾊﾞｰ売上伝票MF 更新	※合算先データの行番号の最大値の続き行番号として登録する
					INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票MF
						SELECT * FROM (
						SELECT	AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 売上日,
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票MF.連番, 
								ROW_NUMBER() OVER (
									PARTITION BY AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 
									ORDER BY AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日, 
											AK_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, AK_ｻﾝｴﾊﾞｰ売上伝票MF.連番, AK_ｻﾝｴﾊﾞｰ売上伝票MF.行番号
									) 
									+	(SELECT MAX(行番号) FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
											INNER JOIN WAK_履歴F
												ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
												AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
												AND WAK_履歴F.新売上日 = A_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
												AND WAK_履歴F.新売上日 = @strcNewYmd
												AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
												AND WAK_履歴F.SESSIONID = @WkSessionId
												AND WAK_履歴F.作成日時 = @strcUpdCheckTime
										)
										行番号, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門CD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門名称, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰCD, AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ名称, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.数量, AK_ｻﾝｴﾊﾞｰ売上伝票MF.増量, AK_ｻﾝｴﾊﾞｰ売上伝票MF.内容量, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.ﾏｽﾀ単価, AK_ｻﾝｴﾊﾞｰ売上伝票MF.単価, 
								AK_ｻﾝｴﾊﾞｰ売上伝票MF.原価, AK_ｻﾝｴﾊﾞｰ売上伝票MF.金額, @UserID AS ﾕｰｻﾞID, @varSysDate AS 更新日付
						FROM AK_ｻﾝｴﾊﾞｰ売上伝票MF
						INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId
							AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = @numcKigyoCd AND AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = @numcTenpoCd
						) AS WK_AK_ｻﾝｴﾊﾞｰ売上伝票MF
							WHERE NOT EXISTS (
									SELECT * FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
									WHERE A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = WK_AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD 
									AND A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = WK_AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD 
									AND A_ｻﾝｴﾊﾞｰ売上伝票MF.売上日 = @strcNewYmd
									AND A_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯
									AND A_ｻﾝｴﾊﾞｰ売上伝票MF.連番 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票MF.連番
									AND A_ｻﾝｴﾊﾞｰ売上伝票MF.行番号 = WK_AK_ｻﾝｴﾊﾞｰ売上伝票MF.行番号
						)

					IF @@error <> 0 GOTO Error_Back
				END


			-- ◆◆◆◆◆A_日別AG売上F◆◆◆◆◆		
			--① A_日別AG売上F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別AG売上F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			IF @intwCnt = 0
				BEGIN					
					--② A_日別AG売上F 登録
					INSERT INTO A_日別AG売上F
					    SELECT AK_日別AG売上F.企業CD, AK_日別AG売上F.店舗CD, @strcNewYmd, 
					           SUM(客数1) AS 客数1, SUM(金額1) AS 金額1, SUM(客数2) AS 客数2, SUM(金額2) AS 金額2, SUM(客数3) AS 客数3, SUM(金額3) AS 金額3, SUM(客数4) AS 客数4, SUM(金額4) AS 金額4, SUM(客数5) AS 客数5, SUM(金額5) AS 金額5, SUM(客数6) AS 客数6, SUM(金額6) AS 金額6, SUM(客数7) AS 客数7, SUM(金額7) AS 金額7, SUM(客数8) AS 客数8, SUM(金額8) AS 金額8, SUM(客数9) AS 客数9, SUM(金額9) AS 金額9, SUM(客数10) AS 客数10, SUM(金額10) AS 金額10,
					           SUM(客数11) AS 客数11, SUM(金額11) AS 金額11, SUM(客数12) AS 客数12, SUM(金額12) AS 金額12, SUM(客数13) AS 客数13, SUM(金額13) AS 金額13, SUM(客数14) AS 客数14, SUM(金額14) AS 金額14, SUM(客数15) AS 客数15, SUM(金額15) AS 金額15, SUM(客数16) AS 客数16, SUM(金額16) AS 金額16, SUM(客数17) AS 客数17, SUM(金額17) AS 金額17, SUM(客数18) AS 客数18, SUM(金額18) AS 金額18, SUM(客数19) AS 客数19, SUM(金額19) AS 金額19, SUM(客数20) AS 客数20, SUM(金額20) AS 金額20,
					           SUM(客数21) AS 客数21, SUM(金額21) AS 金額21, SUM(客数22) AS 客数22, SUM(金額22) AS 金額22, SUM(客数23) AS 客数23, SUM(金額23) AS 金額23, SUM(客数24) AS 客数24, SUM(金額24) AS 金額24, SUM(客数25) AS 客数25, SUM(金額25) AS 金額25, SUM(客数26) AS 客数26, SUM(金額26) AS 金額26, SUM(客数27) AS 客数27, SUM(金額27) AS 金額27, SUM(客数28) AS 客数28, SUM(金額28) AS 金額28, SUM(客数29) AS 客数29, SUM(金額29) AS 金額29, SUM(客数30) AS 客数30, SUM(金額30) AS 金額30,
					           SUM(客数31) AS 客数31, SUM(金額31) AS 金額31, SUM(客数32) AS 客数32, SUM(金額32) AS 金額32, SUM(客数33) AS 客数33, SUM(金額33) AS 金額33, SUM(客数34) AS 客数34, SUM(金額34) AS 金額34, SUM(客数35) AS 客数35, SUM(金額35) AS 金額35, SUM(客数36) AS 客数36, SUM(金額36) AS 金額36, SUM(客数37) AS 客数37, SUM(金額37) AS 金額37, SUM(客数38) AS 客数38, SUM(金額38) AS 金額38, SUM(客数39) AS 客数39, SUM(金額39) AS 金額39, SUM(客数40) AS 客数40, SUM(金額40) AS 金額40,
					           SUM(客数41) AS 客数41, SUM(金額41) AS 金額41, SUM(客数42) AS 客数42, SUM(金額42) AS 金額42, SUM(客数43) AS 客数43, SUM(金額43) AS 金額43, SUM(客数44) AS 客数44, SUM(金額44) AS 金額44, SUM(客数45) AS 客数45, SUM(金額45) AS 金額45, SUM(客数46) AS 客数46, SUM(金額46) AS 金額46, SUM(客数47) AS 客数47, SUM(金額47) AS 金額47, SUM(客数48) AS 客数48, SUM(金額48) AS 金額48, SUM(客数49) AS 客数49, SUM(金額49) AS 金額49, SUM(客数50) AS 客数50, SUM(金額50) AS 金額50,
					           SUM(客数51) AS 客数51, SUM(金額51) AS 金額51, SUM(客数52) AS 客数52, SUM(金額52) AS 金額52, SUM(客数53) AS 客数53, SUM(金額53) AS 金額53, SUM(客数54) AS 客数54, SUM(金額54) AS 金額54, SUM(客数55) AS 客数55, SUM(金額55) AS 金額55, SUM(客数56) AS 客数56, SUM(金額56) AS 金額56, SUM(客数57) AS 客数57, SUM(金額57) AS 金額57, SUM(客数58) AS 客数58, SUM(金額58) AS 金額58, SUM(客数59) AS 客数59, SUM(金額59) AS 金額59, SUM(客数60) AS 客数60, SUM(金額60) AS 金額60,
					           SUM(客数61) AS 客数61, SUM(金額61) AS 金額61, SUM(客数62) AS 客数62, SUM(金額62) AS 金額62, SUM(客数63) AS 客数63, SUM(金額63) AS 金額63, SUM(客数64) AS 客数64, SUM(金額64) AS 金額64, SUM(客数65) AS 客数65, SUM(金額65) AS 金額65, SUM(客数66) AS 客数66, SUM(金額66) AS 金額66, SUM(客数67) AS 客数67, SUM(金額67) AS 金額67, SUM(客数68) AS 客数68, SUM(金額68) AS 金額68, SUM(客数69) AS 客数69, SUM(金額69) AS 金額69, SUM(客数70) AS 客数70, SUM(金額70) AS 金額70,
					           SUM(客数71) AS 客数71, SUM(金額71) AS 金額71, SUM(客数72) AS 客数72, SUM(金額72) AS 金額72, SUM(客数73) AS 客数73, SUM(金額73) AS 金額73, SUM(客数74) AS 客数74, SUM(金額74) AS 金額74, SUM(客数75) AS 客数75, SUM(金額75) AS 金額75, SUM(客数76) AS 客数76, SUM(金額76) AS 金額76, SUM(客数77) AS 客数77, SUM(金額77) AS 金額77, SUM(客数78) AS 客数78, SUM(金額78) AS 金額78, SUM(客数79) AS 客数79, SUM(金額79) AS 金額79, SUM(客数80) AS 客数80, SUM(金額80) AS 金額80,
					           SUM(客数81) AS 客数81, SUM(金額81) AS 金額81, SUM(客数82) AS 客数82, SUM(金額82) AS 金額82, SUM(客数83) AS 客数83, SUM(金額83) AS 金額83, SUM(客数84) AS 客数84, SUM(金額84) AS 金額84, SUM(客数85) AS 客数85, SUM(金額85) AS 金額85, SUM(客数86) AS 客数86, SUM(金額86) AS 金額86, SUM(客数87) AS 客数87, SUM(金額87) AS 金額87, SUM(客数88) AS 客数88, SUM(金額88) AS 金額88, SUM(客数89) AS 客数89, SUM(金額89) AS 金額89, SUM(客数90) AS 客数90, SUM(金額90) AS 金額90,
					           SUM(客数91) AS 客数91, SUM(金額91) AS 金額91, SUM(客数92) AS 客数92, SUM(金額92) AS 金額92, SUM(客数93) AS 客数93, SUM(金額93) AS 金額93, SUM(客数94) AS 客数94, SUM(金額94) AS 金額94, SUM(客数95) AS 客数95, SUM(金額95) AS 金額95, SUM(客数96) AS 客数96, SUM(金額96) AS 金額96, SUM(客数97) AS 客数97, SUM(金額97) AS 金額97, SUM(客数98) AS 客数98, SUM(金額98) AS 金額98, SUM(客数99) AS 客数99, SUM(金額99) AS 金額99, SUM(客数999) AS 客数999, SUM(金額999) AS 金額999,
					           @UserID, @varSysDate
					      FROM AK_日別AG売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別AG売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別AG売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別AG売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別AG売上F.企業CD = @numcKigyoCd AND AK_日別AG売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別AG売上F.企業CD, AK_日別AG売上F.店舗CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別AG売上F 更新
					UPDATE A_日別AG売上F SET
						A_日別AG売上F.客数1 = (A_日別AG売上F.客数1 + WK_AK_日別AG売上F.客数1 ) , A_日別AG売上F.金額1 = (A_日別AG売上F.金額1 + WK_AK_日別AG売上F.金額1 ) , A_日別AG売上F.客数2 = (A_日別AG売上F.客数2 + WK_AK_日別AG売上F.客数2 ) , A_日別AG売上F.金額2 = (A_日別AG売上F.金額2 + WK_AK_日別AG売上F.金額2 ) , A_日別AG売上F.客数3 = (A_日別AG売上F.客数3 + WK_AK_日別AG売上F.客数3 ) , A_日別AG売上F.金額3 = (A_日別AG売上F.金額3 + WK_AK_日別AG売上F.金額3 ) , A_日別AG売上F.客数4 = (A_日別AG売上F.客数4 + WK_AK_日別AG売上F.客数4 ) , A_日別AG売上F.金額4 = (A_日別AG売上F.金額4 + WK_AK_日別AG売上F.金額4 ) , A_日別AG売上F.客数5 = (A_日別AG売上F.客数5 + WK_AK_日別AG売上F.客数5 ) , A_日別AG売上F.金額5 = (A_日別AG売上F.金額5 + WK_AK_日別AG売上F.金額5 ) , A_日別AG売上F.客数6 = (A_日別AG売上F.客数6 + WK_AK_日別AG売上F.客数6 ) , A_日別AG売上F.金額6 = (A_日別AG売上F.金額6 + WK_AK_日別AG売上F.金額6 ) , A_日別AG売上F.客数7 = (A_日別AG売上F.客数7 + WK_AK_日別AG売上F.客数7 ) , A_日別AG売上F.金額7 = (A_日別AG売上F.金額7 + WK_AK_日別AG売上F.金額7 ) , A_日別AG売上F.客数8 = (A_日別AG売上F.客数8 + WK_AK_日別AG売上F.客数8 ) , A_日別AG売上F.金額8 = (A_日別AG売上F.金額8 + WK_AK_日別AG売上F.金額8 ) , A_日別AG売上F.客数9 = (A_日別AG売上F.客数9 + WK_AK_日別AG売上F.客数9 ) , A_日別AG売上F.金額9 = (A_日別AG売上F.金額9 + WK_AK_日別AG売上F.金額9 ) , A_日別AG売上F.客数10 = (A_日別AG売上F.客数10 + WK_AK_日別AG売上F.客数10 ) , A_日別AG売上F.金額10 = (A_日別AG売上F.金額10 + WK_AK_日別AG売上F.金額10 ) ,
						A_日別AG売上F.客数11 = (A_日別AG売上F.客数11 + WK_AK_日別AG売上F.客数11 ) , A_日別AG売上F.金額11 = (A_日別AG売上F.金額11 + WK_AK_日別AG売上F.金額11 ) , A_日別AG売上F.客数12 = (A_日別AG売上F.客数12 + WK_AK_日別AG売上F.客数12 ) , A_日別AG売上F.金額12 = (A_日別AG売上F.金額12 + WK_AK_日別AG売上F.金額12 ) , A_日別AG売上F.客数13 = (A_日別AG売上F.客数13 + WK_AK_日別AG売上F.客数13 ) , A_日別AG売上F.金額13 = (A_日別AG売上F.金額13 + WK_AK_日別AG売上F.金額13 ) , A_日別AG売上F.客数14 = (A_日別AG売上F.客数14 + WK_AK_日別AG売上F.客数14 ) , A_日別AG売上F.金額14 = (A_日別AG売上F.金額14 + WK_AK_日別AG売上F.金額14 ) , A_日別AG売上F.客数15 = (A_日別AG売上F.客数15 + WK_AK_日別AG売上F.客数15 ) , A_日別AG売上F.金額15 = (A_日別AG売上F.金額15 + WK_AK_日別AG売上F.金額15 ) , A_日別AG売上F.客数16 = (A_日別AG売上F.客数16 + WK_AK_日別AG売上F.客数16 ) , A_日別AG売上F.金額16 = (A_日別AG売上F.客数16 + WK_AK_日別AG売上F.客数16 ) , A_日別AG売上F.客数17 = (A_日別AG売上F.客数17 + WK_AK_日別AG売上F.客数17 ) , A_日別AG売上F.金額17 = (A_日別AG売上F.金額17 + WK_AK_日別AG売上F.金額17 ) , A_日別AG売上F.客数18 = (A_日別AG売上F.客数18 + WK_AK_日別AG売上F.客数18 ) , A_日別AG売上F.金額18 = (A_日別AG売上F.金額18 + WK_AK_日別AG売上F.金額18 ) , A_日別AG売上F.客数19 = (A_日別AG売上F.客数19 + WK_AK_日別AG売上F.客数19 ) , A_日別AG売上F.金額19 = (A_日別AG売上F.金額19 + WK_AK_日別AG売上F.金額19 ) , A_日別AG売上F.客数20 = (A_日別AG売上F.客数20 + WK_AK_日別AG売上F.客数20 ) , A_日別AG売上F.金額20 = (A_日別AG売上F.金額20 + WK_AK_日別AG売上F.金額20 ) ,
						A_日別AG売上F.客数21 = (A_日別AG売上F.客数21 + WK_AK_日別AG売上F.客数21 ) , A_日別AG売上F.金額21 = (A_日別AG売上F.金額21 + WK_AK_日別AG売上F.金額21 ) , A_日別AG売上F.客数22 = (A_日別AG売上F.客数22 + WK_AK_日別AG売上F.客数22 ) , A_日別AG売上F.金額22 = (A_日別AG売上F.金額22 + WK_AK_日別AG売上F.金額22 ) , A_日別AG売上F.客数23 = (A_日別AG売上F.客数23 + WK_AK_日別AG売上F.客数23 ) , A_日別AG売上F.金額23 = (A_日別AG売上F.金額23 + WK_AK_日別AG売上F.金額23 ) , A_日別AG売上F.客数24 = (A_日別AG売上F.客数24 + WK_AK_日別AG売上F.客数24 ) , A_日別AG売上F.金額24 = (A_日別AG売上F.金額24 + WK_AK_日別AG売上F.金額24 ) , A_日別AG売上F.客数25 = (A_日別AG売上F.客数25 + WK_AK_日別AG売上F.客数25 ) , A_日別AG売上F.金額25 = (A_日別AG売上F.金額25 + WK_AK_日別AG売上F.金額25 ) , A_日別AG売上F.客数26 = (A_日別AG売上F.客数26 + WK_AK_日別AG売上F.客数26 ) , A_日別AG売上F.金額26 = (A_日別AG売上F.金額26 + WK_AK_日別AG売上F.金額26 ) , A_日別AG売上F.客数27 = (A_日別AG売上F.客数27 + WK_AK_日別AG売上F.客数27 ) , A_日別AG売上F.金額27 = (A_日別AG売上F.金額27 + WK_AK_日別AG売上F.金額27 ) , A_日別AG売上F.客数28 = (A_日別AG売上F.客数28 + WK_AK_日別AG売上F.客数28 ) , A_日別AG売上F.金額28 = (A_日別AG売上F.金額28 + WK_AK_日別AG売上F.金額28 ) , A_日別AG売上F.客数29 = (A_日別AG売上F.客数29 + WK_AK_日別AG売上F.客数29 ) , A_日別AG売上F.金額29 = (A_日別AG売上F.金額29 + WK_AK_日別AG売上F.金額29 ) , A_日別AG売上F.客数30 = (A_日別AG売上F.客数30 + WK_AK_日別AG売上F.客数30 ) , A_日別AG売上F.金額30 = (A_日別AG売上F.金額30 + WK_AK_日別AG売上F.金額30 ) ,
						A_日別AG売上F.客数31 = (A_日別AG売上F.客数31 + WK_AK_日別AG売上F.客数31 ) , A_日別AG売上F.金額31 = (A_日別AG売上F.金額31 + WK_AK_日別AG売上F.金額31 ) , A_日別AG売上F.客数32 = (A_日別AG売上F.客数32 + WK_AK_日別AG売上F.客数32 ) , A_日別AG売上F.金額32 = (A_日別AG売上F.金額32 + WK_AK_日別AG売上F.金額32 ) , A_日別AG売上F.客数33 = (A_日別AG売上F.客数33 + WK_AK_日別AG売上F.客数33 ) , A_日別AG売上F.金額33 = (A_日別AG売上F.金額33 + WK_AK_日別AG売上F.金額33 ) , A_日別AG売上F.客数34 = (A_日別AG売上F.客数34 + WK_AK_日別AG売上F.客数34 ) , A_日別AG売上F.金額34 = (A_日別AG売上F.金額34 + WK_AK_日別AG売上F.金額34 ) , A_日別AG売上F.客数35 = (A_日別AG売上F.客数35 + WK_AK_日別AG売上F.客数35 ) , A_日別AG売上F.金額35 = (A_日別AG売上F.金額35 + WK_AK_日別AG売上F.金額35 ) , A_日別AG売上F.客数36 = (A_日別AG売上F.客数36 + WK_AK_日別AG売上F.客数36 ) , A_日別AG売上F.金額36 = (A_日別AG売上F.金額36 + WK_AK_日別AG売上F.金額36 ) , A_日別AG売上F.客数37 = (A_日別AG売上F.客数37 + WK_AK_日別AG売上F.客数37 ) , A_日別AG売上F.金額37 = (A_日別AG売上F.金額37 + WK_AK_日別AG売上F.金額37 ) , A_日別AG売上F.客数38 = (A_日別AG売上F.客数38 + WK_AK_日別AG売上F.客数38 ) , A_日別AG売上F.金額38 = (A_日別AG売上F.金額38 + WK_AK_日別AG売上F.金額38 ) , A_日別AG売上F.客数39 = (A_日別AG売上F.客数39 + WK_AK_日別AG売上F.客数39 ) , A_日別AG売上F.金額39 = (A_日別AG売上F.金額39 + WK_AK_日別AG売上F.金額39 ) , A_日別AG売上F.客数40 = (A_日別AG売上F.客数40 + WK_AK_日別AG売上F.客数40 ) , A_日別AG売上F.金額40 = (A_日別AG売上F.金額40 + WK_AK_日別AG売上F.金額40 ) ,
						A_日別AG売上F.客数41 = (A_日別AG売上F.客数41 + WK_AK_日別AG売上F.客数41 ) , A_日別AG売上F.金額41 = (A_日別AG売上F.金額41 + WK_AK_日別AG売上F.金額41 ) , A_日別AG売上F.客数42 = (A_日別AG売上F.客数42 + WK_AK_日別AG売上F.客数42 ) , A_日別AG売上F.金額42 = (A_日別AG売上F.金額42 + WK_AK_日別AG売上F.金額42 ) , A_日別AG売上F.客数43 = (A_日別AG売上F.客数43 + WK_AK_日別AG売上F.客数43 ) , A_日別AG売上F.金額43 = (A_日別AG売上F.金額43 + WK_AK_日別AG売上F.金額43 ) , A_日別AG売上F.客数44 = (A_日別AG売上F.客数44 + WK_AK_日別AG売上F.客数44 ) , A_日別AG売上F.金額44 = (A_日別AG売上F.金額44 + WK_AK_日別AG売上F.金額44 ) , A_日別AG売上F.客数45 = (A_日別AG売上F.客数45 + WK_AK_日別AG売上F.客数45 ) , A_日別AG売上F.金額45 = (A_日別AG売上F.金額45 + WK_AK_日別AG売上F.金額45 ) , A_日別AG売上F.客数46 = (A_日別AG売上F.客数46 + WK_AK_日別AG売上F.客数46 ) , A_日別AG売上F.金額46 = (A_日別AG売上F.金額46 + WK_AK_日別AG売上F.金額46 ) , A_日別AG売上F.客数47 = (A_日別AG売上F.客数47 + WK_AK_日別AG売上F.客数47 ) , A_日別AG売上F.金額47 = (A_日別AG売上F.金額47 + WK_AK_日別AG売上F.金額47 ) , A_日別AG売上F.客数48 = (A_日別AG売上F.客数48 + WK_AK_日別AG売上F.客数48 ) , A_日別AG売上F.金額48 = (A_日別AG売上F.金額48 + WK_AK_日別AG売上F.金額48 ) , A_日別AG売上F.客数49 = (A_日別AG売上F.客数49 + WK_AK_日別AG売上F.客数49 ) , A_日別AG売上F.金額49 = (A_日別AG売上F.金額49 + WK_AK_日別AG売上F.金額49 ) , A_日別AG売上F.客数50 = (A_日別AG売上F.客数50 + WK_AK_日別AG売上F.客数50 ) , A_日別AG売上F.金額50 = (A_日別AG売上F.金額50 + WK_AK_日別AG売上F.金額50 ) ,
						A_日別AG売上F.客数51 = (A_日別AG売上F.客数51 + WK_AK_日別AG売上F.客数51 ) , A_日別AG売上F.金額51 = (A_日別AG売上F.金額51 + WK_AK_日別AG売上F.金額51 ) , A_日別AG売上F.客数52 = (A_日別AG売上F.客数52 + WK_AK_日別AG売上F.客数52 ) , A_日別AG売上F.金額52 = (A_日別AG売上F.金額52 + WK_AK_日別AG売上F.金額52 ) , A_日別AG売上F.客数53 = (A_日別AG売上F.客数53 + WK_AK_日別AG売上F.客数53 ) , A_日別AG売上F.金額53 = (A_日別AG売上F.金額53 + WK_AK_日別AG売上F.金額53 ) , A_日別AG売上F.客数54 = (A_日別AG売上F.客数54 + WK_AK_日別AG売上F.客数54 ) , A_日別AG売上F.金額54 = (A_日別AG売上F.金額54 + WK_AK_日別AG売上F.金額54 ) , A_日別AG売上F.客数55 = (A_日別AG売上F.客数55 + WK_AK_日別AG売上F.客数55 ) , A_日別AG売上F.金額55 = (A_日別AG売上F.金額55 + WK_AK_日別AG売上F.金額55 ) , A_日別AG売上F.客数56 = (A_日別AG売上F.客数56 + WK_AK_日別AG売上F.客数56 ) , A_日別AG売上F.金額56 = (A_日別AG売上F.金額56 + WK_AK_日別AG売上F.金額56 ) , A_日別AG売上F.客数57 = (A_日別AG売上F.客数57 + WK_AK_日別AG売上F.客数57 ) , A_日別AG売上F.金額57 = (A_日別AG売上F.金額57 + WK_AK_日別AG売上F.金額57 ) , A_日別AG売上F.客数58 = (A_日別AG売上F.客数58 + WK_AK_日別AG売上F.客数58 ) , A_日別AG売上F.金額58 = (A_日別AG売上F.金額58 + WK_AK_日別AG売上F.金額58 ) , A_日別AG売上F.客数59 = (A_日別AG売上F.客数59 + WK_AK_日別AG売上F.客数59 ) , A_日別AG売上F.金額59 = (A_日別AG売上F.金額59 + WK_AK_日別AG売上F.金額59 ) , A_日別AG売上F.客数60 = (A_日別AG売上F.客数60 + WK_AK_日別AG売上F.客数60 ) , A_日別AG売上F.金額60 = (A_日別AG売上F.金額60 + WK_AK_日別AG売上F.金額60 ) ,
						A_日別AG売上F.客数61 = (A_日別AG売上F.客数61 + WK_AK_日別AG売上F.客数61 ) , A_日別AG売上F.金額61 = (A_日別AG売上F.金額61 + WK_AK_日別AG売上F.金額61 ) , A_日別AG売上F.客数62 = (A_日別AG売上F.客数62 + WK_AK_日別AG売上F.客数62 ) , A_日別AG売上F.金額62 = (A_日別AG売上F.金額62 + WK_AK_日別AG売上F.金額62 ) , A_日別AG売上F.客数63 = (A_日別AG売上F.客数63 + WK_AK_日別AG売上F.客数63 ) , A_日別AG売上F.金額63 = (A_日別AG売上F.金額63 + WK_AK_日別AG売上F.金額63 ) , A_日別AG売上F.客数64 = (A_日別AG売上F.客数64 + WK_AK_日別AG売上F.客数64 ) , A_日別AG売上F.金額64 = (A_日別AG売上F.金額64 + WK_AK_日別AG売上F.金額64 ) , A_日別AG売上F.客数65 = (A_日別AG売上F.客数65 + WK_AK_日別AG売上F.客数65 ) , A_日別AG売上F.金額65 = (A_日別AG売上F.金額65 + WK_AK_日別AG売上F.金額65 ) , A_日別AG売上F.客数66 = (A_日別AG売上F.客数66 + WK_AK_日別AG売上F.客数66 ) , A_日別AG売上F.金額66 = (A_日別AG売上F.金額66 + WK_AK_日別AG売上F.金額66 ) , A_日別AG売上F.客数67 = (A_日別AG売上F.客数67 + WK_AK_日別AG売上F.客数67 ) , A_日別AG売上F.金額67 = (A_日別AG売上F.金額67 + WK_AK_日別AG売上F.金額67 ) , A_日別AG売上F.客数68 = (A_日別AG売上F.客数68 + WK_AK_日別AG売上F.客数68 ) , A_日別AG売上F.金額68 = (A_日別AG売上F.金額68 + WK_AK_日別AG売上F.金額68 ) , A_日別AG売上F.客数69 = (A_日別AG売上F.客数69 + WK_AK_日別AG売上F.客数69 ) , A_日別AG売上F.金額69 = (A_日別AG売上F.金額69 + WK_AK_日別AG売上F.金額69 ) , A_日別AG売上F.客数70 = (A_日別AG売上F.客数70 + WK_AK_日別AG売上F.客数70 ) , A_日別AG売上F.金額70 = (A_日別AG売上F.金額70 + WK_AK_日別AG売上F.金額70 ) ,
						A_日別AG売上F.客数71 = (A_日別AG売上F.客数71 + WK_AK_日別AG売上F.客数71 ) , A_日別AG売上F.金額71 = (A_日別AG売上F.金額71 + WK_AK_日別AG売上F.金額71 ) , A_日別AG売上F.客数72 = (A_日別AG売上F.客数72 + WK_AK_日別AG売上F.客数72 ) , A_日別AG売上F.金額72 = (A_日別AG売上F.金額72 + WK_AK_日別AG売上F.金額72 ) , A_日別AG売上F.客数73 = (A_日別AG売上F.客数73 + WK_AK_日別AG売上F.客数73 ) , A_日別AG売上F.金額73 = (A_日別AG売上F.金額73 + WK_AK_日別AG売上F.金額73 ) , A_日別AG売上F.客数74 = (A_日別AG売上F.客数74 + WK_AK_日別AG売上F.客数74 ) , A_日別AG売上F.金額74 = (A_日別AG売上F.金額74 + WK_AK_日別AG売上F.金額74 ) , A_日別AG売上F.客数75 = (A_日別AG売上F.客数75 + WK_AK_日別AG売上F.客数75 ) , A_日別AG売上F.金額75 = (A_日別AG売上F.金額75 + WK_AK_日別AG売上F.金額75 ) , A_日別AG売上F.客数76 = (A_日別AG売上F.客数76 + WK_AK_日別AG売上F.客数76 ) , A_日別AG売上F.金額76 = (A_日別AG売上F.金額76 + WK_AK_日別AG売上F.金額76 ) , A_日別AG売上F.客数77 = (A_日別AG売上F.客数77 + WK_AK_日別AG売上F.客数77 ) , A_日別AG売上F.金額77 = (A_日別AG売上F.金額77 + WK_AK_日別AG売上F.金額77 ) , A_日別AG売上F.客数78 = (A_日別AG売上F.客数78 + WK_AK_日別AG売上F.客数78 ) , A_日別AG売上F.金額78 = (A_日別AG売上F.金額78 + WK_AK_日別AG売上F.金額78 ) , A_日別AG売上F.客数79 = (A_日別AG売上F.客数79 + WK_AK_日別AG売上F.客数79 ) , A_日別AG売上F.金額79 = (A_日別AG売上F.金額79 + WK_AK_日別AG売上F.金額79 ) , A_日別AG売上F.客数80 = (A_日別AG売上F.客数80 + WK_AK_日別AG売上F.客数80 ) , A_日別AG売上F.金額80 = (A_日別AG売上F.金額80 + WK_AK_日別AG売上F.金額80 ) ,
						A_日別AG売上F.客数81 = (A_日別AG売上F.客数81 + WK_AK_日別AG売上F.客数81 ) , A_日別AG売上F.金額81 = (A_日別AG売上F.金額81 + WK_AK_日別AG売上F.金額81 ) , A_日別AG売上F.客数82 = (A_日別AG売上F.客数82 + WK_AK_日別AG売上F.客数82 ) , A_日別AG売上F.金額82 = (A_日別AG売上F.金額82 + WK_AK_日別AG売上F.金額82 ) , A_日別AG売上F.客数83 = (A_日別AG売上F.客数83 + WK_AK_日別AG売上F.客数83 ) , A_日別AG売上F.金額83 = (A_日別AG売上F.金額83 + WK_AK_日別AG売上F.金額83 ) , A_日別AG売上F.客数84 = (A_日別AG売上F.客数84 + WK_AK_日別AG売上F.客数84 ) , A_日別AG売上F.金額84 = (A_日別AG売上F.金額84 + WK_AK_日別AG売上F.金額84 ) , A_日別AG売上F.客数85 = (A_日別AG売上F.客数85 + WK_AK_日別AG売上F.客数85 ) , A_日別AG売上F.金額85 = (A_日別AG売上F.金額85 + WK_AK_日別AG売上F.金額85 ) , A_日別AG売上F.客数86 = (A_日別AG売上F.客数86 + WK_AK_日別AG売上F.客数86 ) , A_日別AG売上F.金額86 = (A_日別AG売上F.金額86 + WK_AK_日別AG売上F.金額86 ) , A_日別AG売上F.客数87 = (A_日別AG売上F.客数87 + WK_AK_日別AG売上F.客数87 ) , A_日別AG売上F.金額87 = (A_日別AG売上F.金額87 + WK_AK_日別AG売上F.金額87 ) , A_日別AG売上F.客数88 = (A_日別AG売上F.客数88 + WK_AK_日別AG売上F.客数88 ) , A_日別AG売上F.金額88 = (A_日別AG売上F.金額88 + WK_AK_日別AG売上F.金額88 ) , A_日別AG売上F.客数89 = (A_日別AG売上F.客数89 + WK_AK_日別AG売上F.客数89 ) , A_日別AG売上F.金額89 = (A_日別AG売上F.金額89 + WK_AK_日別AG売上F.金額89 ) , A_日別AG売上F.客数90 = (A_日別AG売上F.客数90 + WK_AK_日別AG売上F.客数90 ) , A_日別AG売上F.金額90 = (A_日別AG売上F.金額90 + WK_AK_日別AG売上F.金額90 ) ,
						A_日別AG売上F.客数91 = (A_日別AG売上F.客数91 + WK_AK_日別AG売上F.客数91 ) , A_日別AG売上F.金額91 = (A_日別AG売上F.金額91 + WK_AK_日別AG売上F.金額91 ) , A_日別AG売上F.客数92 = (A_日別AG売上F.客数92 + WK_AK_日別AG売上F.客数92 ) , A_日別AG売上F.金額92 = (A_日別AG売上F.金額92 + WK_AK_日別AG売上F.金額92 ) , A_日別AG売上F.客数93 = (A_日別AG売上F.客数93 + WK_AK_日別AG売上F.客数93 ) , A_日別AG売上F.金額93 = (A_日別AG売上F.金額93 + WK_AK_日別AG売上F.金額93 ) , A_日別AG売上F.客数94 = (A_日別AG売上F.客数94 + WK_AK_日別AG売上F.客数94 ) , A_日別AG売上F.金額94 = (A_日別AG売上F.金額94 + WK_AK_日別AG売上F.金額94 ) , A_日別AG売上F.客数95 = (A_日別AG売上F.客数95 + WK_AK_日別AG売上F.客数95 ) , A_日別AG売上F.金額95 = (A_日別AG売上F.金額95 + WK_AK_日別AG売上F.金額95 ) , A_日別AG売上F.客数96 = (A_日別AG売上F.客数96 + WK_AK_日別AG売上F.客数96 ) , A_日別AG売上F.金額96 = (A_日別AG売上F.金額96 + WK_AK_日別AG売上F.金額96 ) , A_日別AG売上F.客数97 = (A_日別AG売上F.客数97 + WK_AK_日別AG売上F.客数97 ) , A_日別AG売上F.金額97 = (A_日別AG売上F.金額97 + WK_AK_日別AG売上F.金額97 ) , A_日別AG売上F.客数98 = (A_日別AG売上F.客数98 + WK_AK_日別AG売上F.客数98 ) , A_日別AG売上F.金額98 = (A_日別AG売上F.金額98 + WK_AK_日別AG売上F.金額98 ) , A_日別AG売上F.客数99 = (A_日別AG売上F.客数99 + WK_AK_日別AG売上F.客数99 ) , A_日別AG売上F.金額99 = (A_日別AG売上F.金額99 + WK_AK_日別AG売上F.金額99 ) , A_日別AG売上F.客数999 = (A_日別AG売上F.客数999 + WK_AK_日別AG売上F.客数999 ) , A_日別AG売上F.金額999 = (A_日別AG売上F.金額999 + WK_AK_日別AG売上F.金額999 ) ,
						A_日別AG売上F.ﾕｰｻﾞID = @UserID,
						A_日別AG売上F.更新日付 = @varSysDate
					FROM A_日別AG売上F
					INNER JOIN 
					(
					    SELECT AK_日別AG売上F.企業CD, AK_日別AG売上F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					           SUM(客数1) AS 客数1, SUM(金額1) AS 金額1, SUM(客数2) AS 客数2, SUM(金額2) AS 金額2, SUM(客数3) AS 客数3, SUM(金額3) AS 金額3, SUM(客数4) AS 客数4, SUM(金額4) AS 金額4, SUM(客数5) AS 客数5, SUM(金額5) AS 金額5, SUM(客数6) AS 客数6, SUM(金額6) AS 金額6, SUM(客数7) AS 客数7, SUM(金額7) AS 金額7, SUM(客数8) AS 客数8, SUM(金額8) AS 金額8, SUM(客数9) AS 客数9, SUM(金額9) AS 金額9, SUM(客数10) AS 客数10, SUM(金額10) AS 金額10,
					           SUM(客数11) AS 客数11, SUM(金額11) AS 金額11, SUM(客数12) AS 客数12, SUM(金額12) AS 金額12, SUM(客数13) AS 客数13, SUM(金額13) AS 金額13, SUM(客数14) AS 客数14, SUM(金額14) AS 金額14, SUM(客数15) AS 客数15, SUM(金額15) AS 金額15, SUM(客数16) AS 客数16, SUM(金額16) AS 金額16, SUM(客数17) AS 客数17, SUM(金額17) AS 金額17, SUM(客数18) AS 客数18, SUM(金額18) AS 金額18, SUM(客数19) AS 客数19, SUM(金額19) AS 金額19, SUM(客数20) AS 客数20, SUM(金額20) AS 金額20,
					           SUM(客数21) AS 客数21, SUM(金額21) AS 金額21, SUM(客数22) AS 客数22, SUM(金額22) AS 金額22, SUM(客数23) AS 客数23, SUM(金額23) AS 金額23, SUM(客数24) AS 客数24, SUM(金額24) AS 金額24, SUM(客数25) AS 客数25, SUM(金額25) AS 金額25, SUM(客数26) AS 客数26, SUM(金額26) AS 金額26, SUM(客数27) AS 客数27, SUM(金額27) AS 金額27, SUM(客数28) AS 客数28, SUM(金額28) AS 金額28, SUM(客数29) AS 客数29, SUM(金額29) AS 金額29, SUM(客数30) AS 客数30, SUM(金額30) AS 金額30,
					           SUM(客数31) AS 客数31, SUM(金額31) AS 金額31, SUM(客数32) AS 客数32, SUM(金額32) AS 金額32, SUM(客数33) AS 客数33, SUM(金額33) AS 金額33, SUM(客数34) AS 客数34, SUM(金額34) AS 金額34, SUM(客数35) AS 客数35, SUM(金額35) AS 金額35, SUM(客数36) AS 客数36, SUM(金額36) AS 金額36, SUM(客数37) AS 客数37, SUM(金額37) AS 金額37, SUM(客数38) AS 客数38, SUM(金額38) AS 金額38, SUM(客数39) AS 客数39, SUM(金額39) AS 金額39, SUM(客数40) AS 客数40, SUM(金額40) AS 金額40,
					           SUM(客数41) AS 客数41, SUM(金額41) AS 金額41, SUM(客数42) AS 客数42, SUM(金額42) AS 金額42, SUM(客数43) AS 客数43, SUM(金額43) AS 金額43, SUM(客数44) AS 客数44, SUM(金額44) AS 金額44, SUM(客数45) AS 客数45, SUM(金額45) AS 金額45, SUM(客数46) AS 客数46, SUM(金額46) AS 金額46, SUM(客数47) AS 客数47, SUM(金額47) AS 金額47, SUM(客数48) AS 客数48, SUM(金額48) AS 金額48, SUM(客数49) AS 客数49, SUM(金額49) AS 金額49, SUM(客数50) AS 客数50, SUM(金額50) AS 金額50,
					           SUM(客数51) AS 客数51, SUM(金額51) AS 金額51, SUM(客数52) AS 客数52, SUM(金額52) AS 金額52, SUM(客数53) AS 客数53, SUM(金額53) AS 金額53, SUM(客数54) AS 客数54, SUM(金額54) AS 金額54, SUM(客数55) AS 客数55, SUM(金額55) AS 金額55, SUM(客数56) AS 客数56, SUM(金額56) AS 金額56, SUM(客数57) AS 客数57, SUM(金額57) AS 金額57, SUM(客数58) AS 客数58, SUM(金額58) AS 金額58, SUM(客数59) AS 客数59, SUM(金額59) AS 金額59, SUM(客数60) AS 客数60, SUM(金額60) AS 金額60,
					           SUM(客数61) AS 客数61, SUM(金額61) AS 金額61, SUM(客数62) AS 客数62, SUM(金額62) AS 金額62, SUM(客数63) AS 客数63, SUM(金額63) AS 金額63, SUM(客数64) AS 客数64, SUM(金額64) AS 金額64, SUM(客数65) AS 客数65, SUM(金額65) AS 金額65, SUM(客数66) AS 客数66, SUM(金額66) AS 金額66, SUM(客数67) AS 客数67, SUM(金額67) AS 金額67, SUM(客数68) AS 客数68, SUM(金額68) AS 金額68, SUM(客数69) AS 客数69, SUM(金額69) AS 金額69, SUM(客数70) AS 客数70, SUM(金額70) AS 金額70,
					           SUM(客数71) AS 客数71, SUM(金額71) AS 金額71, SUM(客数72) AS 客数72, SUM(金額72) AS 金額72, SUM(客数73) AS 客数73, SUM(金額73) AS 金額73, SUM(客数74) AS 客数74, SUM(金額74) AS 金額74, SUM(客数75) AS 客数75, SUM(金額75) AS 金額75, SUM(客数76) AS 客数76, SUM(金額76) AS 金額76, SUM(客数77) AS 客数77, SUM(金額77) AS 金額77, SUM(客数78) AS 客数78, SUM(金額78) AS 金額78, SUM(客数79) AS 客数79, SUM(金額79) AS 金額79, SUM(客数80) AS 客数80, SUM(金額80) AS 金額80,
					           SUM(客数81) AS 客数81, SUM(金額81) AS 金額81, SUM(客数82) AS 客数82, SUM(金額82) AS 金額82, SUM(客数83) AS 客数83, SUM(金額83) AS 金額83, SUM(客数84) AS 客数84, SUM(金額84) AS 金額84, SUM(客数85) AS 客数85, SUM(金額85) AS 金額85, SUM(客数86) AS 客数86, SUM(金額86) AS 金額86, SUM(客数87) AS 客数87, SUM(金額87) AS 金額87, SUM(客数88) AS 客数88, SUM(金額88) AS 金額88, SUM(客数89) AS 客数89, SUM(金額89) AS 金額89, SUM(客数90) AS 客数90, SUM(金額90) AS 金額90,
					           SUM(客数91) AS 客数91, SUM(金額91) AS 金額91, SUM(客数92) AS 客数92, SUM(金額92) AS 金額92, SUM(客数93) AS 客数93, SUM(金額93) AS 金額93, SUM(客数94) AS 客数94, SUM(金額94) AS 金額94, SUM(客数95) AS 客数95, SUM(金額95) AS 金額95, SUM(客数96) AS 客数96, SUM(金額96) AS 金額96, SUM(客数97) AS 客数97, SUM(金額97) AS 金額97, SUM(客数98) AS 客数98, SUM(金額98) AS 金額98, SUM(客数99) AS 客数99, SUM(金額99) AS 金額99, SUM(客数999) AS 客数999, SUM(金額999) AS 金額999
					      FROM AK_日別AG売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別AG売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別AG売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別AG売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別AG売上F.企業CD = @numcKigyoCd AND AK_日別AG売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別AG売上F.企業CD, AK_日別AG売上F.店舗CD, WAK_履歴F.新売上日
					) AS WK_AK_日別AG売上F
					ON A_日別AG売上F.企業CD = WK_AK_日別AG売上F.企業CD
					AND A_日別AG売上F.店舗CD = WK_AK_日別AG売上F.店舗CD
					AND A_日別AG売上F.売上日 = WK_AK_日別AG売上F.売上日
					WHERE A_日別AG売上F.企業CD = @numcKigyoCd AND A_日別AG売上F.店舗CD = @numcTenpoCd AND A_日別AG売上F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END

			-- ◆◆◆◆◆A_日別時間別客層F◆◆◆◆◆			
			--① A_日別時間別客層F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別時間別客層F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別時間別客層F 登録
					INSERT INTO A_日別時間別客層F
					    SELECT AK_日別時間別客層F.企業CD, AK_日別時間別客層F.店舗CD, @strcNewYmd, 
					           時間帯区分, 客層CD, SUM(組数) AS 組数, SUM(客数) AS 客数, SUM(金額) AS 金額, SUM(男性人数) AS 男性人数, SUM(女性人数) AS 女性人数, SUM(子供人数) AS 子供人数, 
					           @UserID, @varSysDate
					      FROM AK_日別時間別客層F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別客層F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別客層F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別客層F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別客層F.企業CD = @numcKigyoCd AND AK_日別時間別客層F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間別客層F.企業CD, AK_日別時間別客層F.店舗CD,時間帯区分, 客層CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別時間別客層F 更新
					UPDATE A_日別時間別客層F SET
						A_日別時間別客層F.組数 = (A_日別時間別客層F.組数 + WK_AK_日別時間別客層F.組数),
						A_日別時間別客層F.客数 = (A_日別時間別客層F.客数 + WK_AK_日別時間別客層F.客数),
						A_日別時間別客層F.金額 = (A_日別時間別客層F.金額 + WK_AK_日別時間別客層F.金額),
						A_日別時間別客層F.男性人数 = (A_日別時間別客層F.男性人数 + WK_AK_日別時間別客層F.男性人数),
						A_日別時間別客層F.女性人数 = (A_日別時間別客層F.女性人数 + WK_AK_日別時間別客層F.女性人数),
						A_日別時間別客層F.子供人数 = (A_日別時間別客層F.子供人数 + WK_AK_日別時間別客層F.子供人数),
						A_日別時間別客層F.ﾕｰｻﾞID = @UserID,
						A_日別時間別客層F.更新日付 = @varSysDate
					FROM A_日別時間別客層F
					INNER JOIN
					(SELECT AK_日別時間別客層F.企業CD, AK_日別時間別客層F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
							時間帯区分, 客層CD, SUM(組数) AS 組数, SUM(客数) AS 客数, SUM(金額) AS 金額, SUM(男性人数) AS 男性人数, SUM(女性人数) AS 女性人数, SUM(子供人数) AS 子供人数
					      FROM AK_日別時間別客層F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別客層F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別客層F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別客層F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別客層F.企業CD = @numcKigyoCd AND AK_日別時間別客層F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間別客層F.企業CD, AK_日別時間別客層F.店舗CD,時間帯区分, 客層CD,WAK_履歴F.新売上日
					) AS WK_AK_日別時間別客層F
					ON A_日別時間別客層F.企業CD = WK_AK_日別時間別客層F.企業CD
					AND A_日別時間別客層F.店舗CD = WK_AK_日別時間別客層F.店舗CD
					AND A_日別時間別客層F.売上日 = WK_AK_日別時間別客層F.売上日
					AND A_日別時間別客層F.時間帯区分 = WK_AK_日別時間別客層F.時間帯区分
					AND A_日別時間別客層F.客層CD = WK_AK_日別時間別客層F.客層CD
					WHERE A_日別時間別客層F.企業CD = @numcKigyoCd AND A_日別時間別客層F.店舗CD = @numcTenpoCd AND A_日別時間別客層F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別時間別客層F
					SELECT WK_AK_日別時間別客層F.企業CD , WK_AK_日別時間別客層F.店舗CD , WK_AK_日別時間別客層F.売上日 ,WK_AK_日別時間別客層F.時間帯区分 ,WK_AK_日別時間別客層F.客層CD ,
							WK_AK_日別時間別客層F.組数 , WK_AK_日別時間別客層F.客数 , WK_AK_日別時間別客層F.金額, WK_AK_日別時間別客層F.男性人数, WK_AK_日別時間別客層F.女性人数, WK_AK_日別時間別客層F.子供人数,
					           @UserID, @varSysDate
						FROM
					    (SELECT AK_日別時間別客層F.企業CD, AK_日別時間別客層F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					           時間帯区分, 客層CD, SUM(組数) AS 組数, SUM(客数) AS 客数, SUM(金額) AS 金額, SUM(男性人数) AS 男性人数, SUM(女性人数) AS 女性人数, SUM(子供人数) AS 子供人数
					      FROM AK_日別時間別客層F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別客層F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別客層F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別客層F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別客層F.企業CD = @numcKigyoCd AND AK_日別時間別客層F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間別客層F.企業CD, AK_日別時間別客層F.店舗CD,時間帯区分, 客層CD,WAK_履歴F.新売上日
					    ) AS WK_AK_日別時間別客層F
					    WHERE NOT EXISTS
						(SELECT * FROM A_日別時間別客層F
						WHERE A_日別時間別客層F.企業CD = WK_AK_日別時間別客層F.企業CD 
						AND A_日別時間別客層F.店舗CD = WK_AK_日別時間別客層F.店舗CD 
						AND A_日別時間別客層F.売上日 = WK_AK_日別時間別客層F.売上日
						AND A_日別時間別客層F.時間帯区分 = WK_AK_日別時間別客層F.時間帯区分
						AND A_日別時間別客層F.客層CD = WK_AK_日別時間別客層F.客層CD
					    )
					IF @@error <> 0 GOTO Error_Back
				END

			-- ◆◆◆◆◆A_日別時間別客層2017F◆◆◆◆◆			
			--① A_日別時間別客層2017F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別時間別客層2017F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別時間別客層2017F 登録
					INSERT INTO A_日別時間別客層2017F
					    SELECT AK_日別時間別客層2017F.企業CD, AK_日別時間別客層2017F.店舗CD, @strcNewYmd, 
							   AK_日別時間別客層2017F.時間, AK_日別時間別客層2017F.分, AK_日別時間別客層2017F.客層CD,
							   SUM(O組数) AS O組数, SUM(O客数) AS O客数, SUM(O金額) AS O金額,
							   SUM(S組数) AS S組数, SUM(S客数) AS S客数, SUM(S金額) AS S金額,
					           @UserID, @varSysDate
					      FROM AK_日別時間別客層2017F
							INNER JOIN WAK_履歴F
							ON  WAK_履歴F.企業CD = AK_日別時間別客層2017F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別客層2017F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別客層2017F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別客層2017F.企業CD = @numcKigyoCd AND AK_日別時間別客層2017F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間別客層2017F.企業CD, AK_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日, 
					              AK_日別時間別客層2017F.時間, AK_日別時間別客層2017F.分, AK_日別時間別客層2017F.客層CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別時間別客層2017F 更新
					UPDATE A_日別時間別客層2017F SET
						A_日別時間別客層2017F.O組数 = (A_日別時間別客層2017F.O組数 + WK_AK_日別時間別客層2017F.O組数),
						A_日別時間別客層2017F.O客数 = (A_日別時間別客層2017F.O客数 + WK_AK_日別時間別客層2017F.O客数),
						A_日別時間別客層2017F.O金額 = (A_日別時間別客層2017F.O金額 + WK_AK_日別時間別客層2017F.O金額),
						A_日別時間別客層2017F.S組数 = (A_日別時間別客層2017F.S組数 + WK_AK_日別時間別客層2017F.S組数),
						A_日別時間別客層2017F.S客数 = (A_日別時間別客層2017F.S客数 + WK_AK_日別時間別客層2017F.S客数),
						A_日別時間別客層2017F.S金額 = (A_日別時間別客層2017F.S金額 + WK_AK_日別時間別客層2017F.S金額),
						A_日別時間別客層2017F.ﾕｰｻﾞID = @UserID,
						A_日別時間別客層2017F.更新日付 = @varSysDate
					FROM A_日別時間別客層2017F
					INNER JOIN
					(SELECT AK_日別時間別客層2017F.企業CD, AK_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
							AK_日別時間別客層2017F.時間, AK_日別時間別客層2017F.分, AK_日別時間別客層2017F.客層CD,
							SUM(O組数) AS O組数, SUM(O客数) AS O客数, SUM(O金額) AS O金額,
							SUM(S組数) AS S組数, SUM(S客数) AS S客数, SUM(S金額) AS S金額
					      FROM AK_日別時間別客層2017F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別客層2017F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別客層2017F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別客層2017F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別客層2017F.企業CD = @numcKigyoCd AND AK_日別時間別客層2017F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間別客層2017F.企業CD, AK_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日, 
					              AK_日別時間別客層2017F.時間, AK_日別時間別客層2017F.分, AK_日別時間別客層2017F.客層CD
					) AS WK_AK_日別時間別客層2017F
					ON  A_日別時間別客層2017F.企業CD = WK_AK_日別時間別客層2017F.企業CD
					AND A_日別時間別客層2017F.店舗CD = WK_AK_日別時間別客層2017F.店舗CD
					AND A_日別時間別客層2017F.売上日 = WK_AK_日別時間別客層2017F.売上日
					AND A_日別時間別客層2017F.時間   = WK_AK_日別時間別客層2017F.時間
					AND A_日別時間別客層2017F.分     = WK_AK_日別時間別客層2017F.分
					AND A_日別時間別客層2017F.客層CD = WK_AK_日別時間別客層2017F.客層CD
					WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd AND A_日別時間別客層2017F.店舗CD = @numcTenpoCd AND A_日別時間別客層2017F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別時間別客層2017F
					SELECT WK_AK_日別時間別客層2017F.企業CD , WK_AK_日別時間別客層2017F.店舗CD , WK_AK_日別時間別客層2017F.売上日 ,
						   WK_AK_日別時間別客層2017F.時間, WK_AK_日別時間別客層2017F.分, WK_AK_日別時間別客層2017F.客層CD,
						   O組数, O客数, O金額, S組数, S客数, S金額,
					       @UserID, @varSysDate
						FROM
					    (SELECT AK_日別時間別客層2017F.企業CD, AK_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
							    AK_日別時間別客層2017F.時間, AK_日別時間別客層2017F.分, AK_日別時間別客層2017F.客層CD,
							    SUM(O組数) AS O組数, SUM(O客数) AS O客数, SUM(O金額) AS O金額,
							    SUM(S組数) AS S組数, SUM(S客数) AS S客数, SUM(S金額) AS S金額
					      FROM AK_日別時間別客層2017F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別時間別客層2017F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別時間別客層2017F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別時間別客層2017F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別時間別客層2017F.企業CD = @numcKigyoCd AND AK_日別時間別客層2017F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別時間別客層2017F.企業CD, AK_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日, 
					              AK_日別時間別客層2017F.時間, AK_日別時間別客層2017F.分, AK_日別時間別客層2017F.客層CD
					    ) AS WK_AK_日別時間別客層2017F
					    WHERE NOT EXISTS
						(SELECT * FROM A_日別時間別客層2017F
						WHERE A_日別時間別客層2017F.企業CD = WK_AK_日別時間別客層2017F.企業CD 
						AND A_日別時間別客層2017F.店舗CD = WK_AK_日別時間別客層2017F.店舗CD 
						AND A_日別時間別客層2017F.売上日 = WK_AK_日別時間別客層2017F.売上日
						AND A_日別時間別客層2017F.時間   = WK_AK_日別時間別客層2017F.時間
						AND A_日別時間別客層2017F.分     = WK_AK_日別時間別客層2017F.分
						AND A_日別時間別客層2017F.客層CD = WK_AK_日別時間別客層2017F.客層CD
					    )
					IF @@error <> 0 GOTO Error_Back
				END

			-- ◆◆◆◆◆A_日別客層F◆◆◆◆◆
			--０ 【A_日別客層F】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別客層F
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			--① A_日別客層F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別客層F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN				
					--② A_日別客層F 登録
					INSERT INTO A_日別客層F
					    SELECT AK_日別客層F.企業CD, AK_日別客層F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					            客層CD, SUM(組数) AS 組数, SUM(客数) AS 客数, SUM(金額) AS 金額,
					            @UserID, @varSysDate
					      FROM AK_日別客層F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別客層F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別客層F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別客層F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別客層F.企業CD = @numcKigyoCd AND AK_日別客層F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別客層F.企業CD, AK_日別客層F.店舗CD,客層CD,WAK_履歴F.新売上日
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別客層F 更新
					UPDATE A_日別客層F SET
						A_日別客層F.組数 = (A_日別客層F.組数 + WK_AK_日別客層F.組数),
						A_日別客層F.客数 = (A_日別客層F.客数 + WK_AK_日別客層F.客数),
						A_日別客層F.金額 = (A_日別客層F.金額 + WK_AK_日別客層F.金額),
						A_日別客層F.ﾕｰｻﾞID = @UserID,
						A_日別客層F.更新日付 = @varSysDate
					FROM A_日別客層F
					INNER JOIN
					(SELECT AK_日別客層F.企業CD, AK_日別客層F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
							 客層CD, SUM(組数) AS 組数, SUM(客数) AS 客数, SUM(金額) AS 金額
					      FROM AK_日別客層F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別客層F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別客層F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別客層F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別客層F.企業CD = @numcKigyoCd AND AK_日別客層F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別客層F.企業CD, AK_日別客層F.店舗CD, 客層CD,WAK_履歴F.新売上日
					) AS WK_AK_日別客層F
					ON A_日別客層F.企業CD = WK_AK_日別客層F.企業CD
					AND A_日別客層F.店舗CD = WK_AK_日別客層F.店舗CD
					AND A_日別客層F.売上日 = WK_AK_日別客層F.売上日
					AND A_日別客層F.客層CD = WK_AK_日別客層F.客層CD
					WHERE A_日別客層F.企業CD = @numcKigyoCd AND A_日別客層F.店舗CD = @numcTenpoCd AND A_日別客層F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別客層F
					SELECT WK_AK_日別客層F.企業CD , WK_AK_日別客層F.店舗CD , WK_AK_日別客層F.売上日 ,WK_AK_日別客層F.客層CD ,
							WK_AK_日別客層F.組数 , WK_AK_日別客層F.客数 , WK_AK_日別客層F.金額,
					           @UserID, @varSysDate
						FROM
					    (SELECT AK_日別客層F.企業CD, AK_日別客層F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					            客層CD, SUM(組数) AS 組数, SUM(客数) AS 客数, SUM(金額) AS 金額
					      FROM AK_日別客層F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別客層F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別客層F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別客層F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別客層F.企業CD = @numcKigyoCd AND AK_日別客層F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別客層F.企業CD, AK_日別客層F.店舗CD,客層CD,WAK_履歴F.新売上日
					    ) AS WK_AK_日別客層F
					    WHERE NOT EXISTS
						(SELECT * FROM A_日別客層F
						WHERE A_日別客層F.企業CD = WK_AK_日別客層F.企業CD 
						AND A_日別客層F.店舗CD = WK_AK_日別客層F.店舗CD 
						AND A_日別客層F.売上日 = WK_AK_日別客層F.売上日	
						AND A_日別客層F.客層CD = WK_AK_日別客層F.客層CD				    
					    )
					IF @@error <> 0 GOTO Error_Back
				END
				
				

			-- ◆◆◆◆◆A_日別売上F◆◆◆◆◆		
			-- A_日別売上F 登録更新前処理(企業情報取得)
			SELECT @numKessanMm = 決算月,
			       @numKessanDd = 決算日,
			       @strSyuDd    = 週初日,
			       @numSyuWd    = 週初曜日,
			       @numNendoF   = 年度ﾌﾗｸﾞ,
			       @numGetudoF  = 月度ﾌﾗｸﾞ
			  FROM M_企業
			 WHERE 企業CD = @numcKigyoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別売上F 登録更新前処理(月度取得)
			SET @strGetudo = dbo.fn_GetGetsudo(@strcNewYmd, @numKessanDd, @numGetudoF)

			-- A_日別売上F 登録更新前処理(年度取得)
			SET @numUriNendo = dbo.fn_GetNendo(@strGetudo, @numKessanMm, @numKessanDd, @numNendoF, @numGetudoF)

			-- A_日別売上F 登録更新前処理(週CD取得)
			SET @numSyuCd = dbo.fn_GetWeekCd(@strcNewYmd, @numSyuWd, @strSyuDd, @numKessanMm, @numKessanDd, @numNendoF, @numGetudoF)

			-- A_日別売上F 登録更新前処理(曜日区分)
			SET @numYoubiKbn = DATEPART(weekday, @strcNewYmd)

			-- A_日別売上F 登録更新前処理(休日区分取得)
			SELECT @intwCnt = COUNT(*) FROM M_祝祭日
			 WHERE 年月日 = @strcNewYmd
			IF @@error <> 0 GOTO Error_Back
			IF @intwCnt = 0
				SET @numKyujituKbn = CASE @numYoubiKbn
										WHEN 7 THEN 1
										WHEN 1 THEN 2
										ELSE 0
									END
			ELSE
				SET @numKyujituKbn = 2


			--０ 【A_日別売上F】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別売上F
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			-- 元データ存在チェック
			SELECT @intwCnt = COUNT(*) FROM WAK_履歴F
			LEFT JOIN AK_日別売上F
				ON WAK_履歴F.企業CD = AK_日別売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別売上F.売上日
			WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd 
			AND WAK_履歴F.新売上日 = @strcNewYmd
			AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			AND AK_日別売上F.企業CD IS NULL
			
			IF @@error <> 0 GOTO Error_Back
			IF @intwCnt <> 0
			BEGIN
				SET @intError = 3
				GOTO Error_Back
			END

			
			--① A_日別売上F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別売上F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別売上F 登録更新
					INSERT INTO A_日別売上F (
						企業CD
						, 店舗CD
						, 売上日
						, 売上年度
						, 週CD
						, 曜日区分
						, 休日区分
						, 天候
						, 総売上
						, 割引件数
						, 割引金額
						, 値引件数
						, 値引金額
						, 販促券件数
						, 販促券金額
						, ｻｰﾋﾞｽ料
						, 純売上
						, 外税対象売上
						, 内税対象売上
						, 非課税対象売上
						, 消費税
						, 内税消費税
						, 組数
						, 客数
						, 現金売上件数
						, 現金売上金額
						, ｸﾚｼﾞｯﾄ売上件数
						, ｸﾚｼﾞｯﾄ売上金額
						, 金券売上件数
						, 金券売上金額
						, ｸｰﾎﾟﾝ売上釣銭あり件数
						, ｸｰﾎﾟﾝ売上釣銭あり金額
						, ｸｰﾎﾟﾝ売上釣銭なし件数
						, ｸｰﾎﾟﾝ売上釣銭なし金額
						, 掛売売上件数
						, 掛売売上金額
						, 端数値引件数
						, 端数値引金額
						, 戻し件数
						, 戻し金額
						, 訂正件数
						, 訂正金額
						, 準備金
						, 入金件数
						, 入金金額
						, 出金件数
						, 出金金額
						, 返金件数
						, 返金金額
						, ﾚｼﾞ残高
						, 銀行入金額
						, 釣銭回収額
						, 過不足
						, 仕入準備金
						, 仕入金
						, 繰越準備金
						, 入金後過不足
						, 金種10000
						, 金種5000
						, 金種2000
						, 金種1000
						, 金種500
						, 金種100
						, 金種50
						, 金種10
						, 金種5
						, 金種1
						, 値割引税
						, ﾕｰｻﾞID
						, 更新日付
						, 外税対象売上_標準税率分
						, 外税対象売上_軽減税率分
						, 内税対象売上_標準税率分
						, 内税対象売上_軽減税率分
						, 消費税_標準税率分
						, 消費税_軽減税率分
						, 内税消費税_標準税率分
						, 内税消費税_軽減税率分
					)
					SELECT
						VAK_日別売上_営業日確定_合算_事前入力考慮.企業CD
						, VAK_日別売上_営業日確定_合算_事前入力考慮.店舗CD
						, @strcNewYmd
						, @numUriNendo
						, @numSyuCd
						, @numYoubiKbn
						, @numKyujituKbn
						, CASE WHEN VAK_日別売上_営業日確定_合算_事前入力考慮.天候 <> 0 THEN VAK_日別売上_営業日確定_合算_事前入力考慮.天候 ELSE WK_TENKO.天候 END AS 天候
						, 総売上
						, 割引件数
						, 割引金額
						, 値引件数
						, 値引金額
						, 販促券件数
						, 販促券金額
						, ｻｰﾋﾞｽ料
						, 純売上
						, 外税対象売上
						, 内税対象売上
						, 非課税対象売上
						, 消費税
						, 内税消費税
						, 組数
						, 客数
						, 現金売上件数
						, 現金売上金額
						, ｸﾚｼﾞｯﾄ売上件数
						, ｸﾚｼﾞｯﾄ売上金額
						, 金券売上件数
						, 金券売上金額
						, ｸｰﾎﾟﾝ売上釣銭あり件数
						, ｸｰﾎﾟﾝ売上釣銭あり金額
						, ｸｰﾎﾟﾝ売上釣銭なし件数
						, ｸｰﾎﾟﾝ売上釣銭なし金額
						, 掛売売上件数
						, 掛売売上金額
						, 端数値引件数
						, 端数値引金額
						, 戻し件数
						, 戻し金額
						, 訂正件数
						, 訂正金額
						, 準備金
						, 入金件数
						, 入金金額
						, 出金件数
						, 出金金額
						, 返金件数
						, 返金金額
						, ﾚｼﾞ残高
						, 銀行入金額
						, 釣銭回収額
						, 過不足
						, 仕入準備金
						, 仕入金
						, 繰越準備金
						, 入金後過不足
						, 金種10000
						, 金種5000
						, 金種2000
						, 金種1000
						, 金種500
						, 金種100
						, 金種50
						, 金種10
						, 金種5
						, 金種1
						, 値割引税
						, @UserID
						, @varSysDate
						, 外税対象売上_標準税率分
						, 外税対象売上_軽減税率分
						, 内税対象売上_標準税率分
						, 内税対象売上_軽減税率分
						, 消費税_標準税率分
						, 消費税_軽減税率分
						, 内税消費税_標準税率分
						, 内税消費税_軽減税率分
					FROM VAK_日別売上_営業日確定_合算_事前入力考慮
					LEFT JOIN ( 
						SELECT
							AK_日別売上F.企業CD
							, AK_日別売上F.店舗CD
							, 天候 
						FROM AK_日別売上F 
						WHERE AK_日別売上F.企業CD = @numcKigyoCd
						AND AK_日別売上F.店舗CD = @numcTenpoCd
						AND 売上日 = ( 
							SELECT MAX(旧売上日) 
							FROM WAK_履歴F 
							INNER JOIN AK_日別売上F 
							ON WAK_履歴F.企業CD = AK_日別売上F.企業CD 
							AND WAK_履歴F.店舗CD = AK_日別売上F.店舗CD 
							AND WAK_履歴F.旧売上日 = AK_日別売上F.売上日 
							WHERE WAK_履歴F.企業CD = @numcKigyoCd
							AND WAK_履歴F.店舗CD = @numcTenpoCd
							AND 新売上日 = @strcNewYmd
							AND 処理ﾌﾗｸﾞ = 1 
							AND WAK_履歴F.SESSIONID = @WkSessionId
							AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						)
					) AS WK_TENKO 
					ON VAK_日別売上_営業日確定_合算_事前入力考慮.企業CD = WK_TENKO.企業CD 
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.店舗CD = WK_TENKO.店舗CD

					WHERE VAK_日別売上_営業日確定_合算_事前入力考慮.作成日時 = @strcUpdCheckTime
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.SESSIONID = @WkSessionId 
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.企業CD = @numcKigyoCd
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.店舗CD = @numcTenpoCd
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別売上F 更新
					UPDATE A_日別売上F SET
						売上年度                  = @numUriNendo
						, 週CD                    = @numSyuCd
						, 曜日区分                = @numYoubiKbn
						, 休日区分                = @numKyujituKbn
						, 天候                    = CASE WHEN VAK_日別売上_営業日確定_合算_事前入力考慮.天候 <> 0
												    THEN VAK_日別売上_営業日確定_合算_事前入力考慮.天候
												    ELSE CASE WHEN A_日別売上F.売上日 >= WK_TENKO.売上日 THEN A_日別売上F.天候 ELSE WK_TENKO.天候 END END
						, 総売上                  = VAK_日別売上_営業日確定_合算_事前入力考慮.総売上                
						, 割引件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.割引件数              
						, 割引金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.割引金額              
						, 値引件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.値引件数              
						, 値引金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.値引金額              
						, 販促券件数              = VAK_日別売上_営業日確定_合算_事前入力考慮.販促券件数            
						, 販促券金額              = VAK_日別売上_営業日確定_合算_事前入力考慮.販促券金額            
						, 純売上                  = VAK_日別売上_営業日確定_合算_事前入力考慮.純売上                
						, ｻｰﾋﾞｽ料                 = VAK_日別売上_営業日確定_合算_事前入力考慮.ｻｰﾋﾞｽ料               
						, 外税対象売上            = VAK_日別売上_営業日確定_合算_事前入力考慮.外税対象売上          
						, 内税対象売上            = VAK_日別売上_営業日確定_合算_事前入力考慮.内税対象売上          
						, 非課税対象売上          = VAK_日別売上_営業日確定_合算_事前入力考慮.非課税対象売上        
						, 消費税                  = VAK_日別売上_営業日確定_合算_事前入力考慮.消費税                
						, 内税消費税              = VAK_日別売上_営業日確定_合算_事前入力考慮.内税消費税            
						, 組数                    = VAK_日別売上_営業日確定_合算_事前入力考慮.組数                  
						, 客数                    = VAK_日別売上_営業日確定_合算_事前入力考慮.客数                  
						, 現金売上件数            = VAK_日別売上_営業日確定_合算_事前入力考慮.現金売上件数          
						, 現金売上金額            = VAK_日別売上_営業日確定_合算_事前入力考慮.現金売上金額          
						, ｸﾚｼﾞｯﾄ売上件数          = VAK_日別売上_営業日確定_合算_事前入力考慮.ｸﾚｼﾞｯﾄ売上件数        
						, ｸﾚｼﾞｯﾄ売上金額          = VAK_日別売上_営業日確定_合算_事前入力考慮.ｸﾚｼﾞｯﾄ売上金額        
						, 金券売上件数            = VAK_日別売上_営業日確定_合算_事前入力考慮.金券売上件数          
						, 金券売上金額            = VAK_日別売上_営業日確定_合算_事前入力考慮.金券売上金額          
						, ｸｰﾎﾟﾝ売上釣銭あり件数   = VAK_日別売上_営業日確定_合算_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭あり件数 
						, ｸｰﾎﾟﾝ売上釣銭あり金額   = VAK_日別売上_営業日確定_合算_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭あり金額 
						, ｸｰﾎﾟﾝ売上釣銭なし件数   = VAK_日別売上_営業日確定_合算_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭なし件数 
						, ｸｰﾎﾟﾝ売上釣銭なし金額   = VAK_日別売上_営業日確定_合算_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭なし金額 
						, 掛売売上件数            = VAK_日別売上_営業日確定_合算_事前入力考慮.掛売売上件数          
						, 掛売売上金額            = VAK_日別売上_営業日確定_合算_事前入力考慮.掛売売上金額          
						, 端数値引件数            = VAK_日別売上_営業日確定_合算_事前入力考慮.端数値引件数          
						, 端数値引金額            = VAK_日別売上_営業日確定_合算_事前入力考慮.端数値引金額          
						, 戻し件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.戻し件数              
						, 戻し金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.戻し金額              
						, 訂正件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.訂正件数              
						, 訂正金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.訂正金額              
						, 準備金                  = VAK_日別売上_営業日確定_合算_事前入力考慮.準備金                
						, 入金件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.入金件数              
						, 入金金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.入金金額              
						, 出金件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.出金件数              
						, 出金金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.出金金額              
						, 返金件数                = VAK_日別売上_営業日確定_合算_事前入力考慮.返金件数              
						, 返金金額                = VAK_日別売上_営業日確定_合算_事前入力考慮.返金金額              
						, ﾚｼﾞ残高                 = VAK_日別売上_営業日確定_合算_事前入力考慮.ﾚｼﾞ残高               
						, 銀行入金額              = VAK_日別売上_営業日確定_合算_事前入力考慮.銀行入金額            
						, 釣銭回収額              = VAK_日別売上_営業日確定_合算_事前入力考慮.釣銭回収額            
						, 過不足                  = VAK_日別売上_営業日確定_合算_事前入力考慮.過不足                
						, 仕入準備金              = VAK_日別売上_営業日確定_合算_事前入力考慮.仕入準備金            
						, 仕入金                  = VAK_日別売上_営業日確定_合算_事前入力考慮.仕入金                
						, 繰越準備金              = VAK_日別売上_営業日確定_合算_事前入力考慮.繰越準備金            
						, 入金後過不足            = VAK_日別売上_営業日確定_合算_事前入力考慮.入金後過不足          
						, 金種10000               = VAK_日別売上_営業日確定_合算_事前入力考慮.金種10000             
						, 金種5000                = VAK_日別売上_営業日確定_合算_事前入力考慮.金種5000              
						, 金種2000                = VAK_日別売上_営業日確定_合算_事前入力考慮.金種2000              
						, 金種1000                = VAK_日別売上_営業日確定_合算_事前入力考慮.金種1000              
						, 金種500                 = VAK_日別売上_営業日確定_合算_事前入力考慮.金種500               
						, 金種100                 = VAK_日別売上_営業日確定_合算_事前入力考慮.金種100               
						, 金種50                  = VAK_日別売上_営業日確定_合算_事前入力考慮.金種50                
						, 金種10                  = VAK_日別売上_営業日確定_合算_事前入力考慮.金種10                
						, 金種5                   = VAK_日別売上_営業日確定_合算_事前入力考慮.金種5                 
						, 金種1                   = VAK_日別売上_営業日確定_合算_事前入力考慮.金種1                 
						, 値割引税                = VAK_日別売上_営業日確定_合算_事前入力考慮.値割引税              
						, ﾕｰｻﾞID                  = @UserID
						, 更新日付                = @varSysDate
						, 外税対象売上_標準税率分 = VAK_日別売上_営業日確定_合算_事前入力考慮.外税対象売上_標準税率分
						, 外税対象売上_軽減税率分 = VAK_日別売上_営業日確定_合算_事前入力考慮.外税対象売上_軽減税率分
						, 内税対象売上_標準税率分 = VAK_日別売上_営業日確定_合算_事前入力考慮.内税対象売上_標準税率分
						, 内税対象売上_軽減税率分 = VAK_日別売上_営業日確定_合算_事前入力考慮.内税対象売上_軽減税率分
						, 消費税_標準税率分       = VAK_日別売上_営業日確定_合算_事前入力考慮.消費税_標準税率分
						, 消費税_軽減税率分       = VAK_日別売上_営業日確定_合算_事前入力考慮.消費税_軽減税率分
						, 内税消費税_標準税率分   = VAK_日別売上_営業日確定_合算_事前入力考慮.内税消費税_標準税率分
						, 内税消費税_軽減税率分   = VAK_日別売上_営業日確定_合算_事前入力考慮.内税消費税_軽減税率分
					FROM VAK_日別売上_営業日確定_合算_事前入力考慮
					LEFT JOIN ( 
						SELECT
							AK_日別売上F.企業CD
							, AK_日別売上F.店舗CD
							, AK_日別売上F.売上日
							, 天候 
						FROM AK_日別売上F 
						WHERE AK_日別売上F.企業CD = @numcKigyoCd
						AND AK_日別売上F.店舗CD = @numcTenpoCd
						AND 売上日 = ( 
							SELECT MAX(旧売上日) 
							FROM WAK_履歴F 
							INNER JOIN AK_日別売上F 
							ON WAK_履歴F.企業CD = AK_日別売上F.企業CD 
							AND WAK_履歴F.店舗CD = AK_日別売上F.店舗CD 
							AND WAK_履歴F.旧売上日 = AK_日別売上F.売上日 
							WHERE WAK_履歴F.企業CD = @numcKigyoCd
							AND WAK_履歴F.店舗CD = @numcTenpoCd
							AND 新売上日 = @strcNewYmd
							AND 処理ﾌﾗｸﾞ = 1 
							AND WAK_履歴F.SESSIONID = @WkSessionId
							AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						)
					) AS WK_TENKO 
					ON VAK_日別売上_営業日確定_合算_事前入力考慮.企業CD = WK_TENKO.企業CD 
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.店舗CD = WK_TENKO.店舗CD

					WHERE VAK_日別売上_営業日確定_合算_事前入力考慮.作成日時 = @strcUpdCheckTime
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.SESSIONID = @WkSessionId 
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.企業CD = A_日別売上F.企業CD
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.店舗CD = A_日別売上F.店舗CD
					AND VAK_日別売上_営業日確定_合算_事前入力考慮.売上日 = A_日別売上F.売上日
					AND A_日別売上F.企業CD = @numcKigyoCd
					AND A_日別売上F.店舗CD = @numcTenpoCd
					AND A_日別売上F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
									
				END

			-- ◆◆◆◆◆A_日別売上支払明細F◆◆◆◆◆	
			--０ 【A_日別売上支払明細F】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別売上支払明細F
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			--① A_日別売上支払明細F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別売上支払明細F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別売上支払明細F 登録更新
					INSERT INTO A_日別売上支払明細F
					    SELECT AK_日別売上支払明細F.企業CD, AK_日別売上支払明細F.店舗CD, @strcNewYmd,
					           SUM(計0回数) AS 計0回数, SUM(計0金額) AS 計0金額,
					           SUM(計1回数) AS 計1回数, SUM(計1金額) AS 計1金額, SUM(計2回数) AS 計2回数, SUM(計2金額) AS 計2金額, SUM(計3回数) AS 計3回数, SUM(計3金額) AS 計3金額, SUM(計4回数) AS 計4回数, SUM(計4金額) AS 計4金額, SUM(計5回数) AS 計5回数, SUM(計5金額) AS 計5金額,
					           SUM(計6回数) AS 計6回数, SUM(計6金額) AS 計6金額, SUM(計7回数) AS 計7回数, SUM(計7金額) AS 計7金額, SUM(計8回数) AS 計8回数, SUM(計8金額) AS 計8金額, SUM(計9回数) AS 計9回数, SUM(計9金額) AS 計9金額, SUM(計10回数) AS 計10回数, SUM(計10金額) AS 計10金額,
					           SUM(計11回数) AS 計11回数, SUM(計11金額) AS 計11金額, SUM(計12回数) AS 計12回数, SUM(計12金額) AS 計12金額, SUM(計13回数) AS 計13回数, SUM(計13金額) AS 計13金額, SUM(計14回数) AS 計14回数, SUM(計14金額) AS 計14金額, SUM(計15回数) AS 計15回数, SUM(計15金額) AS 計15金額,
					           SUM(計16回数) AS 計16回数, SUM(計16金額) AS 計16金額, SUM(計17回数) AS 計17回数, SUM(計17金額) AS 計17金額, SUM(計18回数) AS 計18回数, SUM(計18金額) AS 計18金額, SUM(計19回数) AS 計19回数, SUM(計19金額) AS 計19金額, SUM(計20回数) AS 計20回数, SUM(計20金額) AS 計20金額,
					           SUM(計21回数) AS 計21回数, SUM(計21金額) AS 計21金額,
					           @UserID, @varSysDate
					      FROM AK_日別売上支払明細F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別売上支払明細F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別売上支払明細F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別売上支払明細F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別売上支払明細F.企業CD = @numcKigyoCd AND AK_日別売上支払明細F.店舗CD = @numcTenpoCd 
					     GROUP BY AK_日別売上支払明細F.企業CD ,AK_日別売上支払明細F.店舗CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN

					--③-1 A_日別売上支払明細F 更新
					UPDATE A_日別売上支払明細F SET
						A_日別売上支払明細F.計0回数 = A_日別売上支払明細F.計0回数 + WK_AK_日別売上支払明細F.計0回数,
						A_日別売上支払明細F.計0金額 = A_日別売上支払明細F.計0金額 + WK_AK_日別売上支払明細F.計0金額,
						A_日別売上支払明細F.計1回数 = A_日別売上支払明細F.計1回数 + WK_AK_日別売上支払明細F.計1回数,
						A_日別売上支払明細F.計1金額 = A_日別売上支払明細F.計1金額 + WK_AK_日別売上支払明細F.計1金額,
						A_日別売上支払明細F.計2回数 = A_日別売上支払明細F.計2回数 + WK_AK_日別売上支払明細F.計2回数,
						A_日別売上支払明細F.計2金額 = A_日別売上支払明細F.計2金額 + WK_AK_日別売上支払明細F.計2金額,
						A_日別売上支払明細F.計3回数 = A_日別売上支払明細F.計3回数 + WK_AK_日別売上支払明細F.計3回数,
						A_日別売上支払明細F.計3金額 = A_日別売上支払明細F.計3金額 + WK_AK_日別売上支払明細F.計3金額,
						A_日別売上支払明細F.計4回数 = A_日別売上支払明細F.計4回数 + WK_AK_日別売上支払明細F.計4回数,
						A_日別売上支払明細F.計4金額 = A_日別売上支払明細F.計4金額 + WK_AK_日別売上支払明細F.計4金額,
						A_日別売上支払明細F.計5回数 = A_日別売上支払明細F.計5回数 + WK_AK_日別売上支払明細F.計5回数,
						A_日別売上支払明細F.計5金額 = A_日別売上支払明細F.計5金額 + WK_AK_日別売上支払明細F.計5金額,
						A_日別売上支払明細F.計6回数 = A_日別売上支払明細F.計6回数 + WK_AK_日別売上支払明細F.計6回数,
						A_日別売上支払明細F.計6金額 = A_日別売上支払明細F.計6金額 + WK_AK_日別売上支払明細F.計6金額,
						A_日別売上支払明細F.計7回数 = A_日別売上支払明細F.計7回数 + WK_AK_日別売上支払明細F.計7回数,
						A_日別売上支払明細F.計7金額 = A_日別売上支払明細F.計7金額 + WK_AK_日別売上支払明細F.計7金額,
						A_日別売上支払明細F.計8回数 = A_日別売上支払明細F.計8回数 + WK_AK_日別売上支払明細F.計8回数,
						A_日別売上支払明細F.計8金額 = A_日別売上支払明細F.計8金額 + WK_AK_日別売上支払明細F.計8金額,
						A_日別売上支払明細F.計9回数 = A_日別売上支払明細F.計9回数 + WK_AK_日別売上支払明細F.計9回数,
						A_日別売上支払明細F.計9金額 = A_日別売上支払明細F.計9金額 + WK_AK_日別売上支払明細F.計9金額,
						A_日別売上支払明細F.計10回数 = A_日別売上支払明細F.計10回数 + WK_AK_日別売上支払明細F.計10回数,
						A_日別売上支払明細F.計10金額 = A_日別売上支払明細F.計10金額 + WK_AK_日別売上支払明細F.計10金額,
						A_日別売上支払明細F.計11回数 = A_日別売上支払明細F.計11回数 + WK_AK_日別売上支払明細F.計11回数,
						A_日別売上支払明細F.計11金額 = A_日別売上支払明細F.計11金額 + WK_AK_日別売上支払明細F.計11金額,
						A_日別売上支払明細F.計12回数 = A_日別売上支払明細F.計12回数 + WK_AK_日別売上支払明細F.計12回数,
						A_日別売上支払明細F.計12金額 = A_日別売上支払明細F.計12金額 + WK_AK_日別売上支払明細F.計12金額,
						A_日別売上支払明細F.計13回数 = A_日別売上支払明細F.計13回数 + WK_AK_日別売上支払明細F.計13回数,
						A_日別売上支払明細F.計13金額 = A_日別売上支払明細F.計13金額 + WK_AK_日別売上支払明細F.計13金額,
						A_日別売上支払明細F.計14回数 = A_日別売上支払明細F.計14回数 + WK_AK_日別売上支払明細F.計14回数,
						A_日別売上支払明細F.計14金額 = A_日別売上支払明細F.計14金額 + WK_AK_日別売上支払明細F.計14金額,
						A_日別売上支払明細F.計15回数 = A_日別売上支払明細F.計15回数 + WK_AK_日別売上支払明細F.計15回数,
						A_日別売上支払明細F.計15金額 = A_日別売上支払明細F.計15金額 + WK_AK_日別売上支払明細F.計15金額,
						A_日別売上支払明細F.計16回数 = A_日別売上支払明細F.計16回数 + WK_AK_日別売上支払明細F.計16回数,
						A_日別売上支払明細F.計16金額 = A_日別売上支払明細F.計16金額 + WK_AK_日別売上支払明細F.計16金額,
						A_日別売上支払明細F.計17回数 = A_日別売上支払明細F.計17回数 + WK_AK_日別売上支払明細F.計17回数,
						A_日別売上支払明細F.計17金額 = A_日別売上支払明細F.計17金額 + WK_AK_日別売上支払明細F.計17金額,
						A_日別売上支払明細F.計18回数 = A_日別売上支払明細F.計18回数 + WK_AK_日別売上支払明細F.計18回数,
						A_日別売上支払明細F.計18金額 = A_日別売上支払明細F.計18金額 + WK_AK_日別売上支払明細F.計18金額,
						A_日別売上支払明細F.計19回数 = A_日別売上支払明細F.計19回数 + WK_AK_日別売上支払明細F.計19回数,
						A_日別売上支払明細F.計19金額 = A_日別売上支払明細F.計19金額 + WK_AK_日別売上支払明細F.計19金額,
						A_日別売上支払明細F.計20回数 = A_日別売上支払明細F.計20回数 + WK_AK_日別売上支払明細F.計20回数,
						A_日別売上支払明細F.計20金額 = A_日別売上支払明細F.計20金額 + WK_AK_日別売上支払明細F.計20金額,
						A_日別売上支払明細F.計21回数 = A_日別売上支払明細F.計21回数 + WK_AK_日別売上支払明細F.計21回数,
						A_日別売上支払明細F.計21金額 = A_日別売上支払明細F.計21金額 + WK_AK_日別売上支払明細F.計21金額,
						A_日別売上支払明細F.ﾕｰｻﾞID = @UserID,
						A_日別売上支払明細F.更新日付 = @varSysDate
					FROM A_日別売上支払明細F
					INNER JOIN
					(SELECT AK_日別売上支払明細F.企業CD, AK_日別売上支払明細F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
				           SUM(計0回数) AS 計0回数, SUM(計0金額) AS 計0金額,
				           SUM(計1回数) AS 計1回数, SUM(計1金額) AS 計1金額, SUM(計2回数) AS 計2回数, SUM(計2金額) AS 計2金額, SUM(計3回数) AS 計3回数, SUM(計3金額) AS 計3金額, SUM(計4回数) AS 計4回数, SUM(計4金額) AS 計4金額, SUM(計5回数) AS 計5回数, SUM(計5金額) AS 計5金額,
				           SUM(計6回数) AS 計6回数, SUM(計6金額) AS 計6金額, SUM(計7回数) AS 計7回数, SUM(計7金額) AS 計7金額, SUM(計8回数) AS 計8回数, SUM(計8金額) AS 計8金額, SUM(計9回数) AS 計9回数, SUM(計9金額) AS 計9金額, SUM(計10回数) AS 計10回数, SUM(計10金額) AS 計10金額,
				           SUM(計11回数) AS 計11回数, SUM(計11金額) AS 計11金額, SUM(計12回数) AS 計12回数, SUM(計12金額) AS 計12金額, SUM(計13回数) AS 計13回数, SUM(計13金額) AS 計13金額, SUM(計14回数) AS 計14回数, SUM(計14金額) AS 計14金額, SUM(計15回数) AS 計15回数, SUM(計15金額) AS 計15金額,
				           SUM(計16回数) AS 計16回数, SUM(計16金額) AS 計16金額, SUM(計17回数) AS 計17回数, SUM(計17金額) AS 計17金額, SUM(計18回数) AS 計18回数, SUM(計18金額) AS 計18金額, SUM(計19回数) AS 計19回数, SUM(計19金額) AS 計19金額, SUM(計20回数) AS 計20回数, SUM(計20金額) AS 計20金額,
				           SUM(計21回数) AS 計21回数, SUM(計21金額) AS 計21金額
				      FROM AK_日別売上支払明細F
						INNER JOIN WAK_履歴F
						ON WAK_履歴F.企業CD = AK_日別売上支払明細F.企業CD
						AND WAK_履歴F.店舗CD = AK_日別売上支払明細F.店舗CD
						AND WAK_履歴F.旧売上日 = AK_日別売上支払明細F.売上日
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				     WHERE AK_日別売上支払明細F.企業CD = @numcKigyoCd AND AK_日別売上支払明細F.店舗CD = @numcTenpoCd 
				     GROUP BY AK_日別売上支払明細F.企業CD ,AK_日別売上支払明細F.店舗CD, WAK_履歴F.新売上日
					) AS WK_AK_日別売上支払明細F
					ON A_日別売上支払明細F.企業CD = WK_AK_日別売上支払明細F.企業CD
					AND A_日別売上支払明細F.店舗CD = WK_AK_日別売上支払明細F.店舗CD
					AND A_日別売上支払明細F.売上日 = WK_AK_日別売上支払明細F.売上日
					WHERE A_日別売上支払明細F.企業CD = @numcKigyoCd AND A_日別売上支払明細F.店舗CD = @numcTenpoCd AND A_日別売上支払明細F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END
				

			-- ◆◆◆◆◆A_日別値引明細F◆◆◆◆◆	
			--０ 【A_日別値引明細F】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別値引明細F
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			--① A_日別値引明細F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別値引明細F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別値引明細F 登録更新
					INSERT INTO A_日別値引明細F
					    SELECT AK_日別値引明細F.企業CD, AK_日別値引明細F.店舗CD, @strcNewYmd,
					           SUM(単品値引回数) AS 単品値引回数, SUM(単品値引金額) AS 単品値引金額, SUM(値引1回数) AS 値引1回数, SUM(値引1金額) AS 値引1金額, SUM(値引2回数) AS 値引2回数, SUM(値引2金額) AS 値引2金額, SUM(値引3回数) AS 値引3回数, SUM(値引3金額) AS 値引3金額,
					           SUM(値引4回数) AS 値引4回数, SUM(値引4金額) AS 値引4金額, SUM(値引5回数) AS 値引5回数, SUM(値引5金額) AS 値引5金額, SUM(値引6回数) AS 値引6回数, SUM(値引6金額) AS 値引6金額, SUM(値引7回数) AS 値引7回数, SUM(値引7金額) AS 値引7金額, 
					           SUM(値引8回数) AS 値引8回数, SUM(値引8金額) AS 値引8金額, SUM(値引9回数) AS 値引9回数, SUM(値引9金額) AS 値引9金額, SUM(値引10回数) AS 値引10回数, SUM(値引10金額) AS 値引10金額, SUM(値引11回数) AS 値引11回数, SUM(値引11金額) AS 値引11金額,
					           SUM(値引12回数) AS 値引12回数, SUM(値引12金額) AS 値引12金額, SUM(値引13回数) AS 値引13回数, SUM(値引13金額) AS 値引13金額, SUM(値引14回数) AS 値引14回数, SUM(値引14金額) AS 値引14金額, SUM(値引15回数) AS 値引15回数, SUM(値引15金額) AS 値引15金額,
					           @UserID, @varSysDate
					      FROM AK_日別値引明細F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別値引明細F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別値引明細F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別値引明細F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別値引明細F.企業CD = @numcKigyoCd AND AK_日別値引明細F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別値引明細F.企業CD, AK_日別値引明細F.店舗CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別値引明細F 更新
					UPDATE A_日別値引明細F SET
						A_日別値引明細F.単品値引回数 = A_日別値引明細F.単品値引回数 + WK_AK_日別値引明細F.単品値引回数,
						A_日別値引明細F.単品値引金額 = A_日別値引明細F.単品値引金額 + WK_AK_日別値引明細F.単品値引金額,
						A_日別値引明細F.値引1回数 = A_日別値引明細F.値引1回数 + WK_AK_日別値引明細F.値引1回数,
						A_日別値引明細F.値引1金額 = A_日別値引明細F.値引1金額 + WK_AK_日別値引明細F.値引1金額,
						A_日別値引明細F.値引2回数 = A_日別値引明細F.値引2回数 + WK_AK_日別値引明細F.値引2回数,
						A_日別値引明細F.値引2金額 = A_日別値引明細F.値引2金額 + WK_AK_日別値引明細F.値引2金額,
						A_日別値引明細F.値引3回数 = A_日別値引明細F.値引3回数 + WK_AK_日別値引明細F.値引3回数,
						A_日別値引明細F.値引3金額 = A_日別値引明細F.値引3金額 + WK_AK_日別値引明細F.値引3金額,
						A_日別値引明細F.値引4回数 = A_日別値引明細F.値引4回数 + WK_AK_日別値引明細F.値引4回数,
						A_日別値引明細F.値引4金額 = A_日別値引明細F.値引4金額 + WK_AK_日別値引明細F.値引4金額,
						A_日別値引明細F.値引5回数 = A_日別値引明細F.値引5回数 + WK_AK_日別値引明細F.値引5回数,
						A_日別値引明細F.値引5金額 = A_日別値引明細F.値引5金額 + WK_AK_日別値引明細F.値引5金額,
						A_日別値引明細F.値引6回数 = A_日別値引明細F.値引6回数 + WK_AK_日別値引明細F.値引6回数,
						A_日別値引明細F.値引6金額 = A_日別値引明細F.値引6金額 + WK_AK_日別値引明細F.値引6金額,
						A_日別値引明細F.値引7回数 = A_日別値引明細F.値引7回数 + WK_AK_日別値引明細F.値引7回数,
						A_日別値引明細F.値引7金額 = A_日別値引明細F.値引7金額 + WK_AK_日別値引明細F.値引7金額,
						A_日別値引明細F.値引8回数 = A_日別値引明細F.値引8回数 + WK_AK_日別値引明細F.値引8回数,
						A_日別値引明細F.値引8金額 = A_日別値引明細F.値引8金額 + WK_AK_日別値引明細F.値引8金額,
						A_日別値引明細F.値引9回数 = A_日別値引明細F.値引9回数 + WK_AK_日別値引明細F.値引9回数,
						A_日別値引明細F.値引9金額 = A_日別値引明細F.値引9金額 + WK_AK_日別値引明細F.値引9金額,
						A_日別値引明細F.値引10回数 = A_日別値引明細F.値引10回数 + WK_AK_日別値引明細F.値引10回数,
						A_日別値引明細F.値引10金額 = A_日別値引明細F.値引10金額 + WK_AK_日別値引明細F.値引10金額,
						A_日別値引明細F.値引11回数 = A_日別値引明細F.値引11回数 + WK_AK_日別値引明細F.値引11回数,
						A_日別値引明細F.値引11金額 = A_日別値引明細F.値引11金額 + WK_AK_日別値引明細F.値引11金額,
						A_日別値引明細F.値引12回数 = A_日別値引明細F.値引12回数 + WK_AK_日別値引明細F.値引12回数,
						A_日別値引明細F.値引12金額 = A_日別値引明細F.値引12金額 + WK_AK_日別値引明細F.値引12金額,
						A_日別値引明細F.値引13回数 = A_日別値引明細F.値引13回数 + WK_AK_日別値引明細F.値引13回数,
						A_日別値引明細F.値引13金額 = A_日別値引明細F.値引13金額 + WK_AK_日別値引明細F.値引13金額,
						A_日別値引明細F.値引14回数 = A_日別値引明細F.値引14回数 + WK_AK_日別値引明細F.値引14回数,
						A_日別値引明細F.値引14金額 = A_日別値引明細F.値引14金額 + WK_AK_日別値引明細F.値引14金額,
						A_日別値引明細F.値引15回数 = A_日別値引明細F.値引15回数 + WK_AK_日別値引明細F.値引15回数,
						A_日別値引明細F.値引15金額 = A_日別値引明細F.値引15金額 + WK_AK_日別値引明細F.値引15金額,
						A_日別値引明細F.ﾕｰｻﾞID = @UserID,
						A_日別値引明細F.更新日付 = @varSysDate
					FROM A_日別値引明細F
					INNER JOIN
					(SELECT AK_日別値引明細F.企業CD, AK_日別値引明細F.店舗CD, WAK_履歴F.新売上日 AS 売上日,
					           SUM(単品値引回数) AS 単品値引回数, SUM(単品値引金額) AS 単品値引金額, SUM(値引1回数) AS 値引1回数, SUM(値引1金額) AS 値引1金額, SUM(値引2回数) AS 値引2回数, SUM(値引2金額) AS 値引2金額, SUM(値引3回数) AS 値引3回数, SUM(値引3金額) AS 値引3金額,
					           SUM(値引4回数) AS 値引4回数, SUM(値引4金額) AS 値引4金額, SUM(値引5回数) AS 値引5回数, SUM(値引5金額) AS 値引5金額, SUM(値引6回数) AS 値引6回数, SUM(値引6金額) AS 値引6金額, SUM(値引7回数) AS 値引7回数, SUM(値引7金額) AS 値引7金額, 
					           SUM(値引8回数) AS 値引8回数, SUM(値引8金額) AS 値引8金額, SUM(値引9回数) AS 値引9回数, SUM(値引9金額) AS 値引9金額, SUM(値引10回数) AS 値引10回数, SUM(値引10金額) AS 値引10金額, SUM(値引11回数) AS 値引11回数, SUM(値引11金額) AS 値引11金額,
					           SUM(値引12回数) AS 値引12回数, SUM(値引12金額) AS 値引12金額, SUM(値引13回数) AS 値引13回数, SUM(値引13金額) AS 値引13金額, SUM(値引14回数) AS 値引14回数, SUM(値引14金額) AS 値引14金額, SUM(値引15回数) AS 値引15回数, SUM(値引15金額) AS 値引15金額
					      FROM AK_日別値引明細F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別値引明細F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別値引明細F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別値引明細F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別値引明細F.企業CD = @numcKigyoCd AND AK_日別値引明細F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別値引明細F.企業CD, AK_日別値引明細F.店舗CD, WAK_履歴F.新売上日
					) AS WK_AK_日別値引明細F
					ON A_日別値引明細F.企業CD = WK_AK_日別値引明細F.企業CD
					AND A_日別値引明細F.店舗CD = WK_AK_日別値引明細F.店舗CD
					AND A_日別値引明細F.売上日 = WK_AK_日別値引明細F.売上日
					WHERE A_日別値引明細F.企業CD = @numcKigyoCd AND A_日別値引明細F.店舗CD = @numcTenpoCd AND A_日別値引明細F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END


			-- ◆◆◆◆◆A_ｴﾗｰ日別ﾒﾆｭｰF◆◆◆◆◆			
			--①-1 A_ｴﾗｰ日別ﾒﾆｭｰF データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_ｴﾗｰ日別ﾒﾆｭｰF
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			--	①-2 確認ﾌﾗｸﾞ取得
			--	対象のﾃﾞｰﾀに確認ﾌﾗｸﾞ<>1のﾃﾞｰﾀが1件でもあれば未確認(確認ﾌﾗｸﾞ=0)とする
			SELECT @intFlg = COUNT(*) 
			FROM (SELECT AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.確認ﾌﾗｸﾞ
					FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
					INNER JOIN WAK_履歴F
						ON WAK_履歴F.企業CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
						AND WAK_履歴F.店舗CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
						AND WAK_履歴F.旧売上日 = AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId
						AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				UNION ALL
				SELECT A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, A_ｴﾗｰ日別ﾒﾆｭｰF.確認ﾌﾗｸﾞ
					FROM A_ｴﾗｰ日別ﾒﾆｭｰF
					WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = @strcNewYmd
			) WK_ｴﾗｰ日別ﾒﾆｭｰF
			WHERE WK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and WK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
					and (WK_ｴﾗｰ日別ﾒﾆｭｰF.確認ﾌﾗｸﾞ<>1 or WK_ｴﾗｰ日別ﾒﾆｭｰF.確認ﾌﾗｸﾞ is null)
		    IF @@error <> 0 GOTO Error_Back

			IF @intwCnt = 0
				BEGIN				
					--② A_ｴﾗｰ日別ﾒﾆｭｰF 登録
					INSERT INTO A_ｴﾗｰ日別ﾒﾆｭｰF
					    SELECT AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, @strcNewYmd,
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額, 
					           CASE WHEN @intFlg = 0 THEN 1 ELSE 0 END AS 確認ﾌﾗｸﾞ,@UserID, @varSysDate
					      FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
				END
			ELSE
				BEGIN

					--③-1 A_ｴﾗｰ日別ﾒﾆｭｰF 更新
					UPDATE A_ｴﾗｰ日別ﾒﾆｭｰF SET
						A_ｴﾗｰ日別ﾒﾆｭｰF.数量 = (A_ｴﾗｰ日別ﾒﾆｭｰF.数量 + WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.数量),
						A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額 = (A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額 + WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.売価金額),
						A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額 = (A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額 + WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.原価金額),
						A_ｴﾗｰ日別ﾒﾆｭｰF.確認ﾌﾗｸﾞ = CASE WHEN @intFlg = 0 THEN 1 ELSE 0 END,
						A_ｴﾗｰ日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
						A_ｴﾗｰ日別ﾒﾆｭｰF.更新日付 = @varSysDate
					FROM A_ｴﾗｰ日別ﾒﾆｭｰF
					INNER JOIN
					(SELECT AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD,WAK_履歴F.新売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					) AS WK_AK_ｴﾗｰ日別ﾒﾆｭｰF
					ON A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.売価 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.売価
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.原価 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.原価
					WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd AND A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_ｴﾗｰ日別ﾒﾆｭｰF
					SELECT WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD , WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD , WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日 ,
				           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
				           数量, 売価, 原価, 売価金額, 原価金額, CASE WHEN @intFlg = 0 THEN 1 ELSE 0 END AS 確認ﾌﾗｸﾞ, 
					           @UserID, @varSysDate
						FROM
					    (SELECT AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					           SUM(数量) AS 数量, 売価, 原価, SUM(売価金額) AS 売価金額, SUM(原価金額) AS 原価金額
					      FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
							AND WAK_履歴F.店舗CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
							AND WAK_履歴F.旧売上日 = AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
					     GROUP BY AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD,WAK_履歴F.新売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価
					    ) AS WK_AK_ｴﾗｰ日別ﾒﾆｭｰF
					    WHERE NOT EXISTS
						(SELECT * FROM A_ｴﾗｰ日別ﾒﾆｭｰF
						WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD 
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD 
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.売価 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.売価
						AND A_ｴﾗｰ日別ﾒﾆｭｰF.原価 = WK_AK_ｴﾗｰ日別ﾒﾆｭｰF.原価
					    )
					IF @@error <> 0 GOTO Error_Back
				END
			

			-- ◆◆◆◆◆A_日別売上支払明細F2◆◆◆◆◆
			--０ 【A_日別売上支払明細F2】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別売上支払明細F2
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			--① A_日別売上支払明細F2 データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別売上支払明細F2
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN				
					--② A_日別売上支払明細F2 登録
					INSERT INTO A_日別売上支払明細F2
					    SELECT AK_日別売上支払明細F2.企業CD, AK_日別売上支払明細F2.店舗CD, @strcNewYmd,
						       SUM(計22回数) AS 計22回数, SUM(計22金額) AS 計22金額, SUM(計23回数) AS 計23回数, SUM(計23金額) AS 計23金額, SUM(計24回数) AS 計24回数, SUM(計24金額) AS 計24金額, SUM(計25回数) AS 計25回数, SUM(計25金額) AS 計25金額, SUM(計26回数) AS 計26回数, SUM(計26金額) AS 計26金額, 
							   SUM(計27回数) AS 計27回数, SUM(計27金額) AS 計27金額, SUM(計28回数) AS 計28回数, SUM(計28金額) AS 計28金額, SUM(計29回数) AS 計29回数, SUM(計29金額) AS 計29金額, SUM(計30回数) AS 計30回数, SUM(計30金額) AS 計30金額, SUM(計31回数) AS 計31回数, SUM(計31金額) AS 計31金額, 
							   SUM(計32回数) AS 計32回数, SUM(計32金額) AS 計32金額, SUM(計33回数) AS 計33回数, SUM(計33金額) AS 計33金額, SUM(計34回数) AS 計34回数, SUM(計34金額) AS 計34金額, SUM(計35回数) AS 計35回数, SUM(計35金額) AS 計35金額, SUM(計36回数) AS 計36回数, SUM(計36金額) AS 計36金額, 
							   SUM(計37回数) AS 計37回数, SUM(計37金額) AS 計37金額, SUM(計38回数) AS 計38回数, SUM(計38金額) AS 計38金額, SUM(計39回数) AS 計39回数, SUM(計39金額) AS 計39金額, SUM(計40回数) AS 計40回数, SUM(計40金額) AS 計40金額, SUM(計41回数) AS 計41回数, SUM(計41金額) AS 計41金額, 
						       SUM(計42回数) AS 計42回数, SUM(計42金額) AS 計42金額, SUM(計43回数) AS 計43回数, SUM(計43金額) AS 計43金額, SUM(計44回数) AS 計44回数, SUM(計44金額) AS 計44金額, SUM(計45回数) AS 計45回数, SUM(計45金額) AS 計45金額, SUM(計46回数) AS 計46回数, SUM(計46金額) AS 計46金額, 
							   SUM(計47回数) AS 計47回数, SUM(計47金額) AS 計47金額, SUM(計48回数) AS 計48回数, SUM(計48金額) AS 計48金額, SUM(計49回数) AS 計49回数, SUM(計49金額) AS 計49金額, SUM(計50回数) AS 計50回数, SUM(計50金額) AS 計50金額, SUM(計51回数) AS 計51回数, SUM(計51金額) AS 計51金額, 
							   SUM(計52回数) AS 計52回数, SUM(計52金額) AS 計52金額, SUM(計53回数) AS 計53回数, SUM(計53金額) AS 計53金額, SUM(計54回数) AS 計54回数, SUM(計54金額) AS 計54金額, SUM(計55回数) AS 計55回数, SUM(計55金額) AS 計55金額, SUM(計56回数) AS 計56回数, SUM(計56金額) AS 計56金額, 
							   SUM(計57回数) AS 計57回数, SUM(計57金額) AS 計57金額, SUM(計58回数) AS 計58回数, SUM(計58金額) AS 計58金額, SUM(計59回数) AS 計59回数, SUM(計59金額) AS 計59金額, SUM(計60回数) AS 計60回数, SUM(計60金額) AS 計60金額, SUM(計61回数) AS 計61回数, SUM(計61金額) AS 計61金額, 
						       SUM(計62回数) AS 計62回数, SUM(計62金額) AS 計62金額, SUM(計63回数) AS 計63回数, SUM(計63金額) AS 計63金額, SUM(計64回数) AS 計64回数, SUM(計64金額) AS 計64金額, SUM(計65回数) AS 計65回数, SUM(計65金額) AS 計65金額, SUM(計66回数) AS 計66回数, SUM(計66金額) AS 計66金額, 
							   SUM(計67回数) AS 計67回数, SUM(計67金額) AS 計67金額, SUM(計68回数) AS 計68回数, SUM(計68金額) AS 計68金額, SUM(計69回数) AS 計69回数, SUM(計69金額) AS 計69金額, SUM(計70回数) AS 計70回数, SUM(計70金額) AS 計70金額, SUM(計71回数) AS 計71回数, SUM(計71金額) AS 計71金額, 
							   SUM(計72回数) AS 計72回数, SUM(計72金額) AS 計72金額, SUM(計73回数) AS 計73回数, SUM(計73金額) AS 計73金額, SUM(計74回数) AS 計74回数, SUM(計74金額) AS 計74金額, SUM(計75回数) AS 計75回数, SUM(計75金額) AS 計75金額, SUM(計76回数) AS 計76回数, SUM(計76金額) AS 計76金額, 
							   SUM(計77回数) AS 計77回数, SUM(計77金額) AS 計77金額, SUM(計78回数) AS 計78回数, SUM(計78金額) AS 計78金額, SUM(計79回数) AS 計79回数, SUM(計79金額) AS 計79金額, SUM(計80回数) AS 計80回数, SUM(計80金額) AS 計80金額, SUM(計81回数) AS 計81回数, SUM(計81金額) AS 計81金額, 
						       SUM(計82回数) AS 計82回数, SUM(計82金額) AS 計82金額, SUM(計83回数) AS 計83回数, SUM(計83金額) AS 計83金額, SUM(計84回数) AS 計84回数, SUM(計84金額) AS 計84金額, SUM(計85回数) AS 計85回数, SUM(計85金額) AS 計85金額, SUM(計86回数) AS 計86回数, SUM(計86金額) AS 計86金額, 
							   SUM(計87回数) AS 計87回数, SUM(計87金額) AS 計87金額, SUM(計88回数) AS 計88回数, SUM(計88金額) AS 計88金額, SUM(計89回数) AS 計89回数, SUM(計89金額) AS 計89金額, SUM(計90回数) AS 計90回数, SUM(計90金額) AS 計90金額, SUM(計91回数) AS 計91回数, SUM(計91金額) AS 計91金額, 
							   SUM(計92回数) AS 計92回数, SUM(計92金額) AS 計92金額, SUM(計93回数) AS 計93回数, SUM(計93金額) AS 計93金額, SUM(計94回数) AS 計94回数, SUM(計94金額) AS 計94金額, SUM(計95回数) AS 計95回数, SUM(計95金額) AS 計95金額, SUM(計96回数) AS 計96回数, SUM(計96金額) AS 計96金額, 
							   SUM(計97回数) AS 計97回数, SUM(計97金額) AS 計97金額, SUM(計98回数) AS 計98回数, SUM(計98金額) AS 計98金額, SUM(計99回数) AS 計99回数, SUM(計99金額) AS 計99金額,
					           @UserID, @varSysDate
					      FROM AK_日別売上支払明細F2
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別売上支払明細F2.企業CD
							AND WAK_履歴F.店舗CD = AK_日別売上支払明細F2.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別売上支払明細F2.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別売上支払明細F2.企業CD = @numcKigyoCd AND AK_日別売上支払明細F2.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別売上支払明細F2.企業CD, AK_日別売上支払明細F2.店舗CD
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN

					--③-1 A_日別売上支払明細F2 更新
					UPDATE A_日別売上支払明細F2 SET
						A_日別売上支払明細F2.計22回数 = A_日別売上支払明細F2.計22回数 + WK_AK_日別売上支払明細F2.計22回数,
						A_日別売上支払明細F2.計22金額 = A_日別売上支払明細F2.計22金額 + WK_AK_日別売上支払明細F2.計22金額,
						A_日別売上支払明細F2.計23回数 = A_日別売上支払明細F2.計23回数 + WK_AK_日別売上支払明細F2.計23回数,
						A_日別売上支払明細F2.計23金額 = A_日別売上支払明細F2.計23金額 + WK_AK_日別売上支払明細F2.計23金額,
						A_日別売上支払明細F2.計24回数 = A_日別売上支払明細F2.計24回数 + WK_AK_日別売上支払明細F2.計24回数,
						A_日別売上支払明細F2.計24金額 = A_日別売上支払明細F2.計24金額 + WK_AK_日別売上支払明細F2.計24金額,
						A_日別売上支払明細F2.計25回数 = A_日別売上支払明細F2.計25回数 + WK_AK_日別売上支払明細F2.計25回数,
						A_日別売上支払明細F2.計25金額 = A_日別売上支払明細F2.計25金額 + WK_AK_日別売上支払明細F2.計25金額,
						A_日別売上支払明細F2.計26回数 = A_日別売上支払明細F2.計26回数 + WK_AK_日別売上支払明細F2.計26回数,
						A_日別売上支払明細F2.計26金額 = A_日別売上支払明細F2.計26金額 + WK_AK_日別売上支払明細F2.計26金額,
						A_日別売上支払明細F2.計27回数 = A_日別売上支払明細F2.計27回数 + WK_AK_日別売上支払明細F2.計27回数,
						A_日別売上支払明細F2.計27金額 = A_日別売上支払明細F2.計27金額 + WK_AK_日別売上支払明細F2.計27金額,
						A_日別売上支払明細F2.計28回数 = A_日別売上支払明細F2.計28回数 + WK_AK_日別売上支払明細F2.計28回数,
						A_日別売上支払明細F2.計28金額 = A_日別売上支払明細F2.計28金額 + WK_AK_日別売上支払明細F2.計28金額,
						A_日別売上支払明細F2.計29回数 = A_日別売上支払明細F2.計29回数 + WK_AK_日別売上支払明細F2.計29回数,
						A_日別売上支払明細F2.計29金額 = A_日別売上支払明細F2.計29金額 + WK_AK_日別売上支払明細F2.計29金額,
						A_日別売上支払明細F2.計30回数 = A_日別売上支払明細F2.計30回数 + WK_AK_日別売上支払明細F2.計30回数,
						A_日別売上支払明細F2.計30金額 = A_日別売上支払明細F2.計30金額 + WK_AK_日別売上支払明細F2.計30金額,
						A_日別売上支払明細F2.計31回数 = A_日別売上支払明細F2.計31回数 + WK_AK_日別売上支払明細F2.計31回数,
						A_日別売上支払明細F2.計31金額 = A_日別売上支払明細F2.計31金額 + WK_AK_日別売上支払明細F2.計31金額,
						A_日別売上支払明細F2.計32回数 = A_日別売上支払明細F2.計32回数 + WK_AK_日別売上支払明細F2.計32回数,
						A_日別売上支払明細F2.計32金額 = A_日別売上支払明細F2.計32金額 + WK_AK_日別売上支払明細F2.計32金額,
						A_日別売上支払明細F2.計33回数 = A_日別売上支払明細F2.計33回数 + WK_AK_日別売上支払明細F2.計33回数,
						A_日別売上支払明細F2.計33金額 = A_日別売上支払明細F2.計33金額 + WK_AK_日別売上支払明細F2.計33金額,
						A_日別売上支払明細F2.計34回数 = A_日別売上支払明細F2.計34回数 + WK_AK_日別売上支払明細F2.計34回数,
						A_日別売上支払明細F2.計34金額 = A_日別売上支払明細F2.計34金額 + WK_AK_日別売上支払明細F2.計34金額,
						A_日別売上支払明細F2.計35回数 = A_日別売上支払明細F2.計35回数 + WK_AK_日別売上支払明細F2.計35回数,
						A_日別売上支払明細F2.計35金額 = A_日別売上支払明細F2.計35金額 + WK_AK_日別売上支払明細F2.計35金額,
						A_日別売上支払明細F2.計36回数 = A_日別売上支払明細F2.計36回数 + WK_AK_日別売上支払明細F2.計36回数,
						A_日別売上支払明細F2.計36金額 = A_日別売上支払明細F2.計36金額 + WK_AK_日別売上支払明細F2.計36金額,
						A_日別売上支払明細F2.計37回数 = A_日別売上支払明細F2.計37回数 + WK_AK_日別売上支払明細F2.計37回数,
						A_日別売上支払明細F2.計37金額 = A_日別売上支払明細F2.計37金額 + WK_AK_日別売上支払明細F2.計37金額,
						A_日別売上支払明細F2.計38回数 = A_日別売上支払明細F2.計38回数 + WK_AK_日別売上支払明細F2.計38回数,
						A_日別売上支払明細F2.計38金額 = A_日別売上支払明細F2.計38金額 + WK_AK_日別売上支払明細F2.計38金額,
						A_日別売上支払明細F2.計39回数 = A_日別売上支払明細F2.計39回数 + WK_AK_日別売上支払明細F2.計39回数,
						A_日別売上支払明細F2.計39金額 = A_日別売上支払明細F2.計39金額 + WK_AK_日別売上支払明細F2.計39金額,
						A_日別売上支払明細F2.計40回数 = A_日別売上支払明細F2.計40回数 + WK_AK_日別売上支払明細F2.計40回数,
						A_日別売上支払明細F2.計40金額 = A_日別売上支払明細F2.計40金額 + WK_AK_日別売上支払明細F2.計40金額,
						A_日別売上支払明細F2.計41回数 = A_日別売上支払明細F2.計41回数 + WK_AK_日別売上支払明細F2.計41回数,
						A_日別売上支払明細F2.計41金額 = A_日別売上支払明細F2.計41金額 + WK_AK_日別売上支払明細F2.計41金額,
						A_日別売上支払明細F2.計42回数 = A_日別売上支払明細F2.計42回数 + WK_AK_日別売上支払明細F2.計42回数,
						A_日別売上支払明細F2.計42金額 = A_日別売上支払明細F2.計42金額 + WK_AK_日別売上支払明細F2.計42金額,
						A_日別売上支払明細F2.計43回数 = A_日別売上支払明細F2.計43回数 + WK_AK_日別売上支払明細F2.計43回数,
						A_日別売上支払明細F2.計43金額 = A_日別売上支払明細F2.計43金額 + WK_AK_日別売上支払明細F2.計43金額,
						A_日別売上支払明細F2.計44回数 = A_日別売上支払明細F2.計44回数 + WK_AK_日別売上支払明細F2.計44回数,
						A_日別売上支払明細F2.計44金額 = A_日別売上支払明細F2.計44金額 + WK_AK_日別売上支払明細F2.計44金額,
						A_日別売上支払明細F2.計45回数 = A_日別売上支払明細F2.計45回数 + WK_AK_日別売上支払明細F2.計45回数,
						A_日別売上支払明細F2.計45金額 = A_日別売上支払明細F2.計45金額 + WK_AK_日別売上支払明細F2.計45金額,
						A_日別売上支払明細F2.計46回数 = A_日別売上支払明細F2.計46回数 + WK_AK_日別売上支払明細F2.計46回数,
						A_日別売上支払明細F2.計46金額 = A_日別売上支払明細F2.計46金額 + WK_AK_日別売上支払明細F2.計46金額,
						A_日別売上支払明細F2.計47回数 = A_日別売上支払明細F2.計47回数 + WK_AK_日別売上支払明細F2.計47回数,
						A_日別売上支払明細F2.計47金額 = A_日別売上支払明細F2.計47金額 + WK_AK_日別売上支払明細F2.計47金額,
						A_日別売上支払明細F2.計48回数 = A_日別売上支払明細F2.計48回数 + WK_AK_日別売上支払明細F2.計48回数,
						A_日別売上支払明細F2.計48金額 = A_日別売上支払明細F2.計48金額 + WK_AK_日別売上支払明細F2.計48金額,
						A_日別売上支払明細F2.計49回数 = A_日別売上支払明細F2.計49回数 + WK_AK_日別売上支払明細F2.計49回数,
						A_日別売上支払明細F2.計49金額 = A_日別売上支払明細F2.計49金額 + WK_AK_日別売上支払明細F2.計49金額,
						A_日別売上支払明細F2.計50回数 = A_日別売上支払明細F2.計50回数 + WK_AK_日別売上支払明細F2.計50回数,
						A_日別売上支払明細F2.計50金額 = A_日別売上支払明細F2.計50金額 + WK_AK_日別売上支払明細F2.計50金額,
						A_日別売上支払明細F2.計51回数 = A_日別売上支払明細F2.計51回数 + WK_AK_日別売上支払明細F2.計51回数,
						A_日別売上支払明細F2.計51金額 = A_日別売上支払明細F2.計51金額 + WK_AK_日別売上支払明細F2.計51金額,
						A_日別売上支払明細F2.計52回数 = A_日別売上支払明細F2.計52回数 + WK_AK_日別売上支払明細F2.計52回数,
						A_日別売上支払明細F2.計52金額 = A_日別売上支払明細F2.計52金額 + WK_AK_日別売上支払明細F2.計52金額,
						A_日別売上支払明細F2.計53回数 = A_日別売上支払明細F2.計53回数 + WK_AK_日別売上支払明細F2.計53回数,
						A_日別売上支払明細F2.計53金額 = A_日別売上支払明細F2.計53金額 + WK_AK_日別売上支払明細F2.計53金額,
						A_日別売上支払明細F2.計54回数 = A_日別売上支払明細F2.計54回数 + WK_AK_日別売上支払明細F2.計54回数,
						A_日別売上支払明細F2.計54金額 = A_日別売上支払明細F2.計54金額 + WK_AK_日別売上支払明細F2.計54金額,
						A_日別売上支払明細F2.計55回数 = A_日別売上支払明細F2.計55回数 + WK_AK_日別売上支払明細F2.計55回数,
						A_日別売上支払明細F2.計55金額 = A_日別売上支払明細F2.計55金額 + WK_AK_日別売上支払明細F2.計55金額,
						A_日別売上支払明細F2.計56回数 = A_日別売上支払明細F2.計56回数 + WK_AK_日別売上支払明細F2.計56回数,
						A_日別売上支払明細F2.計56金額 = A_日別売上支払明細F2.計56金額 + WK_AK_日別売上支払明細F2.計56金額,
						A_日別売上支払明細F2.計57回数 = A_日別売上支払明細F2.計57回数 + WK_AK_日別売上支払明細F2.計57回数,
						A_日別売上支払明細F2.計57金額 = A_日別売上支払明細F2.計57金額 + WK_AK_日別売上支払明細F2.計57金額,
						A_日別売上支払明細F2.計58回数 = A_日別売上支払明細F2.計58回数 + WK_AK_日別売上支払明細F2.計58回数,
						A_日別売上支払明細F2.計58金額 = A_日別売上支払明細F2.計58金額 + WK_AK_日別売上支払明細F2.計58金額,
						A_日別売上支払明細F2.計59回数 = A_日別売上支払明細F2.計59回数 + WK_AK_日別売上支払明細F2.計59回数,
						A_日別売上支払明細F2.計59金額 = A_日別売上支払明細F2.計59金額 + WK_AK_日別売上支払明細F2.計59金額,
						A_日別売上支払明細F2.計60回数 = A_日別売上支払明細F2.計60回数 + WK_AK_日別売上支払明細F2.計60回数,
						A_日別売上支払明細F2.計60金額 = A_日別売上支払明細F2.計60金額 + WK_AK_日別売上支払明細F2.計60金額,
						A_日別売上支払明細F2.計61回数 = A_日別売上支払明細F2.計61回数 + WK_AK_日別売上支払明細F2.計61回数,
						A_日別売上支払明細F2.計61金額 = A_日別売上支払明細F2.計61金額 + WK_AK_日別売上支払明細F2.計61金額,
						A_日別売上支払明細F2.計62回数 = A_日別売上支払明細F2.計62回数 + WK_AK_日別売上支払明細F2.計62回数,
						A_日別売上支払明細F2.計62金額 = A_日別売上支払明細F2.計62金額 + WK_AK_日別売上支払明細F2.計62金額,
						A_日別売上支払明細F2.計63回数 = A_日別売上支払明細F2.計63回数 + WK_AK_日別売上支払明細F2.計63回数,
						A_日別売上支払明細F2.計63金額 = A_日別売上支払明細F2.計63金額 + WK_AK_日別売上支払明細F2.計63金額,
						A_日別売上支払明細F2.計64回数 = A_日別売上支払明細F2.計64回数 + WK_AK_日別売上支払明細F2.計64回数,
						A_日別売上支払明細F2.計64金額 = A_日別売上支払明細F2.計64金額 + WK_AK_日別売上支払明細F2.計64金額,
						A_日別売上支払明細F2.計65回数 = A_日別売上支払明細F2.計65回数 + WK_AK_日別売上支払明細F2.計65回数,
						A_日別売上支払明細F2.計65金額 = A_日別売上支払明細F2.計65金額 + WK_AK_日別売上支払明細F2.計65金額,
						A_日別売上支払明細F2.計66回数 = A_日別売上支払明細F2.計66回数 + WK_AK_日別売上支払明細F2.計66回数,
						A_日別売上支払明細F2.計66金額 = A_日別売上支払明細F2.計66金額 + WK_AK_日別売上支払明細F2.計66金額,
						A_日別売上支払明細F2.計67回数 = A_日別売上支払明細F2.計67回数 + WK_AK_日別売上支払明細F2.計67回数,
						A_日別売上支払明細F2.計67金額 = A_日別売上支払明細F2.計67金額 + WK_AK_日別売上支払明細F2.計67金額,
						A_日別売上支払明細F2.計68回数 = A_日別売上支払明細F2.計68回数 + WK_AK_日別売上支払明細F2.計68回数,
						A_日別売上支払明細F2.計68金額 = A_日別売上支払明細F2.計68金額 + WK_AK_日別売上支払明細F2.計68金額,
						A_日別売上支払明細F2.計69回数 = A_日別売上支払明細F2.計69回数 + WK_AK_日別売上支払明細F2.計69回数,
						A_日別売上支払明細F2.計69金額 = A_日別売上支払明細F2.計69金額 + WK_AK_日別売上支払明細F2.計69金額,
						A_日別売上支払明細F2.計70回数 = A_日別売上支払明細F2.計70回数 + WK_AK_日別売上支払明細F2.計70回数,
						A_日別売上支払明細F2.計70金額 = A_日別売上支払明細F2.計70金額 + WK_AK_日別売上支払明細F2.計70金額,
						A_日別売上支払明細F2.計71回数 = A_日別売上支払明細F2.計71回数 + WK_AK_日別売上支払明細F2.計71回数,
						A_日別売上支払明細F2.計71金額 = A_日別売上支払明細F2.計71金額 + WK_AK_日別売上支払明細F2.計71金額,
						A_日別売上支払明細F2.計72回数 = A_日別売上支払明細F2.計72回数 + WK_AK_日別売上支払明細F2.計72回数,
						A_日別売上支払明細F2.計72金額 = A_日別売上支払明細F2.計72金額 + WK_AK_日別売上支払明細F2.計72金額,
						A_日別売上支払明細F2.計73回数 = A_日別売上支払明細F2.計73回数 + WK_AK_日別売上支払明細F2.計73回数,
						A_日別売上支払明細F2.計73金額 = A_日別売上支払明細F2.計73金額 + WK_AK_日別売上支払明細F2.計73金額,
						A_日別売上支払明細F2.計74回数 = A_日別売上支払明細F2.計74回数 + WK_AK_日別売上支払明細F2.計74回数,
						A_日別売上支払明細F2.計74金額 = A_日別売上支払明細F2.計74金額 + WK_AK_日別売上支払明細F2.計74金額,
						A_日別売上支払明細F2.計75回数 = A_日別売上支払明細F2.計75回数 + WK_AK_日別売上支払明細F2.計75回数,
						A_日別売上支払明細F2.計75金額 = A_日別売上支払明細F2.計75金額 + WK_AK_日別売上支払明細F2.計75金額,
						A_日別売上支払明細F2.計76回数 = A_日別売上支払明細F2.計76回数 + WK_AK_日別売上支払明細F2.計76回数,
						A_日別売上支払明細F2.計76金額 = A_日別売上支払明細F2.計76金額 + WK_AK_日別売上支払明細F2.計76金額,
						A_日別売上支払明細F2.計77回数 = A_日別売上支払明細F2.計77回数 + WK_AK_日別売上支払明細F2.計77回数,
						A_日別売上支払明細F2.計77金額 = A_日別売上支払明細F2.計77金額 + WK_AK_日別売上支払明細F2.計77金額,
						A_日別売上支払明細F2.計78回数 = A_日別売上支払明細F2.計78回数 + WK_AK_日別売上支払明細F2.計78回数,
						A_日別売上支払明細F2.計78金額 = A_日別売上支払明細F2.計78金額 + WK_AK_日別売上支払明細F2.計78金額,
						A_日別売上支払明細F2.計79回数 = A_日別売上支払明細F2.計79回数 + WK_AK_日別売上支払明細F2.計79回数,
						A_日別売上支払明細F2.計79金額 = A_日別売上支払明細F2.計79金額 + WK_AK_日別売上支払明細F2.計79金額,
						A_日別売上支払明細F2.計80回数 = A_日別売上支払明細F2.計80回数 + WK_AK_日別売上支払明細F2.計80回数,
						A_日別売上支払明細F2.計80金額 = A_日別売上支払明細F2.計80金額 + WK_AK_日別売上支払明細F2.計80金額,
						A_日別売上支払明細F2.計81回数 = A_日別売上支払明細F2.計81回数 + WK_AK_日別売上支払明細F2.計81回数,
						A_日別売上支払明細F2.計81金額 = A_日別売上支払明細F2.計81金額 + WK_AK_日別売上支払明細F2.計81金額,
						A_日別売上支払明細F2.計82回数 = A_日別売上支払明細F2.計82回数 + WK_AK_日別売上支払明細F2.計82回数,
						A_日別売上支払明細F2.計82金額 = A_日別売上支払明細F2.計82金額 + WK_AK_日別売上支払明細F2.計82金額,
						A_日別売上支払明細F2.計83回数 = A_日別売上支払明細F2.計83回数 + WK_AK_日別売上支払明細F2.計83回数,
						A_日別売上支払明細F2.計83金額 = A_日別売上支払明細F2.計83金額 + WK_AK_日別売上支払明細F2.計83金額,
						A_日別売上支払明細F2.計84回数 = A_日別売上支払明細F2.計84回数 + WK_AK_日別売上支払明細F2.計84回数,
						A_日別売上支払明細F2.計84金額 = A_日別売上支払明細F2.計84金額 + WK_AK_日別売上支払明細F2.計84金額,
						A_日別売上支払明細F2.計85回数 = A_日別売上支払明細F2.計85回数 + WK_AK_日別売上支払明細F2.計85回数,
						A_日別売上支払明細F2.計85金額 = A_日別売上支払明細F2.計85金額 + WK_AK_日別売上支払明細F2.計85金額,
						A_日別売上支払明細F2.計86回数 = A_日別売上支払明細F2.計86回数 + WK_AK_日別売上支払明細F2.計86回数,
						A_日別売上支払明細F2.計86金額 = A_日別売上支払明細F2.計86金額 + WK_AK_日別売上支払明細F2.計86金額,
						A_日別売上支払明細F2.計87回数 = A_日別売上支払明細F2.計87回数 + WK_AK_日別売上支払明細F2.計87回数,
						A_日別売上支払明細F2.計87金額 = A_日別売上支払明細F2.計87金額 + WK_AK_日別売上支払明細F2.計87金額,
						A_日別売上支払明細F2.計88回数 = A_日別売上支払明細F2.計88回数 + WK_AK_日別売上支払明細F2.計88回数,
						A_日別売上支払明細F2.計88金額 = A_日別売上支払明細F2.計88金額 + WK_AK_日別売上支払明細F2.計88金額,
						A_日別売上支払明細F2.計89回数 = A_日別売上支払明細F2.計89回数 + WK_AK_日別売上支払明細F2.計89回数,
						A_日別売上支払明細F2.計89金額 = A_日別売上支払明細F2.計89金額 + WK_AK_日別売上支払明細F2.計89金額,
						A_日別売上支払明細F2.計90回数 = A_日別売上支払明細F2.計90回数 + WK_AK_日別売上支払明細F2.計90回数,
						A_日別売上支払明細F2.計90金額 = A_日別売上支払明細F2.計90金額 + WK_AK_日別売上支払明細F2.計90金額,
						A_日別売上支払明細F2.計91回数 = A_日別売上支払明細F2.計91回数 + WK_AK_日別売上支払明細F2.計91回数,
						A_日別売上支払明細F2.計91金額 = A_日別売上支払明細F2.計91金額 + WK_AK_日別売上支払明細F2.計91金額,
						A_日別売上支払明細F2.計92回数 = A_日別売上支払明細F2.計92回数 + WK_AK_日別売上支払明細F2.計92回数,
						A_日別売上支払明細F2.計92金額 = A_日別売上支払明細F2.計92金額 + WK_AK_日別売上支払明細F2.計92金額,
						A_日別売上支払明細F2.計93回数 = A_日別売上支払明細F2.計93回数 + WK_AK_日別売上支払明細F2.計93回数,
						A_日別売上支払明細F2.計93金額 = A_日別売上支払明細F2.計93金額 + WK_AK_日別売上支払明細F2.計93金額,
						A_日別売上支払明細F2.計94回数 = A_日別売上支払明細F2.計94回数 + WK_AK_日別売上支払明細F2.計94回数,
						A_日別売上支払明細F2.計94金額 = A_日別売上支払明細F2.計94金額 + WK_AK_日別売上支払明細F2.計94金額,
						A_日別売上支払明細F2.計95回数 = A_日別売上支払明細F2.計95回数 + WK_AK_日別売上支払明細F2.計95回数,
						A_日別売上支払明細F2.計95金額 = A_日別売上支払明細F2.計95金額 + WK_AK_日別売上支払明細F2.計95金額,
						A_日別売上支払明細F2.計96回数 = A_日別売上支払明細F2.計96回数 + WK_AK_日別売上支払明細F2.計96回数,
						A_日別売上支払明細F2.計96金額 = A_日別売上支払明細F2.計96金額 + WK_AK_日別売上支払明細F2.計96金額,
						A_日別売上支払明細F2.計97回数 = A_日別売上支払明細F2.計97回数 + WK_AK_日別売上支払明細F2.計97回数,
						A_日別売上支払明細F2.計97金額 = A_日別売上支払明細F2.計97金額 + WK_AK_日別売上支払明細F2.計97金額,
						A_日別売上支払明細F2.計98回数 = A_日別売上支払明細F2.計98回数 + WK_AK_日別売上支払明細F2.計98回数,
						A_日別売上支払明細F2.計98金額 = A_日別売上支払明細F2.計98金額 + WK_AK_日別売上支払明細F2.計98金額,
						A_日別売上支払明細F2.計99回数 = A_日別売上支払明細F2.計99回数 + WK_AK_日別売上支払明細F2.計99回数,
						A_日別売上支払明細F2.計99金額 = A_日別売上支払明細F2.計99金額 + WK_AK_日別売上支払明細F2.計99金額,
						A_日別売上支払明細F2.ﾕｰｻﾞID = @UserID,
						A_日別売上支払明細F2.更新日付 = @varSysDate
					FROM A_日別売上支払明細F2
					INNER JOIN
					(SELECT AK_日別売上支払明細F2.企業CD, AK_日別売上支払明細F2.店舗CD, WAK_履歴F.新売上日 AS 売上日,
						       SUM(計22回数) AS 計22回数, SUM(計22金額) AS 計22金額, SUM(計23回数) AS 計23回数, SUM(計23金額) AS 計23金額, SUM(計24回数) AS 計24回数, SUM(計24金額) AS 計24金額, SUM(計25回数) AS 計25回数, SUM(計25金額) AS 計25金額, SUM(計26回数) AS 計26回数, SUM(計26金額) AS 計26金額, 
							   SUM(計27回数) AS 計27回数, SUM(計27金額) AS 計27金額, SUM(計28回数) AS 計28回数, SUM(計28金額) AS 計28金額, SUM(計29回数) AS 計29回数, SUM(計29金額) AS 計29金額, SUM(計30回数) AS 計30回数, SUM(計30金額) AS 計30金額, SUM(計31回数) AS 計31回数, SUM(計31金額) AS 計31金額, 
							   SUM(計32回数) AS 計32回数, SUM(計32金額) AS 計32金額, SUM(計33回数) AS 計33回数, SUM(計33金額) AS 計33金額, SUM(計34回数) AS 計34回数, SUM(計34金額) AS 計34金額, SUM(計35回数) AS 計35回数, SUM(計35金額) AS 計35金額, SUM(計36回数) AS 計36回数, SUM(計36金額) AS 計36金額, 
							   SUM(計37回数) AS 計37回数, SUM(計37金額) AS 計37金額, SUM(計38回数) AS 計38回数, SUM(計38金額) AS 計38金額, SUM(計39回数) AS 計39回数, SUM(計39金額) AS 計39金額, SUM(計40回数) AS 計40回数, SUM(計40金額) AS 計40金額, SUM(計41回数) AS 計41回数, SUM(計41金額) AS 計41金額, 
						       SUM(計42回数) AS 計42回数, SUM(計42金額) AS 計42金額, SUM(計43回数) AS 計43回数, SUM(計43金額) AS 計43金額, SUM(計44回数) AS 計44回数, SUM(計44金額) AS 計44金額, SUM(計45回数) AS 計45回数, SUM(計45金額) AS 計45金額, SUM(計46回数) AS 計46回数, SUM(計46金額) AS 計46金額, 
							   SUM(計47回数) AS 計47回数, SUM(計47金額) AS 計47金額, SUM(計48回数) AS 計48回数, SUM(計48金額) AS 計48金額, SUM(計49回数) AS 計49回数, SUM(計49金額) AS 計49金額, SUM(計50回数) AS 計50回数, SUM(計50金額) AS 計50金額, SUM(計51回数) AS 計51回数, SUM(計51金額) AS 計51金額, 
							   SUM(計52回数) AS 計52回数, SUM(計52金額) AS 計52金額, SUM(計53回数) AS 計53回数, SUM(計53金額) AS 計53金額, SUM(計54回数) AS 計54回数, SUM(計54金額) AS 計54金額, SUM(計55回数) AS 計55回数, SUM(計55金額) AS 計55金額, SUM(計56回数) AS 計56回数, SUM(計56金額) AS 計56金額, 
							   SUM(計57回数) AS 計57回数, SUM(計57金額) AS 計57金額, SUM(計58回数) AS 計58回数, SUM(計58金額) AS 計58金額, SUM(計59回数) AS 計59回数, SUM(計59金額) AS 計59金額, SUM(計60回数) AS 計60回数, SUM(計60金額) AS 計60金額, SUM(計61回数) AS 計61回数, SUM(計61金額) AS 計61金額, 
						       SUM(計62回数) AS 計62回数, SUM(計62金額) AS 計62金額, SUM(計63回数) AS 計63回数, SUM(計63金額) AS 計63金額, SUM(計64回数) AS 計64回数, SUM(計64金額) AS 計64金額, SUM(計65回数) AS 計65回数, SUM(計65金額) AS 計65金額, SUM(計66回数) AS 計66回数, SUM(計66金額) AS 計66金額, 
							   SUM(計67回数) AS 計67回数, SUM(計67金額) AS 計67金額, SUM(計68回数) AS 計68回数, SUM(計68金額) AS 計68金額, SUM(計69回数) AS 計69回数, SUM(計69金額) AS 計69金額, SUM(計70回数) AS 計70回数, SUM(計70金額) AS 計70金額, SUM(計71回数) AS 計71回数, SUM(計71金額) AS 計71金額, 
							   SUM(計72回数) AS 計72回数, SUM(計72金額) AS 計72金額, SUM(計73回数) AS 計73回数, SUM(計73金額) AS 計73金額, SUM(計74回数) AS 計74回数, SUM(計74金額) AS 計74金額, SUM(計75回数) AS 計75回数, SUM(計75金額) AS 計75金額, SUM(計76回数) AS 計76回数, SUM(計76金額) AS 計76金額, 
							   SUM(計77回数) AS 計77回数, SUM(計77金額) AS 計77金額, SUM(計78回数) AS 計78回数, SUM(計78金額) AS 計78金額, SUM(計79回数) AS 計79回数, SUM(計79金額) AS 計79金額, SUM(計80回数) AS 計80回数, SUM(計80金額) AS 計80金額, SUM(計81回数) AS 計81回数, SUM(計81金額) AS 計81金額, 
						       SUM(計82回数) AS 計82回数, SUM(計82金額) AS 計82金額, SUM(計83回数) AS 計83回数, SUM(計83金額) AS 計83金額, SUM(計84回数) AS 計84回数, SUM(計84金額) AS 計84金額, SUM(計85回数) AS 計85回数, SUM(計85金額) AS 計85金額, SUM(計86回数) AS 計86回数, SUM(計86金額) AS 計86金額, 
							   SUM(計87回数) AS 計87回数, SUM(計87金額) AS 計87金額, SUM(計88回数) AS 計88回数, SUM(計88金額) AS 計88金額, SUM(計89回数) AS 計89回数, SUM(計89金額) AS 計89金額, SUM(計90回数) AS 計90回数, SUM(計90金額) AS 計90金額, SUM(計91回数) AS 計91回数, SUM(計91金額) AS 計91金額, 
							   SUM(計92回数) AS 計92回数, SUM(計92金額) AS 計92金額, SUM(計93回数) AS 計93回数, SUM(計93金額) AS 計93金額, SUM(計94回数) AS 計94回数, SUM(計94金額) AS 計94金額, SUM(計95回数) AS 計95回数, SUM(計95金額) AS 計95金額, SUM(計96回数) AS 計96回数, SUM(計96金額) AS 計96金額, 
							   SUM(計97回数) AS 計97回数, SUM(計97金額) AS 計97金額, SUM(計98回数) AS 計98回数, SUM(計98金額) AS 計98金額, SUM(計99回数) AS 計99回数, SUM(計99金額) AS 計99金額
				      FROM AK_日別売上支払明細F2
						INNER JOIN WAK_履歴F
						ON WAK_履歴F.企業CD = AK_日別売上支払明細F2.企業CD
						AND WAK_履歴F.店舗CD = AK_日別売上支払明細F2.店舗CD
						AND WAK_履歴F.旧売上日 = AK_日別売上支払明細F2.売上日
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				     WHERE AK_日別売上支払明細F2.企業CD = @numcKigyoCd AND AK_日別売上支払明細F2.店舗CD = @numcTenpoCd 
				     GROUP BY AK_日別売上支払明細F2.企業CD ,AK_日別売上支払明細F2.店舗CD, WAK_履歴F.新売上日
					) AS WK_AK_日別売上支払明細F2
					ON A_日別売上支払明細F2.企業CD = WK_AK_日別売上支払明細F2.企業CD
					AND A_日別売上支払明細F2.店舗CD = WK_AK_日別売上支払明細F2.店舗CD
					AND A_日別売上支払明細F2.売上日 = WK_AK_日別売上支払明細F2.売上日
					WHERE A_日別売上支払明細F2.企業CD = @numcKigyoCd AND A_日別売上支払明細F2.店舗CD = @numcTenpoCd AND A_日別売上支払明細F2.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END
	

			-- ◆◆◆◆◆A_日別値引明細F2◆◆◆◆◆	
			--０ 【A_日別値引明細F2】
		    SELECT @strCheckTableUpdTime = 更新日付
		      FROM A_日別値引明細F2
		    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd
		    IF @@error <> 0 GOTO Error_Back
			IF @strCheckTableUpdTime > @strcUpdCheckTime
			BEGIN
				SET @intError = 2
				GOTO Error_Back
			END
			
			--① A_日別値引明細F2 データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別値引明細F2
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--② A_日別値引明細F2 登録更新
					-- A_日別値引明細F2 登録
					INSERT INTO A_日別値引明細F2
					    SELECT AK_日別値引明細F2.企業CD, AK_日別値引明細F2.店舗CD, @strcNewYmd,
								SUM(AK_日別値引明細F2.値引16回数) 値引16回数, SUM(AK_日別値引明細F2.値引16金額) 値引16金額, SUM(AK_日別値引明細F2.値引17回数) 値引17回数, SUM(AK_日別値引明細F2.値引17金額) 値引17金額, 
								SUM(AK_日別値引明細F2.値引18回数) 値引18回数, SUM(AK_日別値引明細F2.値引18金額) 値引18金額, SUM(AK_日別値引明細F2.値引19回数) 値引19回数, SUM(AK_日別値引明細F2.値引19金額) 値引19金額, 
								SUM(AK_日別値引明細F2.値引20回数) 値引20回数, SUM(AK_日別値引明細F2.値引20金額) 値引20金額, SUM(AK_日別値引明細F2.値引21回数) 値引21回数, SUM(AK_日別値引明細F2.値引21金額) 値引21金額, 
								SUM(AK_日別値引明細F2.値引22回数) 値引22回数, SUM(AK_日別値引明細F2.値引22金額) 値引22金額, SUM(AK_日別値引明細F2.値引23回数) 値引23回数, SUM(AK_日別値引明細F2.値引23金額) 値引23金額, 
								SUM(AK_日別値引明細F2.値引24回数) 値引24回数, SUM(AK_日別値引明細F2.値引24金額) 値引24金額, SUM(AK_日別値引明細F2.値引25回数) 値引25回数, SUM(AK_日別値引明細F2.値引25金額) 値引25金額, 
								SUM(AK_日別値引明細F2.値引26回数) 値引26回数, SUM(AK_日別値引明細F2.値引26金額) 値引26金額, SUM(AK_日別値引明細F2.値引27回数) 値引27回数, SUM(AK_日別値引明細F2.値引27金額) 値引27金額, 
								SUM(AK_日別値引明細F2.値引28回数) 値引28回数, SUM(AK_日別値引明細F2.値引28金額) 値引28金額, SUM(AK_日別値引明細F2.値引29回数) 値引29回数, SUM(AK_日別値引明細F2.値引29金額) 値引29金額, 
								SUM(AK_日別値引明細F2.値引30回数) 値引30回数, SUM(AK_日別値引明細F2.値引30金額) 値引30金額, SUM(AK_日別値引明細F2.値引31回数) 値引31回数, SUM(AK_日別値引明細F2.値引31金額) 値引31金額, 
								SUM(AK_日別値引明細F2.値引32回数) 値引32回数, SUM(AK_日別値引明細F2.値引32金額) 値引32金額, SUM(AK_日別値引明細F2.値引33回数) 値引33回数, SUM(AK_日別値引明細F2.値引33金額) 値引33金額, 
								SUM(AK_日別値引明細F2.値引34回数) 値引34回数, SUM(AK_日別値引明細F2.値引34金額) 値引34金額, SUM(AK_日別値引明細F2.値引35回数) 値引35回数, SUM(AK_日別値引明細F2.値引35金額) 値引35金額, 
								SUM(AK_日別値引明細F2.値引36回数) 値引36回数, SUM(AK_日別値引明細F2.値引36金額) 値引36金額, SUM(AK_日別値引明細F2.値引37回数) 値引37回数, SUM(AK_日別値引明細F2.値引37金額) 値引37金額, 
								SUM(AK_日別値引明細F2.値引38回数) 値引38回数, SUM(AK_日別値引明細F2.値引38金額) 値引38金額, SUM(AK_日別値引明細F2.値引39回数) 値引39回数, SUM(AK_日別値引明細F2.値引39金額) 値引39金額, 
								SUM(AK_日別値引明細F2.値引40回数) 値引40回数, SUM(AK_日別値引明細F2.値引40金額) 値引40金額, SUM(AK_日別値引明細F2.値引41回数) 値引41回数, SUM(AK_日別値引明細F2.値引41金額) 値引41金額, 
								SUM(AK_日別値引明細F2.値引42回数) 値引42回数, SUM(AK_日別値引明細F2.値引42金額) 値引42金額, SUM(AK_日別値引明細F2.値引43回数) 値引43回数, SUM(AK_日別値引明細F2.値引43金額) 値引43金額, 
								SUM(AK_日別値引明細F2.値引44回数) 値引44回数, SUM(AK_日別値引明細F2.値引44金額) 値引44金額, SUM(AK_日別値引明細F2.値引45回数) 値引45回数, SUM(AK_日別値引明細F2.値引45金額) 値引45金額, 
								SUM(AK_日別値引明細F2.値引46回数) 値引46回数, SUM(AK_日別値引明細F2.値引46金額) 値引46金額, SUM(AK_日別値引明細F2.値引47回数) 値引47回数, SUM(AK_日別値引明細F2.値引47金額) 値引47金額, 
								SUM(AK_日別値引明細F2.値引48回数) 値引48回数, SUM(AK_日別値引明細F2.値引48金額) 値引48金額, SUM(AK_日別値引明細F2.値引49回数) 値引49回数, SUM(AK_日別値引明細F2.値引49金額) 値引49金額, 
								SUM(AK_日別値引明細F2.値引50回数) 値引50回数, SUM(AK_日別値引明細F2.値引50金額) 値引50金額, SUM(AK_日別値引明細F2.値引51回数) 値引51回数, SUM(AK_日別値引明細F2.値引51金額) 値引51金額, 
								SUM(AK_日別値引明細F2.値引52回数) 値引52回数, SUM(AK_日別値引明細F2.値引52金額) 値引52金額, SUM(AK_日別値引明細F2.値引53回数) 値引53回数, SUM(AK_日別値引明細F2.値引53金額) 値引53金額, 
								SUM(AK_日別値引明細F2.値引54回数) 値引54回数, SUM(AK_日別値引明細F2.値引54金額) 値引54金額, SUM(AK_日別値引明細F2.値引55回数) 値引55回数, SUM(AK_日別値引明細F2.値引55金額) 値引55金額, 
								SUM(AK_日別値引明細F2.値引56回数) 値引56回数, SUM(AK_日別値引明細F2.値引56金額) 値引56金額, SUM(AK_日別値引明細F2.値引57回数) 値引57回数, SUM(AK_日別値引明細F2.値引57金額) 値引57金額, 
								SUM(AK_日別値引明細F2.値引58回数) 値引58回数, SUM(AK_日別値引明細F2.値引58金額) 値引58金額, SUM(AK_日別値引明細F2.値引59回数) 値引59回数, SUM(AK_日別値引明細F2.値引59金額) 値引59金額, 
								SUM(AK_日別値引明細F2.値引60回数) 値引60回数, SUM(AK_日別値引明細F2.値引60金額) 値引60金額, SUM(AK_日別値引明細F2.値引61回数) 値引61回数, SUM(AK_日別値引明細F2.値引61金額) 値引61金額, 
								SUM(AK_日別値引明細F2.値引62回数) 値引62回数, SUM(AK_日別値引明細F2.値引62金額) 値引62金額, SUM(AK_日別値引明細F2.値引63回数) 値引63回数, SUM(AK_日別値引明細F2.値引63金額) 値引63金額, 
								SUM(AK_日別値引明細F2.値引64回数) 値引64回数, SUM(AK_日別値引明細F2.値引64金額) 値引64金額, SUM(AK_日別値引明細F2.値引65回数) 値引65回数, SUM(AK_日別値引明細F2.値引65金額) 値引65金額, 
								SUM(AK_日別値引明細F2.値引66回数) 値引66回数, SUM(AK_日別値引明細F2.値引66金額) 値引66金額, SUM(AK_日別値引明細F2.値引67回数) 値引67回数, SUM(AK_日別値引明細F2.値引67金額) 値引67金額, 
								SUM(AK_日別値引明細F2.値引68回数) 値引68回数, SUM(AK_日別値引明細F2.値引68金額) 値引68金額, SUM(AK_日別値引明細F2.値引69回数) 値引69回数, SUM(AK_日別値引明細F2.値引69金額) 値引69金額, 
								SUM(AK_日別値引明細F2.値引70回数) 値引70回数, SUM(AK_日別値引明細F2.値引70金額) 値引70金額, SUM(AK_日別値引明細F2.値引71回数) 値引71回数, SUM(AK_日別値引明細F2.値引71金額) 値引71金額, 
								SUM(AK_日別値引明細F2.値引72回数) 値引72回数, SUM(AK_日別値引明細F2.値引72金額) 値引72金額, SUM(AK_日別値引明細F2.値引73回数) 値引73回数, SUM(AK_日別値引明細F2.値引73金額) 値引73金額, 
								SUM(AK_日別値引明細F2.値引74回数) 値引74回数, SUM(AK_日別値引明細F2.値引74金額) 値引74金額, SUM(AK_日別値引明細F2.値引75回数) 値引75回数, SUM(AK_日別値引明細F2.値引75金額) 値引75金額, 
								SUM(AK_日別値引明細F2.値引76回数) 値引76回数, SUM(AK_日別値引明細F2.値引76金額) 値引76金額, SUM(AK_日別値引明細F2.値引77回数) 値引77回数, SUM(AK_日別値引明細F2.値引77金額) 値引77金額, 
								SUM(AK_日別値引明細F2.値引78回数) 値引78回数, SUM(AK_日別値引明細F2.値引78金額) 値引78金額, SUM(AK_日別値引明細F2.値引79回数) 値引79回数, SUM(AK_日別値引明細F2.値引79金額) 値引79金額, 
								SUM(AK_日別値引明細F2.値引80回数) 値引80回数, SUM(AK_日別値引明細F2.値引80金額) 値引80金額, SUM(AK_日別値引明細F2.値引81回数) 値引81回数, SUM(AK_日別値引明細F2.値引81金額) 値引81金額, 
								SUM(AK_日別値引明細F2.値引82回数) 値引82回数, SUM(AK_日別値引明細F2.値引82金額) 値引82金額, SUM(AK_日別値引明細F2.値引83回数) 値引83回数, SUM(AK_日別値引明細F2.値引83金額) 値引83金額, 
								SUM(AK_日別値引明細F2.値引84回数) 値引84回数, SUM(AK_日別値引明細F2.値引84金額) 値引84金額, SUM(AK_日別値引明細F2.値引85回数) 値引85回数, SUM(AK_日別値引明細F2.値引85金額) 値引85金額, 
								SUM(AK_日別値引明細F2.値引86回数) 値引86回数, SUM(AK_日別値引明細F2.値引86金額) 値引86金額, SUM(AK_日別値引明細F2.値引87回数) 値引87回数, SUM(AK_日別値引明細F2.値引87金額) 値引87金額, 
								SUM(AK_日別値引明細F2.値引88回数) 値引88回数, SUM(AK_日別値引明細F2.値引88金額) 値引88金額, SUM(AK_日別値引明細F2.値引89回数) 値引89回数, SUM(AK_日別値引明細F2.値引89金額) 値引89金額, 
								SUM(AK_日別値引明細F2.値引90回数) 値引90回数, SUM(AK_日別値引明細F2.値引90金額) 値引90金額, SUM(AK_日別値引明細F2.値引91回数) 値引91回数, SUM(AK_日別値引明細F2.値引91金額) 値引91金額,
					           @UserID, @varSysDate
					      FROM AK_日別値引明細F2
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別値引明細F2.企業CD
							AND WAK_履歴F.店舗CD = AK_日別値引明細F2.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別値引明細F2.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別値引明細F2.企業CD = @numcKigyoCd AND AK_日別値引明細F2.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別値引明細F2.企業CD, AK_日別値引明細F2.店舗CD
					IF @@error <> 0 GOTO Error_Back			
				END
			ELSE
				BEGIN
				--③-1 A_日別値引明細F2 更新
					UPDATE A_日別値引明細F2 SET
						A_日別値引明細F2.値引16回数 = A_日別値引明細F2.値引16回数 + WK_AK_日別値引明細F2.値引16回数,
						A_日別値引明細F2.値引16金額 = A_日別値引明細F2.値引16金額 + WK_AK_日別値引明細F2.値引16金額,
						A_日別値引明細F2.値引17回数 = A_日別値引明細F2.値引17回数 + WK_AK_日別値引明細F2.値引17回数,
						A_日別値引明細F2.値引17金額 = A_日別値引明細F2.値引17金額 + WK_AK_日別値引明細F2.値引17金額,
						A_日別値引明細F2.値引18回数 = A_日別値引明細F2.値引18回数 + WK_AK_日別値引明細F2.値引18回数,
						A_日別値引明細F2.値引18金額 = A_日別値引明細F2.値引18金額 + WK_AK_日別値引明細F2.値引18金額,
						A_日別値引明細F2.値引19回数 = A_日別値引明細F2.値引19回数 + WK_AK_日別値引明細F2.値引19回数,
						A_日別値引明細F2.値引19金額 = A_日別値引明細F2.値引19金額 + WK_AK_日別値引明細F2.値引19金額,
						A_日別値引明細F2.値引20回数 = A_日別値引明細F2.値引20回数 + WK_AK_日別値引明細F2.値引20回数,
						A_日別値引明細F2.値引20金額 = A_日別値引明細F2.値引20金額 + WK_AK_日別値引明細F2.値引20金額,
						A_日別値引明細F2.値引21回数 = A_日別値引明細F2.値引21回数 + WK_AK_日別値引明細F2.値引21回数,
						A_日別値引明細F2.値引21金額 = A_日別値引明細F2.値引21金額 + WK_AK_日別値引明細F2.値引21金額,
						A_日別値引明細F2.値引22回数 = A_日別値引明細F2.値引22回数 + WK_AK_日別値引明細F2.値引22回数,
						A_日別値引明細F2.値引22金額 = A_日別値引明細F2.値引22金額 + WK_AK_日別値引明細F2.値引22金額,
						A_日別値引明細F2.値引23回数 = A_日別値引明細F2.値引23回数 + WK_AK_日別値引明細F2.値引23回数,
						A_日別値引明細F2.値引23金額 = A_日別値引明細F2.値引23金額 + WK_AK_日別値引明細F2.値引23金額,
						A_日別値引明細F2.値引24回数 = A_日別値引明細F2.値引24回数 + WK_AK_日別値引明細F2.値引24回数,
						A_日別値引明細F2.値引24金額 = A_日別値引明細F2.値引24金額 + WK_AK_日別値引明細F2.値引24金額,
						A_日別値引明細F2.値引25回数 = A_日別値引明細F2.値引25回数 + WK_AK_日別値引明細F2.値引25回数,
						A_日別値引明細F2.値引25金額 = A_日別値引明細F2.値引25金額 + WK_AK_日別値引明細F2.値引25金額,
						A_日別値引明細F2.値引26回数 = A_日別値引明細F2.値引26回数 + WK_AK_日別値引明細F2.値引26回数,
						A_日別値引明細F2.値引26金額 = A_日別値引明細F2.値引26金額 + WK_AK_日別値引明細F2.値引26金額,
						A_日別値引明細F2.値引27回数 = A_日別値引明細F2.値引27回数 + WK_AK_日別値引明細F2.値引27回数,
						A_日別値引明細F2.値引27金額 = A_日別値引明細F2.値引27金額 + WK_AK_日別値引明細F2.値引27金額,
						A_日別値引明細F2.値引28回数 = A_日別値引明細F2.値引28回数 + WK_AK_日別値引明細F2.値引28回数,
						A_日別値引明細F2.値引28金額 = A_日別値引明細F2.値引28金額 + WK_AK_日別値引明細F2.値引28金額,
						A_日別値引明細F2.値引29回数 = A_日別値引明細F2.値引29回数 + WK_AK_日別値引明細F2.値引29回数,
						A_日別値引明細F2.値引29金額 = A_日別値引明細F2.値引29金額 + WK_AK_日別値引明細F2.値引29金額,
						A_日別値引明細F2.値引30回数 = A_日別値引明細F2.値引30回数 + WK_AK_日別値引明細F2.値引30回数,
						A_日別値引明細F2.値引30金額 = A_日別値引明細F2.値引30金額 + WK_AK_日別値引明細F2.値引30金額,
						A_日別値引明細F2.値引31回数 = A_日別値引明細F2.値引31回数 + WK_AK_日別値引明細F2.値引31回数,
						A_日別値引明細F2.値引31金額 = A_日別値引明細F2.値引31金額 + WK_AK_日別値引明細F2.値引31金額,
						A_日別値引明細F2.値引32回数 = A_日別値引明細F2.値引32回数 + WK_AK_日別値引明細F2.値引32回数,
						A_日別値引明細F2.値引32金額 = A_日別値引明細F2.値引32金額 + WK_AK_日別値引明細F2.値引32金額,
						A_日別値引明細F2.値引33回数 = A_日別値引明細F2.値引33回数 + WK_AK_日別値引明細F2.値引33回数,
						A_日別値引明細F2.値引33金額 = A_日別値引明細F2.値引33金額 + WK_AK_日別値引明細F2.値引33金額,
						A_日別値引明細F2.値引34回数 = A_日別値引明細F2.値引34回数 + WK_AK_日別値引明細F2.値引34回数,
						A_日別値引明細F2.値引34金額 = A_日別値引明細F2.値引34金額 + WK_AK_日別値引明細F2.値引34金額,
						A_日別値引明細F2.値引35回数 = A_日別値引明細F2.値引35回数 + WK_AK_日別値引明細F2.値引35回数,
						A_日別値引明細F2.値引35金額 = A_日別値引明細F2.値引35金額 + WK_AK_日別値引明細F2.値引35金額,
						A_日別値引明細F2.値引36回数 = A_日別値引明細F2.値引36回数 + WK_AK_日別値引明細F2.値引36回数,
						A_日別値引明細F2.値引36金額 = A_日別値引明細F2.値引36金額 + WK_AK_日別値引明細F2.値引36金額,
						A_日別値引明細F2.値引37回数 = A_日別値引明細F2.値引37回数 + WK_AK_日別値引明細F2.値引37回数,
						A_日別値引明細F2.値引37金額 = A_日別値引明細F2.値引37金額 + WK_AK_日別値引明細F2.値引37金額,
						A_日別値引明細F2.値引38回数 = A_日別値引明細F2.値引38回数 + WK_AK_日別値引明細F2.値引38回数,
						A_日別値引明細F2.値引38金額 = A_日別値引明細F2.値引38金額 + WK_AK_日別値引明細F2.値引38金額,
						A_日別値引明細F2.値引39回数 = A_日別値引明細F2.値引39回数 + WK_AK_日別値引明細F2.値引39回数,
						A_日別値引明細F2.値引39金額 = A_日別値引明細F2.値引39金額 + WK_AK_日別値引明細F2.値引39金額,
						A_日別値引明細F2.値引40回数 = A_日別値引明細F2.値引40回数 + WK_AK_日別値引明細F2.値引40回数,
						A_日別値引明細F2.値引40金額 = A_日別値引明細F2.値引40金額 + WK_AK_日別値引明細F2.値引40金額,
						A_日別値引明細F2.値引41回数 = A_日別値引明細F2.値引41回数 + WK_AK_日別値引明細F2.値引41回数,
						A_日別値引明細F2.値引41金額 = A_日別値引明細F2.値引41金額 + WK_AK_日別値引明細F2.値引41金額,
						A_日別値引明細F2.値引42回数 = A_日別値引明細F2.値引42回数 + WK_AK_日別値引明細F2.値引42回数,
						A_日別値引明細F2.値引42金額 = A_日別値引明細F2.値引42金額 + WK_AK_日別値引明細F2.値引42金額,
						A_日別値引明細F2.値引43回数 = A_日別値引明細F2.値引43回数 + WK_AK_日別値引明細F2.値引43回数,
						A_日別値引明細F2.値引43金額 = A_日別値引明細F2.値引43金額 + WK_AK_日別値引明細F2.値引43金額,
						A_日別値引明細F2.値引44回数 = A_日別値引明細F2.値引44回数 + WK_AK_日別値引明細F2.値引44回数,
						A_日別値引明細F2.値引44金額 = A_日別値引明細F2.値引44金額 + WK_AK_日別値引明細F2.値引44金額,
						A_日別値引明細F2.値引45回数 = A_日別値引明細F2.値引45回数 + WK_AK_日別値引明細F2.値引45回数,
						A_日別値引明細F2.値引45金額 = A_日別値引明細F2.値引45金額 + WK_AK_日別値引明細F2.値引45金額,
						A_日別値引明細F2.値引46回数 = A_日別値引明細F2.値引46回数 + WK_AK_日別値引明細F2.値引46回数,
						A_日別値引明細F2.値引46金額 = A_日別値引明細F2.値引46金額 + WK_AK_日別値引明細F2.値引46金額,
						A_日別値引明細F2.値引47回数 = A_日別値引明細F2.値引47回数 + WK_AK_日別値引明細F2.値引47回数,
						A_日別値引明細F2.値引47金額 = A_日別値引明細F2.値引47金額 + WK_AK_日別値引明細F2.値引47金額,
						A_日別値引明細F2.値引48回数 = A_日別値引明細F2.値引48回数 + WK_AK_日別値引明細F2.値引48回数,
						A_日別値引明細F2.値引48金額 = A_日別値引明細F2.値引48金額 + WK_AK_日別値引明細F2.値引48金額,
						A_日別値引明細F2.値引49回数 = A_日別値引明細F2.値引49回数 + WK_AK_日別値引明細F2.値引49回数,
						A_日別値引明細F2.値引49金額 = A_日別値引明細F2.値引49金額 + WK_AK_日別値引明細F2.値引49金額,
						A_日別値引明細F2.値引50回数 = A_日別値引明細F2.値引50回数 + WK_AK_日別値引明細F2.値引50回数,
						A_日別値引明細F2.値引50金額 = A_日別値引明細F2.値引50金額 + WK_AK_日別値引明細F2.値引50金額,
						A_日別値引明細F2.値引51回数 = A_日別値引明細F2.値引51回数 + WK_AK_日別値引明細F2.値引51回数,
						A_日別値引明細F2.値引51金額 = A_日別値引明細F2.値引51金額 + WK_AK_日別値引明細F2.値引51金額,
						A_日別値引明細F2.値引52回数 = A_日別値引明細F2.値引52回数 + WK_AK_日別値引明細F2.値引52回数,
						A_日別値引明細F2.値引52金額 = A_日別値引明細F2.値引52金額 + WK_AK_日別値引明細F2.値引52金額,
						A_日別値引明細F2.値引53回数 = A_日別値引明細F2.値引53回数 + WK_AK_日別値引明細F2.値引53回数,
						A_日別値引明細F2.値引53金額 = A_日別値引明細F2.値引53金額 + WK_AK_日別値引明細F2.値引53金額,
						A_日別値引明細F2.値引54回数 = A_日別値引明細F2.値引54回数 + WK_AK_日別値引明細F2.値引54回数,
						A_日別値引明細F2.値引54金額 = A_日別値引明細F2.値引54金額 + WK_AK_日別値引明細F2.値引54金額,
						A_日別値引明細F2.値引55回数 = A_日別値引明細F2.値引55回数 + WK_AK_日別値引明細F2.値引55回数,
						A_日別値引明細F2.値引55金額 = A_日別値引明細F2.値引55金額 + WK_AK_日別値引明細F2.値引55金額,
						A_日別値引明細F2.値引56回数 = A_日別値引明細F2.値引56回数 + WK_AK_日別値引明細F2.値引56回数,
						A_日別値引明細F2.値引56金額 = A_日別値引明細F2.値引56金額 + WK_AK_日別値引明細F2.値引56金額,
						A_日別値引明細F2.値引57回数 = A_日別値引明細F2.値引57回数 + WK_AK_日別値引明細F2.値引57回数,
						A_日別値引明細F2.値引57金額 = A_日別値引明細F2.値引57金額 + WK_AK_日別値引明細F2.値引57金額,
						A_日別値引明細F2.値引58回数 = A_日別値引明細F2.値引58回数 + WK_AK_日別値引明細F2.値引58回数,
						A_日別値引明細F2.値引58金額 = A_日別値引明細F2.値引58金額 + WK_AK_日別値引明細F2.値引58金額,
						A_日別値引明細F2.値引59回数 = A_日別値引明細F2.値引59回数 + WK_AK_日別値引明細F2.値引59回数,
						A_日別値引明細F2.値引59金額 = A_日別値引明細F2.値引59金額 + WK_AK_日別値引明細F2.値引59金額,
						A_日別値引明細F2.値引60回数 = A_日別値引明細F2.値引60回数 + WK_AK_日別値引明細F2.値引60回数,
						A_日別値引明細F2.値引60金額 = A_日別値引明細F2.値引60金額 + WK_AK_日別値引明細F2.値引60金額,
						A_日別値引明細F2.値引61回数 = A_日別値引明細F2.値引61回数 + WK_AK_日別値引明細F2.値引61回数,
						A_日別値引明細F2.値引61金額 = A_日別値引明細F2.値引61金額 + WK_AK_日別値引明細F2.値引61金額,
						A_日別値引明細F2.値引62回数 = A_日別値引明細F2.値引62回数 + WK_AK_日別値引明細F2.値引62回数,
						A_日別値引明細F2.値引62金額 = A_日別値引明細F2.値引62金額 + WK_AK_日別値引明細F2.値引62金額,
						A_日別値引明細F2.値引63回数 = A_日別値引明細F2.値引63回数 + WK_AK_日別値引明細F2.値引63回数,
						A_日別値引明細F2.値引63金額 = A_日別値引明細F2.値引63金額 + WK_AK_日別値引明細F2.値引63金額,
						A_日別値引明細F2.値引64回数 = A_日別値引明細F2.値引64回数 + WK_AK_日別値引明細F2.値引64回数,
						A_日別値引明細F2.値引64金額 = A_日別値引明細F2.値引64金額 + WK_AK_日別値引明細F2.値引64金額,
						A_日別値引明細F2.値引65回数 = A_日別値引明細F2.値引65回数 + WK_AK_日別値引明細F2.値引65回数,
						A_日別値引明細F2.値引65金額 = A_日別値引明細F2.値引65金額 + WK_AK_日別値引明細F2.値引65金額,
						A_日別値引明細F2.値引66回数 = A_日別値引明細F2.値引66回数 + WK_AK_日別値引明細F2.値引66回数,
						A_日別値引明細F2.値引66金額 = A_日別値引明細F2.値引66金額 + WK_AK_日別値引明細F2.値引66金額,
						A_日別値引明細F2.値引67回数 = A_日別値引明細F2.値引67回数 + WK_AK_日別値引明細F2.値引67回数,
						A_日別値引明細F2.値引67金額 = A_日別値引明細F2.値引67金額 + WK_AK_日別値引明細F2.値引67金額,
						A_日別値引明細F2.値引68回数 = A_日別値引明細F2.値引68回数 + WK_AK_日別値引明細F2.値引68回数,
						A_日別値引明細F2.値引68金額 = A_日別値引明細F2.値引68金額 + WK_AK_日別値引明細F2.値引68金額,
						A_日別値引明細F2.値引69回数 = A_日別値引明細F2.値引69回数 + WK_AK_日別値引明細F2.値引69回数,
						A_日別値引明細F2.値引69金額 = A_日別値引明細F2.値引69金額 + WK_AK_日別値引明細F2.値引69金額,
						A_日別値引明細F2.値引70回数 = A_日別値引明細F2.値引70回数 + WK_AK_日別値引明細F2.値引70回数,
						A_日別値引明細F2.値引70金額 = A_日別値引明細F2.値引70金額 + WK_AK_日別値引明細F2.値引70金額,
						A_日別値引明細F2.値引71回数 = A_日別値引明細F2.値引71回数 + WK_AK_日別値引明細F2.値引71回数,
						A_日別値引明細F2.値引71金額 = A_日別値引明細F2.値引71金額 + WK_AK_日別値引明細F2.値引71金額,
						A_日別値引明細F2.値引72回数 = A_日別値引明細F2.値引72回数 + WK_AK_日別値引明細F2.値引72回数,
						A_日別値引明細F2.値引72金額 = A_日別値引明細F2.値引72金額 + WK_AK_日別値引明細F2.値引72金額,
						A_日別値引明細F2.値引73回数 = A_日別値引明細F2.値引73回数 + WK_AK_日別値引明細F2.値引73回数,
						A_日別値引明細F2.値引73金額 = A_日別値引明細F2.値引73金額 + WK_AK_日別値引明細F2.値引73金額,
						A_日別値引明細F2.値引74回数 = A_日別値引明細F2.値引74回数 + WK_AK_日別値引明細F2.値引74回数,
						A_日別値引明細F2.値引74金額 = A_日別値引明細F2.値引74金額 + WK_AK_日別値引明細F2.値引74金額,
						A_日別値引明細F2.値引75回数 = A_日別値引明細F2.値引75回数 + WK_AK_日別値引明細F2.値引75回数,
						A_日別値引明細F2.値引75金額 = A_日別値引明細F2.値引75金額 + WK_AK_日別値引明細F2.値引75金額,
						A_日別値引明細F2.値引76回数 = A_日別値引明細F2.値引76回数 + WK_AK_日別値引明細F2.値引76回数,
						A_日別値引明細F2.値引76金額 = A_日別値引明細F2.値引76金額 + WK_AK_日別値引明細F2.値引76金額,
						A_日別値引明細F2.値引77回数 = A_日別値引明細F2.値引77回数 + WK_AK_日別値引明細F2.値引77回数,
						A_日別値引明細F2.値引77金額 = A_日別値引明細F2.値引77金額 + WK_AK_日別値引明細F2.値引77金額,
						A_日別値引明細F2.値引78回数 = A_日別値引明細F2.値引78回数 + WK_AK_日別値引明細F2.値引78回数,
						A_日別値引明細F2.値引78金額 = A_日別値引明細F2.値引78金額 + WK_AK_日別値引明細F2.値引78金額,
						A_日別値引明細F2.値引79回数 = A_日別値引明細F2.値引79回数 + WK_AK_日別値引明細F2.値引79回数,
						A_日別値引明細F2.値引79金額 = A_日別値引明細F2.値引79金額 + WK_AK_日別値引明細F2.値引79金額,
						A_日別値引明細F2.値引80回数 = A_日別値引明細F2.値引80回数 + WK_AK_日別値引明細F2.値引80回数,
						A_日別値引明細F2.値引80金額 = A_日別値引明細F2.値引80金額 + WK_AK_日別値引明細F2.値引80金額,
						A_日別値引明細F2.値引81回数 = A_日別値引明細F2.値引81回数 + WK_AK_日別値引明細F2.値引81回数,
						A_日別値引明細F2.値引81金額 = A_日別値引明細F2.値引81金額 + WK_AK_日別値引明細F2.値引81金額,
						A_日別値引明細F2.値引82回数 = A_日別値引明細F2.値引82回数 + WK_AK_日別値引明細F2.値引82回数,
						A_日別値引明細F2.値引82金額 = A_日別値引明細F2.値引82金額 + WK_AK_日別値引明細F2.値引82金額,
						A_日別値引明細F2.値引83回数 = A_日別値引明細F2.値引83回数 + WK_AK_日別値引明細F2.値引83回数,
						A_日別値引明細F2.値引83金額 = A_日別値引明細F2.値引83金額 + WK_AK_日別値引明細F2.値引83金額,
						A_日別値引明細F2.値引84回数 = A_日別値引明細F2.値引84回数 + WK_AK_日別値引明細F2.値引84回数,
						A_日別値引明細F2.値引84金額 = A_日別値引明細F2.値引84金額 + WK_AK_日別値引明細F2.値引84金額,
						A_日別値引明細F2.値引85回数 = A_日別値引明細F2.値引85回数 + WK_AK_日別値引明細F2.値引85回数,
						A_日別値引明細F2.値引85金額 = A_日別値引明細F2.値引85金額 + WK_AK_日別値引明細F2.値引85金額,
						A_日別値引明細F2.値引86回数 = A_日別値引明細F2.値引86回数 + WK_AK_日別値引明細F2.値引86回数,
						A_日別値引明細F2.値引86金額 = A_日別値引明細F2.値引86金額 + WK_AK_日別値引明細F2.値引86金額,
						A_日別値引明細F2.値引87回数 = A_日別値引明細F2.値引87回数 + WK_AK_日別値引明細F2.値引87回数,
						A_日別値引明細F2.値引87金額 = A_日別値引明細F2.値引87金額 + WK_AK_日別値引明細F2.値引87金額,
						A_日別値引明細F2.値引88回数 = A_日別値引明細F2.値引88回数 + WK_AK_日別値引明細F2.値引88回数,
						A_日別値引明細F2.値引88金額 = A_日別値引明細F2.値引88金額 + WK_AK_日別値引明細F2.値引88金額,
						A_日別値引明細F2.値引89回数 = A_日別値引明細F2.値引89回数 + WK_AK_日別値引明細F2.値引89回数,
						A_日別値引明細F2.値引89金額 = A_日別値引明細F2.値引89金額 + WK_AK_日別値引明細F2.値引89金額,
						A_日別値引明細F2.値引90回数 = A_日別値引明細F2.値引90回数 + WK_AK_日別値引明細F2.値引90回数,
						A_日別値引明細F2.値引90金額 = A_日別値引明細F2.値引90金額 + WK_AK_日別値引明細F2.値引90金額,
						A_日別値引明細F2.値引91回数 = A_日別値引明細F2.値引91回数 + WK_AK_日別値引明細F2.値引91回数,
						A_日別値引明細F2.値引91金額 = A_日別値引明細F2.値引91金額 + WK_AK_日別値引明細F2.値引91金額,
						A_日別値引明細F2.ﾕｰｻﾞID = @UserID,
						A_日別値引明細F2.更新日付 = @varSysDate
					FROM A_日別値引明細F2
					INNER JOIN
					(SELECT AK_日別値引明細F2.企業CD, AK_日別値引明細F2.店舗CD, WAK_履歴F.新売上日 AS 売上日,
							SUM(AK_日別値引明細F2.値引16回数) 値引16回数, SUM(AK_日別値引明細F2.値引16金額) 値引16金額, SUM(AK_日別値引明細F2.値引17回数) 値引17回数, SUM(AK_日別値引明細F2.値引17金額) 値引17金額, 
							SUM(AK_日別値引明細F2.値引18回数) 値引18回数, SUM(AK_日別値引明細F2.値引18金額) 値引18金額, SUM(AK_日別値引明細F2.値引19回数) 値引19回数, SUM(AK_日別値引明細F2.値引19金額) 値引19金額, 
							SUM(AK_日別値引明細F2.値引20回数) 値引20回数, SUM(AK_日別値引明細F2.値引20金額) 値引20金額, SUM(AK_日別値引明細F2.値引21回数) 値引21回数, SUM(AK_日別値引明細F2.値引21金額) 値引21金額, 
							SUM(AK_日別値引明細F2.値引22回数) 値引22回数, SUM(AK_日別値引明細F2.値引22金額) 値引22金額, SUM(AK_日別値引明細F2.値引23回数) 値引23回数, SUM(AK_日別値引明細F2.値引23金額) 値引23金額, 
							SUM(AK_日別値引明細F2.値引24回数) 値引24回数, SUM(AK_日別値引明細F2.値引24金額) 値引24金額, SUM(AK_日別値引明細F2.値引25回数) 値引25回数, SUM(AK_日別値引明細F2.値引25金額) 値引25金額, 
							SUM(AK_日別値引明細F2.値引26回数) 値引26回数, SUM(AK_日別値引明細F2.値引26金額) 値引26金額, SUM(AK_日別値引明細F2.値引27回数) 値引27回数, SUM(AK_日別値引明細F2.値引27金額) 値引27金額, 
							SUM(AK_日別値引明細F2.値引28回数) 値引28回数, SUM(AK_日別値引明細F2.値引28金額) 値引28金額, SUM(AK_日別値引明細F2.値引29回数) 値引29回数, SUM(AK_日別値引明細F2.値引29金額) 値引29金額, 
							SUM(AK_日別値引明細F2.値引30回数) 値引30回数, SUM(AK_日別値引明細F2.値引30金額) 値引30金額, SUM(AK_日別値引明細F2.値引31回数) 値引31回数, SUM(AK_日別値引明細F2.値引31金額) 値引31金額, 
							SUM(AK_日別値引明細F2.値引32回数) 値引32回数, SUM(AK_日別値引明細F2.値引32金額) 値引32金額, SUM(AK_日別値引明細F2.値引33回数) 値引33回数, SUM(AK_日別値引明細F2.値引33金額) 値引33金額, 
							SUM(AK_日別値引明細F2.値引34回数) 値引34回数, SUM(AK_日別値引明細F2.値引34金額) 値引34金額, SUM(AK_日別値引明細F2.値引35回数) 値引35回数, SUM(AK_日別値引明細F2.値引35金額) 値引35金額, 
							SUM(AK_日別値引明細F2.値引36回数) 値引36回数, SUM(AK_日別値引明細F2.値引36金額) 値引36金額, SUM(AK_日別値引明細F2.値引37回数) 値引37回数, SUM(AK_日別値引明細F2.値引37金額) 値引37金額, 
							SUM(AK_日別値引明細F2.値引38回数) 値引38回数, SUM(AK_日別値引明細F2.値引38金額) 値引38金額, SUM(AK_日別値引明細F2.値引39回数) 値引39回数, SUM(AK_日別値引明細F2.値引39金額) 値引39金額, 
							SUM(AK_日別値引明細F2.値引40回数) 値引40回数, SUM(AK_日別値引明細F2.値引40金額) 値引40金額, SUM(AK_日別値引明細F2.値引41回数) 値引41回数, SUM(AK_日別値引明細F2.値引41金額) 値引41金額, 
							SUM(AK_日別値引明細F2.値引42回数) 値引42回数, SUM(AK_日別値引明細F2.値引42金額) 値引42金額, SUM(AK_日別値引明細F2.値引43回数) 値引43回数, SUM(AK_日別値引明細F2.値引43金額) 値引43金額, 
							SUM(AK_日別値引明細F2.値引44回数) 値引44回数, SUM(AK_日別値引明細F2.値引44金額) 値引44金額, SUM(AK_日別値引明細F2.値引45回数) 値引45回数, SUM(AK_日別値引明細F2.値引45金額) 値引45金額, 
							SUM(AK_日別値引明細F2.値引46回数) 値引46回数, SUM(AK_日別値引明細F2.値引46金額) 値引46金額, SUM(AK_日別値引明細F2.値引47回数) 値引47回数, SUM(AK_日別値引明細F2.値引47金額) 値引47金額, 
							SUM(AK_日別値引明細F2.値引48回数) 値引48回数, SUM(AK_日別値引明細F2.値引48金額) 値引48金額, SUM(AK_日別値引明細F2.値引49回数) 値引49回数, SUM(AK_日別値引明細F2.値引49金額) 値引49金額, 
							SUM(AK_日別値引明細F2.値引50回数) 値引50回数, SUM(AK_日別値引明細F2.値引50金額) 値引50金額, SUM(AK_日別値引明細F2.値引51回数) 値引51回数, SUM(AK_日別値引明細F2.値引51金額) 値引51金額, 
							SUM(AK_日別値引明細F2.値引52回数) 値引52回数, SUM(AK_日別値引明細F2.値引52金額) 値引52金額, SUM(AK_日別値引明細F2.値引53回数) 値引53回数, SUM(AK_日別値引明細F2.値引53金額) 値引53金額, 
							SUM(AK_日別値引明細F2.値引54回数) 値引54回数, SUM(AK_日別値引明細F2.値引54金額) 値引54金額, SUM(AK_日別値引明細F2.値引55回数) 値引55回数, SUM(AK_日別値引明細F2.値引55金額) 値引55金額, 
							SUM(AK_日別値引明細F2.値引56回数) 値引56回数, SUM(AK_日別値引明細F2.値引56金額) 値引56金額, SUM(AK_日別値引明細F2.値引57回数) 値引57回数, SUM(AK_日別値引明細F2.値引57金額) 値引57金額, 
							SUM(AK_日別値引明細F2.値引58回数) 値引58回数, SUM(AK_日別値引明細F2.値引58金額) 値引58金額, SUM(AK_日別値引明細F2.値引59回数) 値引59回数, SUM(AK_日別値引明細F2.値引59金額) 値引59金額, 
							SUM(AK_日別値引明細F2.値引60回数) 値引60回数, SUM(AK_日別値引明細F2.値引60金額) 値引60金額, SUM(AK_日別値引明細F2.値引61回数) 値引61回数, SUM(AK_日別値引明細F2.値引61金額) 値引61金額, 
							SUM(AK_日別値引明細F2.値引62回数) 値引62回数, SUM(AK_日別値引明細F2.値引62金額) 値引62金額, SUM(AK_日別値引明細F2.値引63回数) 値引63回数, SUM(AK_日別値引明細F2.値引63金額) 値引63金額, 
							SUM(AK_日別値引明細F2.値引64回数) 値引64回数, SUM(AK_日別値引明細F2.値引64金額) 値引64金額, SUM(AK_日別値引明細F2.値引65回数) 値引65回数, SUM(AK_日別値引明細F2.値引65金額) 値引65金額, 
							SUM(AK_日別値引明細F2.値引66回数) 値引66回数, SUM(AK_日別値引明細F2.値引66金額) 値引66金額, SUM(AK_日別値引明細F2.値引67回数) 値引67回数, SUM(AK_日別値引明細F2.値引67金額) 値引67金額, 
							SUM(AK_日別値引明細F2.値引68回数) 値引68回数, SUM(AK_日別値引明細F2.値引68金額) 値引68金額, SUM(AK_日別値引明細F2.値引69回数) 値引69回数, SUM(AK_日別値引明細F2.値引69金額) 値引69金額, 
							SUM(AK_日別値引明細F2.値引70回数) 値引70回数, SUM(AK_日別値引明細F2.値引70金額) 値引70金額, SUM(AK_日別値引明細F2.値引71回数) 値引71回数, SUM(AK_日別値引明細F2.値引71金額) 値引71金額, 
							SUM(AK_日別値引明細F2.値引72回数) 値引72回数, SUM(AK_日別値引明細F2.値引72金額) 値引72金額, SUM(AK_日別値引明細F2.値引73回数) 値引73回数, SUM(AK_日別値引明細F2.値引73金額) 値引73金額, 
							SUM(AK_日別値引明細F2.値引74回数) 値引74回数, SUM(AK_日別値引明細F2.値引74金額) 値引74金額, SUM(AK_日別値引明細F2.値引75回数) 値引75回数, SUM(AK_日別値引明細F2.値引75金額) 値引75金額, 
							SUM(AK_日別値引明細F2.値引76回数) 値引76回数, SUM(AK_日別値引明細F2.値引76金額) 値引76金額, SUM(AK_日別値引明細F2.値引77回数) 値引77回数, SUM(AK_日別値引明細F2.値引77金額) 値引77金額, 
							SUM(AK_日別値引明細F2.値引78回数) 値引78回数, SUM(AK_日別値引明細F2.値引78金額) 値引78金額, SUM(AK_日別値引明細F2.値引79回数) 値引79回数, SUM(AK_日別値引明細F2.値引79金額) 値引79金額, 
							SUM(AK_日別値引明細F2.値引80回数) 値引80回数, SUM(AK_日別値引明細F2.値引80金額) 値引80金額, SUM(AK_日別値引明細F2.値引81回数) 値引81回数, SUM(AK_日別値引明細F2.値引81金額) 値引81金額, 
							SUM(AK_日別値引明細F2.値引82回数) 値引82回数, SUM(AK_日別値引明細F2.値引82金額) 値引82金額, SUM(AK_日別値引明細F2.値引83回数) 値引83回数, SUM(AK_日別値引明細F2.値引83金額) 値引83金額, 
							SUM(AK_日別値引明細F2.値引84回数) 値引84回数, SUM(AK_日別値引明細F2.値引84金額) 値引84金額, SUM(AK_日別値引明細F2.値引85回数) 値引85回数, SUM(AK_日別値引明細F2.値引85金額) 値引85金額, 
							SUM(AK_日別値引明細F2.値引86回数) 値引86回数, SUM(AK_日別値引明細F2.値引86金額) 値引86金額, SUM(AK_日別値引明細F2.値引87回数) 値引87回数, SUM(AK_日別値引明細F2.値引87金額) 値引87金額, 
							SUM(AK_日別値引明細F2.値引88回数) 値引88回数, SUM(AK_日別値引明細F2.値引88金額) 値引88金額, SUM(AK_日別値引明細F2.値引89回数) 値引89回数, SUM(AK_日別値引明細F2.値引89金額) 値引89金額, 
							SUM(AK_日別値引明細F2.値引90回数) 値引90回数, SUM(AK_日別値引明細F2.値引90金額) 値引90金額, SUM(AK_日別値引明細F2.値引91回数) 値引91回数, SUM(AK_日別値引明細F2.値引91金額) 値引91金額
					      FROM AK_日別値引明細F2
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別値引明細F2.企業CD
							AND WAK_履歴F.店舗CD = AK_日別値引明細F2.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別値引明細F2.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別値引明細F2.企業CD = @numcKigyoCd AND AK_日別値引明細F2.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別値引明細F2.企業CD, AK_日別値引明細F2.店舗CD, WAK_履歴F.新売上日
					) AS WK_AK_日別値引明細F2
					ON A_日別値引明細F2.企業CD = WK_AK_日別値引明細F2.企業CD
					AND A_日別値引明細F2.店舗CD = WK_AK_日別値引明細F2.店舗CD
					AND A_日別値引明細F2.売上日 = WK_AK_日別値引明細F2.売上日
					WHERE A_日別値引明細F2.企業CD = @numcKigyoCd AND A_日別値引明細F2.店舗CD = @numcTenpoCd AND A_日別値引明細F2.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
				END


			-- ◆◆◆◆◆A_日別ｸﾚｼﾞｯﾄ売上F◆◆◆◆◆			
			--① A_日別ｸﾚｼﾞｯﾄ売上F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別ｸﾚｼﾞｯﾄ売上F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN				
					--② A_日別ｸﾚｼﾞｯﾄ売上F 登録
					INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F
					    SELECT AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD, AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, @strcNewYmd,
						   	ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, SUM(件数) AS 件数, SUM(金額) AS 金額, SUM(ｷｬﾝｾﾙ件数) AS ｷｬﾝｾﾙ件数, SUM(ｷｬﾝｾﾙ金額) AS ｷｬﾝｾﾙ金額, 
					        @UserID, @varSysDate
					      FROM AK_日別ｸﾚｼﾞｯﾄ売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ｸﾚｼﾞｯﾄ売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD, AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD,ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN

					--③-1 A_日別ｸﾚｼﾞｯﾄ売上F 更新
					UPDATE A_日別ｸﾚｼﾞｯﾄ売上F SET
						A_日別ｸﾚｼﾞｯﾄ売上F.件数 = (A_日別ｸﾚｼﾞｯﾄ売上F.件数 + WK_AK_日別ｸﾚｼﾞｯﾄ売上F.件数),
						A_日別ｸﾚｼﾞｯﾄ売上F.金額 = (A_日別ｸﾚｼﾞｯﾄ売上F.金額 + WK_AK_日別ｸﾚｼﾞｯﾄ売上F.金額),
						A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数 = (A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数 + WK_AK_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数),
						A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額 = (A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額 + WK_AK_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額),
						A_日別ｸﾚｼﾞｯﾄ売上F.ﾕｰｻﾞID = @UserID,
						A_日別ｸﾚｼﾞｯﾄ売上F.更新日付 = @varSysDate
					FROM A_日別ｸﾚｼﾞｯﾄ売上F
					INNER JOIN
					(SELECT AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD, AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD,WAK_履歴F.新売上日 AS 売上日,
						   ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, SUM(件数) AS 件数, SUM(金額) AS 金額, SUM(ｷｬﾝｾﾙ件数) AS ｷｬﾝｾﾙ件数, SUM(ｷｬﾝｾﾙ金額) AS ｷｬﾝｾﾙ金額
					      FROM AK_日別ｸﾚｼﾞｯﾄ売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ｸﾚｼﾞｯﾄ売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD, AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD,WAK_履歴F.新売上日,ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称
					) AS WK_AK_日別ｸﾚｼﾞｯﾄ売上F
					ON A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD
					AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
					AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.売上日
					AND A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD
					AND A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称 = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称
					WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F
					SELECT WK_AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD , WK_AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD , WK_AK_日別ｸﾚｼﾞｯﾄ売上F.売上日 ,
				   			ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, 件数, 金額, ｷｬﾝｾﾙ件数, ｷｬﾝｾﾙ金額, 
					        @UserID, @varSysDate
						FROM
					    (SELECT AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD, AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日 AS 売上日, 
					           ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, SUM(件数) AS 件数, SUM(金額) AS 金額, SUM(ｷｬﾝｾﾙ件数) AS ｷｬﾝｾﾙ件数, SUM(ｷｬﾝｾﾙ金額) AS ｷｬﾝｾﾙ金額
					      FROM AK_日別ｸﾚｼﾞｯﾄ売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別ｸﾚｼﾞｯﾄ売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
					     GROUP BY AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD, AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD,WAK_履歴F.新売上日,ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称
					    ) AS WK_AK_日別ｸﾚｼﾞｯﾄ売上F
					    WHERE NOT EXISTS
						(SELECT * FROM A_日別ｸﾚｼﾞｯﾄ売上F
						WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD 
						AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD 
						AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.売上日
						AND A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD
						AND A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称 = WK_AK_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称
					    )
					IF @@error <> 0 GOTO Error_Back
				END
		

			-- ◆◆◆◆◆A_日別売上F2◆◆◆◆◆	
			--① A_日別売上F2 データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別売上F2
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					-- A_日別売上F2 登録
					INSERT INTO A_日別売上F2 ( 
						企業CD
						, 店舗CD
						, 売上日
						, 販促対象売上
						, 立替金
						, 領収証発行金額
						, 報告除外数
						, 報告除外金額
						, 店内飲食合計内税抜
						, 店内飲食合計内税込
						, 店内飲食外税対象
						, 店内飲食内税対象内税抜
						, 店内飲食内税対象内税込
						, 店内飲食非課税対象
						, ﾃｲｸｱｳﾄ合計内税抜
						, ﾃｲｸｱｳﾄ合計内税込
						, ﾃｲｸｱｳﾄ外税対象
						, ﾃｲｸｱｳﾄ内税対象内税抜
						, ﾃｲｸｱｳﾄ内税対象内税込
						, ﾃｲｸｱｳﾄ非課税対象
						, 店頭売上合計内税抜
						, 店頭売上合計内税込
						, 店頭売上外税対象
						, 店頭売上内税対象内税抜
						, 店頭売上内税対象内税込
						, 店頭売上非課税対象
						, 店内飲食客数
						, ﾃｲｸｱｳﾄ客数
						, 店内飲食のみ取引客数
						, ﾃｲｸｱｳﾄのみ取引客数
						, ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数
						, ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額
						, 会計前一括取消件数
						, 会計前一括取消金額
						, 売上種別１セパレート前客数
						, 売上種別１セパレート後客数
						, 売上種別１商品売上計
						, 売上種別２セパレート前客数
						, 売上種別２セパレート後客数
						, 売上種別２商品売上計
						, 売上種別３セパレート前客数
						, 売上種別３セパレート後客数
						, 売上種別３商品売上計
						, 売上種別４セパレート前客数
						, 売上種別４セパレート後客数
						, 売上種別４商品売上計
						, 売上種別５セパレート前客数
						, 売上種別５セパレート後客数
						, 売上種別５商品売上計
						, 売上種別６セパレート前客数
						, 売上種別６セパレート後客数
						, 売上種別６商品売上計
						, ﾕｰｻﾞID
						, 更新日付
					) 
					SELECT
						企業CD
						, 店舗CD
						, @strcNewYmd
						, 販促対象売上
						, 立替金
						, 領収証発行金額
						, 報告除外数
						, 報告除外金額
						, 店内飲食合計内税抜
						, 店内飲食合計内税込
						, 店内飲食外税対象
						, 店内飲食内税対象内税抜
						, 店内飲食内税対象内税込
						, 店内飲食非課税対象
						, ﾃｲｸｱｳﾄ合計内税抜
						, ﾃｲｸｱｳﾄ合計内税込
						, ﾃｲｸｱｳﾄ外税対象
						, ﾃｲｸｱｳﾄ内税対象内税抜
						, ﾃｲｸｱｳﾄ内税対象内税込
						, ﾃｲｸｱｳﾄ非課税対象
						, 店頭売上合計内税抜
						, 店頭売上合計内税込
						, 店頭売上外税対象
						, 店頭売上内税対象内税抜
						, 店頭売上内税対象内税込
						, 店頭売上非課税対象
						, 店内飲食客数
						, ﾃｲｸｱｳﾄ客数
						, 店内飲食のみ取引客数
						, ﾃｲｸｱｳﾄのみ取引客数
						, ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数
						, ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額
						, 会計前一括取消件数
						, 会計前一括取消金額
						, 売上種別１セパレート前客数
						, 売上種別１セパレート後客数
						, 売上種別１商品売上計
						, 売上種別２セパレート前客数
						, 売上種別２セパレート後客数
						, 売上種別２商品売上計
						, 売上種別３セパレート前客数
						, 売上種別３セパレート後客数
						, 売上種別３商品売上計
						, 売上種別４セパレート前客数
						, 売上種別４セパレート後客数
						, 売上種別４商品売上計
						, 売上種別５セパレート前客数
						, 売上種別５セパレート後客数
						, 売上種別５商品売上計
						, 売上種別６セパレート前客数
						, 売上種別６セパレート後客数
						, 売上種別６商品売上計
						, @UserID
						, @varSysDate 
					FROM VAK_日別売上2_営業日確定_合算_事前入力考慮
					WHERE VAK_日別売上2_営業日確定_合算_事前入力考慮.作成日時 = @strcUpdCheckTime
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.SESSIONID = @WkSessionId 
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.企業CD = @numcKigyoCd
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.店舗CD = @numcTenpoCd
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別売上F2 更新
					UPDATE A_日別売上F2 SET
						販促対象売上             = VAK_日別売上2_営業日確定_合算_事前入力考慮.販促対象売上
						, 立替金                 = VAK_日別売上2_営業日確定_合算_事前入力考慮.立替金                
						, 領収証発行金額         = VAK_日別売上2_営業日確定_合算_事前入力考慮.領収証発行金額        
						, 報告除外数             = VAK_日別売上2_営業日確定_合算_事前入力考慮.報告除外数            
						, 報告除外金額           = VAK_日別売上2_営業日確定_合算_事前入力考慮.報告除外金額          
						, 店内飲食合計内税抜     = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食合計内税抜    
						, 店内飲食合計内税込     = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食合計内税込    
						, 店内飲食外税対象       = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食外税対象      
						, 店内飲食内税対象内税抜 = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食内税対象内税抜
						, 店内飲食内税対象内税込 = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食内税対象内税込
						, 店内飲食非課税対象     = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食非課税対象    
						, ﾃｲｸｱｳﾄ合計内税抜       = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ合計内税抜      
						, ﾃｲｸｱｳﾄ合計内税込       = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ合計内税込      
						, ﾃｲｸｱｳﾄ外税対象         = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ外税対象        
						, ﾃｲｸｱｳﾄ内税対象内税抜   = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ内税対象内税抜  
						, ﾃｲｸｱｳﾄ内税対象内税込   = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ内税対象内税込  
						, ﾃｲｸｱｳﾄ非課税対象       = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ非課税対象      
						, 店頭売上合計内税抜     = VAK_日別売上2_営業日確定_合算_事前入力考慮.店頭売上合計内税抜    
						, 店頭売上合計内税込     = VAK_日別売上2_営業日確定_合算_事前入力考慮.店頭売上合計内税込    
						, 店頭売上外税対象       = VAK_日別売上2_営業日確定_合算_事前入力考慮.店頭売上外税対象      
						, 店頭売上内税対象内税抜 = VAK_日別売上2_営業日確定_合算_事前入力考慮.店頭売上内税対象内税抜
						, 店頭売上内税対象内税込 = VAK_日別売上2_営業日確定_合算_事前入力考慮.店頭売上内税対象内税込
						, 店頭売上非課税対象     = VAK_日別売上2_営業日確定_合算_事前入力考慮.店頭売上非課税対象    
						, 店内飲食客数           = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食客数          
						, ﾃｲｸｱｳﾄ客数             = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄ客数            
						, 店内飲食のみ取引客数   = VAK_日別売上2_営業日確定_合算_事前入力考慮.店内飲食のみ取引客数  
						, ﾃｲｸｱｳﾄのみ取引客数     = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾃｲｸｱｳﾄのみ取引客数    
						, ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数      = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数     
						, ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額      = VAK_日別売上2_営業日確定_合算_事前入力考慮.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額     
						, 会計前一括取消件数     = VAK_日別売上2_営業日確定_合算_事前入力考慮.会計前一括取消件数    
						, 会計前一括取消金額     = VAK_日別売上2_営業日確定_合算_事前入力考慮.会計前一括取消金額    
						, 売上種別１セパレート前客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別１セパレート前客数
						, 売上種別１セパレート後客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別１セパレート後客数
						, 売上種別１商品売上計       = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別１商品売上計
						, 売上種別２セパレート前客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別２セパレート前客数
						, 売上種別２セパレート後客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別２セパレート後客数
						, 売上種別２商品売上計       = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別２商品売上計
						, 売上種別３セパレート前客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別３セパレート前客数
						, 売上種別３セパレート後客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別３セパレート後客数
						, 売上種別３商品売上計       = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別３商品売上計
						, 売上種別４セパレート前客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別４セパレート前客数
						, 売上種別４セパレート後客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別４セパレート後客数
						, 売上種別４商品売上計       = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別４商品売上計
						, 売上種別５セパレート前客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別５セパレート前客数
						, 売上種別５セパレート後客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別５セパレート後客数
						, 売上種別５商品売上計       = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別５商品売上計
						, 売上種別６セパレート前客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別６セパレート前客数
						, 売上種別６セパレート後客数 = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別６セパレート後客数
						, 売上種別６商品売上計       = VAK_日別売上2_営業日確定_合算_事前入力考慮.売上種別６商品売上計
						, ﾕｰｻﾞID                 = @UserID
						, 更新日付               = @varSysDate
					FROM VAK_日別売上2_営業日確定_合算_事前入力考慮
					WHERE VAK_日別売上2_営業日確定_合算_事前入力考慮.作成日時 = @strcUpdCheckTime
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.SESSIONID = @WkSessionId 
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.企業CD = A_日別売上F2.企業CD
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.店舗CD = A_日別売上F2.店舗CD
					AND VAK_日別売上2_営業日確定_合算_事前入力考慮.売上日 = A_日別売上F2.売上日
					AND A_日別売上F2.企業CD = @numcKigyoCd
					AND A_日別売上F2.店舗CD = @numcTenpoCd
					AND A_日別売上F2.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back					
				END
				
			-- ◆◆◆◆◆A_日別INOUT時間売上F◆◆◆◆◆	
			--① A_日別INOUT時間売上F データ存在チェック
		    SELECT @intwCnt = COUNT(*)
		      FROM A_日別INOUT時間売上F
		     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
		     IF @@error <> 0 GOTO Error_Back
			
			IF @intwCnt = 0
				BEGIN
					--① A_日別INOUT時間売上F 登録
					INSERT INTO A_日別INOUT時間売上F
						SELECT	AK_日別INOUT時間売上F.企業CD, AK_日別INOUT時間売上F.店舗CD, WAK_履歴F.新売上日 売上日,
								AK_日別INOUT時間売上F.INOUT区分, AK_日別INOUT時間売上F.時間, AK_日別INOUT時間売上F.分, 
								SUM(AK_日別INOUT時間売上F.O組数) O組数, SUM(AK_日別INOUT時間売上F.O客数) O客数, SUM(AK_日別INOUT時間売上F.O金額) O金額, 
								SUM(AK_日別INOUT時間売上F.S組数) S組数, SUM(AK_日別INOUT時間売上F.S客数) S客数, SUM(AK_日別INOUT時間売上F.S金額) S金額, 
							@UserID, @varSysDate 
						FROM AK_日別INOUT時間売上F
						INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = AK_日別INOUT時間売上F.企業CD
							AND WAK_履歴F.店舗CD = AK_日別INOUT時間売上F.店舗CD
							AND WAK_履歴F.旧売上日 = AK_日別INOUT時間売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE AK_日別INOUT時間売上F.企業CD = @numcKigyoCd and AK_日別INOUT時間売上F.店舗CD = @numcTenpoCd
						GROUP BY AK_日別INOUT時間売上F.企業CD, AK_日別INOUT時間売上F.店舗CD, AK_日別INOUT時間売上F.INOUT区分, 
								AK_日別INOUT時間売上F.時間, AK_日別INOUT時間売上F.分, WAK_履歴F.新売上日
					IF @@error <> 0 GOTO Error_Back
				END
			ELSE
				BEGIN
					--③-1 A_日別INOUT時間売上F 更新
				UPDATE A_日別INOUT時間売上F SET 
					A_日別INOUT時間売上F.O組数 = A_日別INOUT時間売上F.O組数 + WK_AK_日別INOUT時間売上F.O組数,
					A_日別INOUT時間売上F.O客数 = A_日別INOUT時間売上F.O客数 + WK_AK_日別INOUT時間売上F.O客数,
					A_日別INOUT時間売上F.O金額 = A_日別INOUT時間売上F.O金額 + WK_AK_日別INOUT時間売上F.O金額,
					A_日別INOUT時間売上F.S組数 = A_日別INOUT時間売上F.S組数 + WK_AK_日別INOUT時間売上F.S組数,
					A_日別INOUT時間売上F.S客数 = A_日別INOUT時間売上F.S客数 + WK_AK_日別INOUT時間売上F.S客数,
					A_日別INOUT時間売上F.S金額 = A_日別INOUT時間売上F.S金額 + WK_AK_日別INOUT時間売上F.S金額,
					A_日別INOUT時間売上F.ﾕｰｻﾞID = @UserID,
					A_日別INOUT時間売上F.更新日付 = @varSysDate
				FROM A_日別INOUT時間売上F
					INNER JOIN
					(
						SELECT	A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, WAK_履歴F.新売上日 売上日,
								A_日別INOUT時間売上F.INOUT区分, A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, 
								SUM(A_日別INOUT時間売上F.O組数) O組数, SUM(A_日別INOUT時間売上F.O客数) O客数, SUM(A_日別INOUT時間売上F.O金額) O金額, 
								SUM(A_日別INOUT時間売上F.S組数) S組数, SUM(A_日別INOUT時間売上F.S客数) S客数, SUM(A_日別INOUT時間売上F.S金額) S金額 
						FROM A_日別INOUT時間売上F
						INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別INOUT時間売上F.企業CD
							AND WAK_履歴F.店舗CD = A_日別INOUT時間売上F.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別INOUT時間売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd and A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
						GROUP BY A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, A_日別INOUT時間売上F.INOUT区分, 
								A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, WAK_履歴F.新売上日
					) AS WK_AK_日別INOUT時間売上F
					ON A_日別INOUT時間売上F.企業CD = WK_AK_日別INOUT時間売上F.企業CD
					AND A_日別INOUT時間売上F.店舗CD = WK_AK_日別INOUT時間売上F.店舗CD
					AND A_日別INOUT時間売上F.売上日 = WK_AK_日別INOUT時間売上F.売上日
					AND A_日別INOUT時間売上F.INOUT区分 = WK_AK_日別INOUT時間売上F.INOUT区分
					AND A_日別INOUT時間売上F.時間 = WK_AK_日別INOUT時間売上F.時間
					AND A_日別INOUT時間売上F.分 = WK_AK_日別INOUT時間売上F.分
					WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd AND A_日別INOUT時間売上F.店舗CD = @numcTenpoCd AND A_日別INOUT時間売上F.売上日 = @strcNewYmd
					IF @@error <> 0 GOTO Error_Back
					
					--③-2 反映先データにないデータが存在する場合は登録
					INSERT INTO A_日別INOUT時間売上F
					SELECT	WK_AK_日別INOUT時間売上F.企業CD, WK_AK_日別INOUT時間売上F.店舗CD, WK_AK_日別INOUT時間売上F.売上日, 
							WK_AK_日別INOUT時間売上F.INOUT区分, WK_AK_日別INOUT時間売上F.時間, WK_AK_日別INOUT時間売上F.分, 
							WK_AK_日別INOUT時間売上F.O組数, WK_AK_日別INOUT時間売上F.O客数, WK_AK_日別INOUT時間売上F.O金額, 
							WK_AK_日別INOUT時間売上F.S組数, WK_AK_日別INOUT時間売上F.S客数, WK_AK_日別INOUT時間売上F.S金額, 
							@UserID, @varSysDate
						FROM
						(
							SELECT	AK_日別INOUT時間売上F.企業CD, AK_日別INOUT時間売上F.店舗CD, WAK_履歴F.新売上日 売上日,
									AK_日別INOUT時間売上F.INOUT区分, AK_日別INOUT時間売上F.時間, AK_日別INOUT時間売上F.分, 
									SUM(AK_日別INOUT時間売上F.O組数) O組数, SUM(AK_日別INOUT時間売上F.O客数) O客数, SUM(AK_日別INOUT時間売上F.O金額) O金額, 
									SUM(AK_日別INOUT時間売上F.S組数) S組数, SUM(AK_日別INOUT時間売上F.S客数) S客数, SUM(AK_日別INOUT時間売上F.S金額) S金額 
							FROM AK_日別INOUT時間売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = AK_日別INOUT時間売上F.企業CD
								AND WAK_履歴F.店舗CD = AK_日別INOUT時間売上F.店舗CD
								AND WAK_履歴F.旧売上日 = AK_日別INOUT時間売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE AK_日別INOUT時間売上F.企業CD = @numcKigyoCd and AK_日別INOUT時間売上F.店舗CD = @numcTenpoCd
							GROUP BY AK_日別INOUT時間売上F.企業CD, AK_日別INOUT時間売上F.店舗CD, AK_日別INOUT時間売上F.INOUT区分, 
									AK_日別INOUT時間売上F.時間, AK_日別INOUT時間売上F.分, WAK_履歴F.新売上日
						) AS WK_AK_日別INOUT時間売上F
					    WHERE NOT EXISTS
						(SELECT * FROM A_日別INOUT時間売上F
						WHERE A_日別INOUT時間売上F.企業CD = WK_AK_日別INOUT時間売上F.企業CD 
						AND A_日別INOUT時間売上F.店舗CD = WK_AK_日別INOUT時間売上F.店舗CD 
						AND A_日別INOUT時間売上F.売上日 = WK_AK_日別INOUT時間売上F.売上日
						AND A_日別INOUT時間売上F.INOUT区分 = WK_AK_日別INOUT時間売上F.INOUT区分
						AND A_日別INOUT時間売上F.時間 = WK_AK_日別INOUT時間売上F.時間
						AND A_日別INOUT時間売上F.分 = WK_AK_日別INOUT時間売上F.分
					    )
					IF @@error <> 0 GOTO Error_Back
				END

			-- ◆◆◆◆◆A_取消ﾚｼｰﾄHF◆◆◆◆◆	
			--① A_取消ﾚｼｰﾄHF キー重複データを除いて全て登録（キー重複は基本的にありえない）
			INSERT INTO A_取消ﾚｼｰﾄHF
			SELECT AK_取消ﾚｼｰﾄHF.企業CD, AK_取消ﾚｼｰﾄHF.店舗CD, WAK_履歴F.新売上日 AS 売上日
				 , ﾚｼﾞNo, 会計日時, ﾚｼｰﾄNo, 取消区分, 取消元ﾚｼｰﾄNo, ﾚｼﾞ担当者CD, ﾚｼﾞ担当者名, 伝票No, ﾃｰﾌﾞﾙNo, 客数
				 , 席料, ｻｰﾋﾞｽ料, 外税消費税, 内税消費税, 端数値引金額, 単品値引金額, 小計値引金額, 合計後値引金額, 取消金額
				 , 取消後合計金額, ｵｰﾀﾞｰ金額, 商品計, 商品計内税分, 単品値引内税分, 席料内税分, ｻｰﾋﾞｽ料内税分, 小計値引内税分計
				 , 外税対象金額, 内税対象金額, 非課税対象金額, 取消元ﾚｼｰﾄ会計日時, 理由, @UserID, @varSysDate
			  FROM AK_取消ﾚｼｰﾄHF
			 INNER JOIN WAK_履歴F
			    ON WAK_履歴F.企業CD = AK_取消ﾚｼｰﾄHF.企業CD
			   AND WAK_履歴F.店舗CD = AK_取消ﾚｼｰﾄHF.店舗CD
			   AND WAK_履歴F.旧売上日 = AK_取消ﾚｼｰﾄHF.売上日
			   AND WAK_履歴F.新売上日 = @strcNewYmd
			   AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
			   AND WAK_履歴F.SESSIONID = @WkSessionId
			   AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			 WHERE AK_取消ﾚｼｰﾄHF.企業CD = @numcKigyoCd
			   AND AK_取消ﾚｼｰﾄHF.店舗CD = @numcTenpoCd
			   AND NOT EXISTS
				   (SELECT *
					FROM A_取消ﾚｼｰﾄHF
					WHERE A_取消ﾚｼｰﾄHF.企業CD = AK_取消ﾚｼｰﾄHF.企業CD 
					AND A_取消ﾚｼｰﾄHF.店舗CD   = AK_取消ﾚｼｰﾄHF.店舗CD 
					AND A_取消ﾚｼｰﾄHF.売上日   = WAK_履歴F.新売上日
					AND A_取消ﾚｼｰﾄHF.ﾚｼﾞNo    = AK_取消ﾚｼｰﾄHF.ﾚｼﾞNo
					AND A_取消ﾚｼｰﾄHF.会計日時 = AK_取消ﾚｼｰﾄHF.会計日時
					AND A_取消ﾚｼｰﾄHF.ﾚｼｰﾄNo   = AK_取消ﾚｼｰﾄHF.ﾚｼｰﾄNo
				   )
		    IF @@error <> 0 GOTO Error_Back
			
			-- ◆◆◆◆◆A_取消ﾚｼｰﾄMF◆◆◆◆◆	
			--① A_取消ﾚｼｰﾄMF キー重複データを除いて全て登録（キー重複は基本的にありえない）
			INSERT INTO A_取消ﾚｼｰﾄMF (
                 企業CD
                 , 店舗CD
                 , 売上日
                 , ﾚｼﾞNo
                 , 会計日時
                 , ﾚｼｰﾄNo
                 , 行番号
                 , ﾒﾆｭｰ取消区分
                 , ﾒﾆｭｰCD
                 , ﾒﾆｭｰ名称
                 , 消費税区分
                 , 数量
                 , 金額
                 , ﾕｰｻﾞID
                 , 更新日付
                 , 消費税率区分
			)
			SELECT 
			     AK_取消ﾚｼｰﾄMF.企業CD
			     , AK_取消ﾚｼｰﾄMF.店舗CD
			     , WAK_履歴F.新売上日 AS 売上日
				 , ﾚｼﾞNo
				 , 会計日時
				 , ﾚｼｰﾄNo
				 , 行番号
				 , ﾒﾆｭｰ取消区分
				 , ﾒﾆｭｰCD
				 , ﾒﾆｭｰ名称
				 , 消費税区分
				 , 数量
				 , 金額
				 , @UserID
				 , @varSysDate
				 , 消費税率区分
			  FROM AK_取消ﾚｼｰﾄMF
			 INNER JOIN WAK_履歴F
			    ON WAK_履歴F.企業CD   = AK_取消ﾚｼｰﾄMF.企業CD
			   AND WAK_履歴F.店舗CD   = AK_取消ﾚｼｰﾄMF.店舗CD
			   AND WAK_履歴F.旧売上日 = AK_取消ﾚｼｰﾄMF.売上日
			   AND WAK_履歴F.新売上日 = @strcNewYmd
			   AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
			   AND WAK_履歴F.SESSIONID = @WkSessionId
			   AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			 WHERE AK_取消ﾚｼｰﾄMF.企業CD = @numcKigyoCd
			   AND AK_取消ﾚｼｰﾄMF.店舗CD = @numcTenpoCd
			   AND NOT EXISTS
				   (SELECT *
					FROM A_取消ﾚｼｰﾄMF
					WHERE A_取消ﾚｼｰﾄMF.企業CD = AK_取消ﾚｼｰﾄMF.企業CD 
					AND A_取消ﾚｼｰﾄMF.店舗CD   = AK_取消ﾚｼｰﾄMF.店舗CD 
					AND A_取消ﾚｼｰﾄMF.売上日   = WAK_履歴F.新売上日
					AND A_取消ﾚｼｰﾄMF.ﾚｼﾞNo    = AK_取消ﾚｼｰﾄMF.ﾚｼﾞNo
					AND A_取消ﾚｼｰﾄMF.会計日時 = AK_取消ﾚｼｰﾄMF.会計日時
					AND A_取消ﾚｼｰﾄMF.ﾚｼｰﾄNo   = AK_取消ﾚｼｰﾄMF.ﾚｼｰﾄNo
					AND A_取消ﾚｼｰﾄMF.行番号   = AK_取消ﾚｼｰﾄMF.行番号
				   )
		    IF @@error <> 0 GOTO Error_Back

		END

		-- 各売上保留テーブル削除・WAK_履歴F更新
		IF @strcNewYmd <> ''
		BEGIN

			-- AK_日別ﾁｹｯﾄ売上F 削除
			DELETE FROM AK_日別ﾁｹｯﾄ売上F
			FROM AK_日別ﾁｹｯﾄ売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別ﾁｹｯﾄ売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別ﾁｹｯﾄ売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別ﾁｹｯﾄ売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd and AK_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別ﾒﾆｭｰF 削除
			DELETE FROM AK_日別ﾒﾆｭｰF
			FROM AK_日別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and AK_日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別時間別ﾒﾆｭｰF 削除
			DELETE FROM AK_日別時間別ﾒﾆｭｰF
			FROM AK_日別時間別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別時間別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = AK_日別時間別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別時間別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @numcKigyoCd and AK_日別時間別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別ﾒﾆｭｰﾌﾘｰ集計F 削除
			DELETE FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
			FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @numcKigyoCd and AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別INOUTﾒﾆｭｰF 削除
			DELETE FROM AK_日別INOUTﾒﾆｭｰF
			FROM AK_日別INOUTﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別INOUTﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = AK_日別INOUTﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別INOUTﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @numcKigyoCd and AK_日別INOUTﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別INOUT時間別ﾒﾆｭｰF 削除
			DELETE FROM AK_日別INOUT時間別ﾒﾆｭｰF
			FROM AK_日別INOUT時間別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別INOUT時間別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別INOUT時間別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @numcKigyoCd and AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別時間売上F 削除
			DELETE FROM AK_日別時間売上F
			FROM AK_日別時間売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別時間売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別時間売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別時間売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別時間売上F.企業CD = @numcKigyoCd and AK_日別時間売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back
			
			-- AK_日別売上F 削除
			DELETE FROM AK_日別売上F
			FROM AK_日別売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別売上F.企業CD = @numcKigyoCd and AK_日別売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別売上支払明細F 削除
			DELETE FROM AK_日別売上支払明細F
			FROM AK_日別売上支払明細F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別売上支払明細F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別売上支払明細F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別売上支払明細F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別売上支払明細F.企業CD = @numcKigyoCd and AK_日別売上支払明細F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別値引明細F 削除
			DELETE FROM AK_日別値引明細F
			FROM AK_日別値引明細F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別値引明細F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別値引明細F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別値引明細F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別値引明細F.企業CD = @numcKigyoCd and AK_日別値引明細F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別AG売上F 削除
			DELETE FROM AK_日別AG売上F
			FROM AK_日別AG売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別AG売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別AG売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別AG売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別AG売上F.企業CD = @numcKigyoCd and AK_日別AG売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別時間別客層F 削除
			DELETE FROM AK_日別時間別客層F
			FROM AK_日別時間別客層F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別時間別客層F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別時間別客層F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別時間別客層F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別時間別客層F.企業CD = @numcKigyoCd and AK_日別時間別客層F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別時間別客層2017F 削除
			DELETE FROM AK_日別時間別客層2017F
			FROM AK_日別時間別客層2017F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別時間別客層2017F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別時間別客層2017F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別時間別客層2017F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別時間別客層2017F.企業CD = @numcKigyoCd and AK_日別時間別客層2017F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別客層F 削除
			DELETE FROM AK_日別客層F
			FROM AK_日別客層F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別客層F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別客層F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別客層F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別客層F.企業CD = @numcKigyoCd and AK_日別客層F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_ｻﾝｴﾊﾞｰ会計F 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ会計F
			FROM AK_ｻﾝｴﾊﾞｰ会計F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ会計F.企業CD
				AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ会計F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ会計F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd and AK_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_ｻﾝｴﾊﾞｰ日報報告F 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ日報報告F
			FROM AK_ｻﾝｴﾊﾞｰ日報報告F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD
				AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ日報報告F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd and AK_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_ｻﾝｴﾊﾞｰ売上伝票HF 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
			FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
				AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd and AK_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_ｻﾝｴﾊﾞｰ売上伝票MF 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ売上伝票MF
			FROM AK_ｻﾝｴﾊﾞｰ売上伝票MF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
				AND WAK_履歴F.店舗CD = AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = @numcKigyoCd and AK_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_ｴﾗｰ日別ﾒﾆｭｰF 削除
			DELETE FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
			FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別売上支払明細F2 削除
			DELETE FROM AK_日別売上支払明細F2
			FROM AK_日別売上支払明細F2
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別売上支払明細F2.企業CD
				AND WAK_履歴F.店舗CD = AK_日別売上支払明細F2.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別売上支払明細F2.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別売上支払明細F2.企業CD = @numcKigyoCd and AK_日別売上支払明細F2.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別値引明細F2 削除
			DELETE FROM AK_日別値引明細F2
			FROM AK_日別値引明細F2
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別値引明細F2.企業CD
				AND WAK_履歴F.店舗CD = AK_日別値引明細F2.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別値引明細F2.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別値引明細F2.企業CD = @numcKigyoCd and AK_日別値引明細F2.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別ｸﾚｼﾞｯﾄ売上F 削除
			DELETE FROM AK_日別ｸﾚｼﾞｯﾄ売上F
			FROM AK_日別ｸﾚｼﾞｯﾄ売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別ｸﾚｼﾞｯﾄ売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd and AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_日別売上F2 削除
			DELETE FROM AK_日別売上F2
			FROM AK_日別売上F2
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別売上F2.企業CD
				AND WAK_履歴F.店舗CD = AK_日別売上F2.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別売上F2.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別売上F2.企業CD = @numcKigyoCd and AK_日別売上F2.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back
			
			-- AK_日別INOUT時間売上F 削除
			DELETE FROM AK_日別INOUT時間売上F
			FROM AK_日別INOUT時間売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_日別INOUT時間売上F.企業CD
				AND WAK_履歴F.店舗CD = AK_日別INOUT時間売上F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_日別INOUT時間売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_日別INOUT時間売上F.企業CD = @numcKigyoCd and AK_日別INOUT時間売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_取消ﾚｼｰﾄHF 削除
			DELETE FROM AK_取消ﾚｼｰﾄHF
			FROM AK_取消ﾚｼｰﾄHF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_取消ﾚｼｰﾄHF.企業CD
				AND WAK_履歴F.店舗CD = AK_取消ﾚｼｰﾄHF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_取消ﾚｼｰﾄHF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_取消ﾚｼｰﾄHF.企業CD = @numcKigyoCd
			AND AK_取消ﾚｼｰﾄHF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- AK_取消ﾚｼｰﾄMF 削除
			DELETE FROM AK_取消ﾚｼｰﾄMF
			FROM AK_取消ﾚｼｰﾄMF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_取消ﾚｼｰﾄMF.企業CD
				AND WAK_履歴F.店舗CD = AK_取消ﾚｼｰﾄMF.店舗CD
				AND WAK_履歴F.旧売上日 = AK_取消ﾚｼｰﾄMF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			WHERE AK_取消ﾚｼｰﾄMF.企業CD = @numcKigyoCd
			AND AK_取消ﾚｼｰﾄMF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- 合算済み区分をUPDATE（※日報事前入力データ登録区分が2(合算)の場合のみ）
			UPDATE A_日報事前入力F 
			SET 合算済み区分 = 1  --(合算済み)
				, ﾕｰｻﾞID = @UserID
				, 更新日付 = @varSysDate
			WHERE 企業CD = @numcKigyoCd
			AND 店舗CD = @numcTenpoCd
			AND 売上日 = @strcNewYmd
			AND	EXISTS (
				SELECT * 
				FROM M_企業修正 
				WHERE 企業CD = A_日報事前入力F.企業CD 
				AND 日報事前入力データ登録区分 = 2
			)
			IF @@error <> 0 GOTO Error_Back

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
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = AK_履歴F.企業CD
				AND WAK_履歴F.店舗CD = AK_履歴F.店舗CD
				AND WAK_履歴F.旧売上日 = AK_履歴F.旧売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
			 WHERE AK_履歴F.企業CD = @numcKigyoCd AND AK_履歴F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back
			IF @intwCnt = 0
				BEGIN
					INSERT INTO AK_履歴F (企業CD,店舗CD,旧売上日,新売上日,売上額,ﾕｰｻﾞｰID,更新日付)
					 SELECT WAK_履歴F.企業CD,WAK_履歴F.店舗CD,WAK_履歴F.旧売上日,WAK_履歴F.新売上日,WAK_履歴F.売上額,@UserID,@varSysDate 
					  FROM WAK_履歴F
			 			WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.新売上日 = @strcNewYmd
					  	AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime
/* add-sta Rev 13.6.6 */
					SELECT @numRowCount = @@rowcount + @numRowCount
/* add-sta Rev 13.6.6 */
				END 
			ELSE
				BEGIN
					UPDATE AK_履歴F SET 新売上日 = WAK_履歴F.新売上日,売上額 = WAK_履歴F.売上額,ﾕｰｻﾞｰID = @UserID, 更新日付 = @varSysDate
					FROM AK_履歴F
					INNER JOIN WAK_履歴F
					ON WAK_履歴F.企業CD = AK_履歴F.企業CD
					AND WAK_履歴F.店舗CD = AK_履歴F.店舗CD
					AND WAK_履歴F.旧売上日 = AK_履歴F.旧売上日
					AND WAK_履歴F.新売上日 = @strcNewYmd
					AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
					AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					WHERE AK_履歴F.企業CD = @numcKigyoCd AND AK_履歴F.店舗CD = @numcTenpoCd AND AK_履歴F.新売上日 = @strcNewYmd

/* add-sta Rev 13.6.6 */
					SELECT @numRowCount = @@rowcount + @numRowCount
/* add-sta Rev 13.6.6 */
					
					INSERT INTO AK_履歴F (企業CD,店舗CD,旧売上日,新売上日,売上額,ﾕｰｻﾞｰID,更新日付)
					 SELECT WAK_履歴F.企業CD,WAK_履歴F.店舗CD,WAK_履歴F.旧売上日,WAK_履歴F.新売上日,WAK_履歴F.売上額,@UserID,@varSysDate 
					  FROM WAK_履歴F
			 			WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.新売上日 = @strcNewYmd
					  	AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					    AND NOT EXISTS
						(SELECT * FROM AK_履歴F
						WHERE AK_履歴F.企業CD = WAK_履歴F.企業CD 
						AND AK_履歴F.店舗CD = WAK_履歴F.店舗CD 
						AND AK_履歴F.旧売上日 = WAK_履歴F.旧売上日
						AND AK_履歴F.新売上日 = WAK_履歴F.新売上日
					    )
/* add-sta Rev 13.6.6 */
					SELECT @numRowCount = @@rowcount + @numRowCount
/* add-sta Rev 13.6.6 */
				END
			IF @@error <> 0 GOTO Error_Back			
			
/* add-sta Rev 13.6.6 */
			-- 売上日をWAK_履歴Fより取得
			-- G_売上出庫対象F 登録(旧売上日)
			IF @numRowCount <> 0
				BEGIN
					DECLARE csrUriageSyukko CURSOR FOR

					SELECT
						企業CD ,店舗CD ,旧売上日
					 FROM   WAK_履歴F
					WHERE   新売上日  = @strcNewYmd
					  AND   SESSIONID = @WkSessionId
					  AND   作成日時  = @strcUpdCheckTime
					  AND   処理ﾌﾗｸﾞ  = 1
					  AND   企業CD    = @numcKigyoCd
					  AND   店舗CD    = @numcTenpoCd
					  AND   NOT EXISTS (
							     SELECT * FROM G_売上出庫対象F
							             WHERE 企業CD                 = @numcKigyoCd
							               AND 店舗CD                 = @numcTenpoCd
							               AND G_売上出庫対象F.売上日 = WAK_履歴F.旧売上日
					                   )

					OPEN csrUriageSyukko
					FETCH NEXT FROM csrUriageSyukko
					INTO @numKigyoCdUriage, @numTenpoCdUriage, @strYmdUriageUriage

					WHILE @@FETCH_STATUS <> -1
						BEGIN
							EXEC PG_売上出庫対象登録 @numKigyoCdUriage, @numTenpoCdUriage, @strYmdUriageUriage
							IF @@error <> 0 GOTO Error_Back

							/* 次データを読み込み */
							FETCH NEXT FROM csrUriageSyukko
							INTO @numKigyoCdUriage, @numTenpoCdUriage, @strYmdUriageUriage
						END

					CLOSE csrUriageSyukko
					DEALLOCATE csrUriageSyukko

					-- G_売上出庫対象F 登録(新売上日)
					EXEC PG_売上出庫対象登録 @numcKigyoCd, @numcTenpoCd, @strcNewYmd

					IF @@error <> 0 GOTO Error_Back
				END
/* add-end Rev 13.6.6 */
			
		END
	
	RETURN 0

/* エラー時処理 */
Error_Back:

	IF @ret <> 0 
		RETURN @ret
	ELSE
		IF @intError = 0
			RETURN @@error
		ELSE
			RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

