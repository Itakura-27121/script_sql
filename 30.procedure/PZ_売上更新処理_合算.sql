if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_売上更新処理_合算]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_売上更新処理_合算]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_売上更新処理_合算
/*
	■引数
*/
	@numcKigyoCd						numeric(8,0),	/* 企業CD */
	@numcTenpoCd						numeric(4,0),	/* 店舗CD */
	@strcOldYmd							varchar(1000),	/* 旧売上日(合算の場合、複数日が対象となる事があるため) */
	@strcNewYmd							varchar(10),	/* 新売上日 */
	@strcUpdCheckTime					varchar(19),	/* 他ユーザ更新チェック用時間 */
	@UserID 							varchar(8),		/* ﾕｰｻﾞID */
	@TimeStump 							varchar(19),	/* 更新日付 */
	@WkSessionId						varchar(20),	/* WKｾｯｼｮﾝID */
	@numcMenuKbn						numeric(1,0)	/* メニュー設定区分 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_売上更新処理_合算
//  機能概要  : 新売上日に妥当な年月日が設定がされ、処理が合算の場合、各売上テーブル更新(合算)。
//  引数      : 上記参照
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError)	0：正常終了、1：重複ｴﾗｰ、2：他ﾕｰｻﾞ更新ｴﾗｰ
//  備考      : 作業中データの更新日付（WAK_履歴F：引数の更新日付）には '*' + ｾｯｼｮﾝIDが設定
//  更新履歴  : Rev 13.3.26  新規作成 by 高木
//            : Rev 13.6.6   G_売上出庫対象Fの登録処理を追加 by 江崎
//            : Rev 16.2.26  テーブル追加対応（A_取消ﾚｼｰﾄHF、A_取消ﾚｼｰﾄMF）、項目追加対応（A_日別売上F2） by 鈴木
//            : Rev 16.12.27 No.16_063 TECPOSでメニュー設定区分正常化対応(s-3) 引数にﾒﾆｭｰ設定区分を追加 by 佐藤
//            : Rev 17.3.24  No.16_083 TECPOS 客層別売上集信対応(s-7) 日別時間別客層2017Fに関する処理を追加 by 八太
//            : Rev 18.2.27  No.17_084 売上日報、金種入力対応(s-812) by 吉村み
//            : Rev 18.4.12  No.18_019  売上データダウンロード項目追加の件(s-843) by 藤本
//            : Rev 18.7.12  No.18_034 売上データダウンロード項目追加の件②(s-853) by 八太
//            : Rev 19.7.29  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
//            : Rev 21.6.7   No.208 NEC集信売上区分取込処理拡張の件（s-1087） by 倉元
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
DECLARE @intFlg							int				/* ﾌﾗｸﾞ */

DECLARE @ret		int

/* add-sta Rev 13.6.6 */
DECLARE @numRowCount					int				/* 更新件数 */
DECLARE @numKigyoCdUriage				numeric(8,0)	/* 企業CD(フェッチ用) */ 
DECLARE @numTenpoCdUriage				numeric(4,0)	/* 店舗CD(フェッチ用) */ 
DECLARE @strYmdUriageUriage				varchar(10)		/* 売上日(フェッチ用) */ 
/* add-end Rev 13.6.6 */

/*------------------------*/
/*  売上更新処理（合算）  */
/*------------------------*/

	-- SYSTEM日付取得
	SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')

	-- ■新売上日に妥当な年月日が設定がされている場合、各売上テーブル更新（合算）
	IF IsDate(@strcNewYmd) = 1
	BEGIN

		/*
			◆◆◆ データ更新 ◆◆◆
			【処理の流れ】
			①新売上日の実績データが存在するか確認
			②①にてデータが存在しない場合：登録処理、存在する場合：更新処理
			　※WAK_履歴Fにて新売上日が@strcNewYmdで、処理ﾌﾗｸﾞ=1(合算)となるデータから
			　　合算対象のデータを取得する
			　　実績データが存在する場合は、上記と対象の実績データとの集計値
		*/
		-- １）
		-- 【A_日別ﾁｹｯﾄ売上F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別ﾁｹｯﾄ売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別ﾁｹｯﾄ売上F
				SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD, @strcNewYmd
				,A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD,A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称
				,WK_SUM_A_日別ﾁｹｯﾄ売上F.件数,WK_SUM_A_日別ﾁｹｯﾄ売上F.金額 
				, @UserID, @varSysDate
				FROM A_日別ﾁｹｯﾄ売上F
				INNER JOIN
				(
					SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,MAX(売上日) AS MAX売上日,ﾁｹｯﾄCD 
					FROM A_日別ﾁｹｯﾄ売上F
				      INNER JOIN WAK_履歴F
				      ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
						AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
						AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
					GROUP BY A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
				) AS WK_TICKETNM
				ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_TICKETNM.企業CD
				AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_TICKETNM.店舗CD
				AND A_日別ﾁｹｯﾄ売上F.売上日 = WK_TICKETNM.MAX売上日
				AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_TICKETNM.ﾁｹｯﾄCD
				INNER JOIN 
				(
					SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD,SUM(件数) AS 件数,SUM(金額) AS 金額 
					FROM A_日別ﾁｹｯﾄ売上F
				      INNER JOIN WAK_履歴F
				      ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
						AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
						AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
						AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
					GROUP BY A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
				) AS WK_SUM_A_日別ﾁｹｯﾄ売上F
				ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_SUM_A_日別ﾁｹｯﾄ売上F.企業CD
				AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_SUM_A_日別ﾁｹｯﾄ売上F.店舗CD
				AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_SUM_A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別ﾁｹｯﾄ売上F SET 
					A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称 = (CASE WHEN A_日別ﾁｹｯﾄ売上F.売上日 > WK_A_日別ﾁｹｯﾄ売上F.MAX売上日 THEN A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称 ELSE WK_A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称 END),
					A_日別ﾁｹｯﾄ売上F.件数 = A_日別ﾁｹｯﾄ売上F.件数 + WK_A_日別ﾁｹｯﾄ売上F.件数,
					A_日別ﾁｹｯﾄ売上F.金額 = A_日別ﾁｹｯﾄ売上F.金額 + WK_A_日別ﾁｹｯﾄ売上F.金額,
					A_日別ﾁｹｯﾄ売上F.ﾕｰｻﾞID = @UserID,
					A_日別ﾁｹｯﾄ売上F.更新日付 = @varSysDate
					FROM A_日別ﾁｹｯﾄ売上F 
					INNER JOIN 
					(
						SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,WK_TICKETNM.MAX売上日
						,A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD,A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称,WK_SUM_A_日別ﾁｹｯﾄ売上F.件数,WK_SUM_A_日別ﾁｹｯﾄ売上F.金額 
						FROM A_日別ﾁｹｯﾄ売上F
						INNER JOIN
						(
							SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,MAX(売上日) AS MAX売上日,ﾁｹｯﾄCD 
							FROM A_日別ﾁｹｯﾄ売上F
						      INNER JOIN WAK_履歴F
						      ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
							GROUP BY A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
					) AS WK_TICKETNM
					ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_TICKETNM.企業CD
					AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_TICKETNM.店舗CD
					AND A_日別ﾁｹｯﾄ売上F.売上日 = WK_TICKETNM.MAX売上日
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_TICKETNM.ﾁｹｯﾄCD
					INNER JOIN 
					(
						SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD,SUM(件数) AS 件数,SUM(金額) AS 金額 
						FROM A_日別ﾁｹｯﾄ売上F
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
						GROUP BY A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
					) AS WK_SUM_A_日別ﾁｹｯﾄ売上F
					ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_SUM_A_日別ﾁｹｯﾄ売上F.企業CD
					AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_SUM_A_日別ﾁｹｯﾄ売上F.店舗CD
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_SUM_A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					) AS WK_A_日別ﾁｹｯﾄ売上F
					ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_A_日別ﾁｹｯﾄ売上F.企業CD
					AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_A_日別ﾁｹｯﾄ売上F.店舗CD
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd AND A_日別ﾁｹｯﾄ売上F.売上日 = @strcNewYmd 

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別ﾁｹｯﾄ売上F
					SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD, @strcNewYmd
					,A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD,A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄ名称
					,WK_SUM_A_日別ﾁｹｯﾄ売上F.件数,WK_SUM_A_日別ﾁｹｯﾄ売上F.金額 
					, @UserID, @varSysDate
					FROM A_日別ﾁｹｯﾄ売上F
					INNER JOIN
					(
						SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,MAX(売上日) AS MAX売上日,ﾁｹｯﾄCD 
						FROM A_日別ﾁｹｯﾄ売上F
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
						GROUP BY A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
					) AS WK_TICKETNM
					ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_TICKETNM.企業CD
					AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_TICKETNM.店舗CD
					AND A_日別ﾁｹｯﾄ売上F.売上日 = WK_TICKETNM.MAX売上日
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_TICKETNM.ﾁｹｯﾄCD
					INNER JOIN 
					(
						SELECT A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD,SUM(件数) AS 件数,SUM(金額) AS 金額 
						FROM A_日別ﾁｹｯﾄ売上F
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
							AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd 
						GROUP BY A_日別ﾁｹｯﾄ売上F.企業CD,A_日別ﾁｹｯﾄ売上F.店舗CD,ﾁｹｯﾄCD
					) AS WK_SUM_A_日別ﾁｹｯﾄ売上F
					ON A_日別ﾁｹｯﾄ売上F.企業CD = WK_SUM_A_日別ﾁｹｯﾄ売上F.企業CD
					AND A_日別ﾁｹｯﾄ売上F.店舗CD = WK_SUM_A_日別ﾁｹｯﾄ売上F.店舗CD
					AND A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = WK_SUM_A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					WHERE NOT EXISTS (
							SELECT * FROM A_日別ﾁｹｯﾄ売上F AS EXISTS_TBL
							WHERE EXISTS_TBL.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD 
							AND EXISTS_TBL.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD 
							AND EXISTS_TBL.売上日 = @strcNewYmd
							AND EXISTS_TBL.ﾁｹｯﾄCD = A_日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
						)
			END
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
		-- 【A_日別ﾒﾆｭｰF、A_日別時間別ﾒﾆｭｰF、A_日別ﾒﾆｭｰﾌﾘｰ集計F、A_日別INOUTﾒﾆｭｰF、A_日別INOUT時間別ﾒﾆｭｰF】 更新
		execute @ret = PZ_ﾒﾆｭｰ名称付替処理_合算 @numcKigyoCd,@numcTenpoCd,@strcOldYmd,@strcNewYmd,1,@UserID,@TimeStump,@strcUpdCheckTime, @WkSessionId,@numcMenuKbn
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
		-- 【A_日別時間売上F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別時間売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別時間売上F
					SELECT	A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, A_日別時間売上F.売上日, 
							A_日別時間売上F.時間, A_日別時間売上F.分, 
							A_日別時間売上F.O組数, A_日別時間売上F.O客数, A_日別時間売上F.O金額, 
							A_日別時間売上F.S組数, A_日別時間売上F.S客数, A_日別時間売上F.S金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間売上F.時間, A_日別時間売上F.分, 
									SUM(A_日別時間売上F.O組数) O組数, SUM(A_日別時間売上F.O客数) O客数, SUM(A_日別時間売上F.O金額) O金額, 
									SUM(A_日別時間売上F.S組数) S組数, SUM(A_日別時間売上F.S客数) S客数, SUM(A_日別時間売上F.S金額) S金額 
							FROM A_日別時間売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別時間売上F.企業CD = @numcKigyoCd and A_日別時間売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, A_日別時間売上F.時間, A_日別時間売上F.分, WAK_履歴F.新売上日
						) A_日別時間売上F
					WHERE A_日別時間売上F.企業CD = @numcKigyoCd AND A_日別時間売上F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別時間売上F SET 
					A_日別時間売上F.O組数 = A_日別時間売上F.O組数 + A_日別時間売上F_合算元.O組数,
					A_日別時間売上F.O客数 = A_日別時間売上F.O客数 + A_日別時間売上F_合算元.O客数,
					A_日別時間売上F.O金額 = A_日別時間売上F.O金額 + A_日別時間売上F_合算元.O金額,
					A_日別時間売上F.S組数 = A_日別時間売上F.S組数 + A_日別時間売上F_合算元.S組数,
					A_日別時間売上F.S客数 = A_日別時間売上F.S客数 + A_日別時間売上F_合算元.S客数,
					A_日別時間売上F.S金額 = A_日別時間売上F.S金額 + A_日別時間売上F_合算元.S金額,
					A_日別時間売上F.ﾕｰｻﾞID = @UserID,
					A_日別時間売上F.更新日付 = @varSysDate
				FROM A_日別時間売上F
				INNER JOIN (
							SELECT	A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間売上F.時間, A_日別時間売上F.分, 
									SUM(A_日別時間売上F.O組数) O組数, SUM(A_日別時間売上F.O客数) O客数, SUM(A_日別時間売上F.O金額) O金額, 
									SUM(A_日別時間売上F.S組数) S組数, SUM(A_日別時間売上F.S客数) S客数, SUM(A_日別時間売上F.S金額) S金額 
							FROM A_日別時間売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別時間売上F.企業CD = @numcKigyoCd and A_日別時間売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, A_日別時間売上F.時間, A_日別時間売上F.分, WAK_履歴F.新売上日
						) A_日別時間売上F_合算元
					ON A_日別時間売上F.企業CD = A_日別時間売上F_合算元.企業CD 
					AND A_日別時間売上F.店舗CD = A_日別時間売上F_合算元.店舗CD
					AND A_日別時間売上F.売上日 = A_日別時間売上F_合算元.売上日
					AND A_日別時間売上F.時間 = A_日別時間売上F_合算元.時間
					AND A_日別時間売上F.分 = A_日別時間売上F_合算元.分
				WHERE A_日別時間売上F.企業CD = @numcKigyoCd AND A_日別時間売上F.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別時間売上F
					SELECT	A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, A_日別時間売上F.売上日, 
							A_日別時間売上F.時間, A_日別時間売上F.分, 
							A_日別時間売上F.O組数, A_日別時間売上F.O客数, A_日別時間売上F.O金額, 
							A_日別時間売上F.S組数, A_日別時間売上F.S客数, A_日別時間売上F.S金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間売上F.時間, A_日別時間売上F.分, 
									SUM(A_日別時間売上F.O組数) O組数, SUM(A_日別時間売上F.O客数) O客数, SUM(A_日別時間売上F.O金額) O金額, 
									SUM(A_日別時間売上F.S組数) S組数, SUM(A_日別時間売上F.S客数) S客数, SUM(A_日別時間売上F.S金額) S金額 
							FROM A_日別時間売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別時間売上F.企業CD = @numcKigyoCd and A_日別時間売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, A_日別時間売上F.時間, A_日別時間売上F.分, WAK_履歴F.新売上日
						) A_日別時間売上F
					WHERE A_日別時間売上F.企業CD = @numcKigyoCd AND A_日別時間売上F.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_日別時間売上F A_日別時間売上F_合算先 
							WHERE A_日別時間売上F_合算先.企業CD = A_日別時間売上F.企業CD 
							AND A_日別時間売上F_合算先.店舗CD = A_日別時間売上F.店舗CD 
							AND A_日別時間売上F_合算先.売上日 = A_日別時間売上F.売上日
							AND A_日別時間売上F_合算先.時間 = A_日別時間売上F.時間
							AND A_日別時間売上F_合算先.分 = A_日別時間売上F.分
						)
			END
		IF @@error <> 0 GOTO Error_Back

		-- ７）
		-- 【A_ｻﾝｴﾊﾞｰ会計F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_ｻﾝｴﾊﾞｰ会計F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_ｻﾝｴﾊﾞｰ会計F
					    SELECT WK_A_ｻﾝｴﾊﾞｰ会計F.企業CD, WK_A_ｻﾝｴﾊﾞｰ会計F.店舗CD, @strcNewYmd, WK_A_ｻﾝｴﾊﾞｰ会計F.送料, WK_SYAIN.社員CD, @UserID, @varSysDate
					    FROM 
					    (SELECT A_ｻﾝｴﾊﾞｰ会計F.企業CD, A_ｻﾝｴﾊﾞｰ会計F.店舗CD, SUM(送料) AS 送料
					      FROM A_ｻﾝｴﾊﾞｰ会計F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ会計F.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
					     GROUP BY A_ｻﾝｴﾊﾞｰ会計F.企業CD ,A_ｻﾝｴﾊﾞｰ会計F.店舗CD
					    ) AS WK_A_ｻﾝｴﾊﾞｰ会計F
					    LEFT JOIN 
					    (SELECT A_ｻﾝｴﾊﾞｰ会計F.企業CD, A_ｻﾝｴﾊﾞｰ会計F.店舗CD, 社員CD
					    FROM A_ｻﾝｴﾊﾞｰ会計F
					    WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
					    AND 売上日 = 
					    	(SELECT MAX(旧売上日) FROM WAK_履歴F 
					    	INNER JOIN A_ｻﾝｴﾊﾞｰ会計F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ会計F.売上日
					    	WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND 新売上日 = @strcNewYmd AND 処理ﾌﾗｸﾞ = 1
					    	AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					    	)				    
					    ) AS WK_SYAIN
					    ON WK_A_ｻﾝｴﾊﾞｰ会計F.企業CD = WK_SYAIN.企業CD
					    AND WK_A_ｻﾝｴﾊﾞｰ会計F.店舗CD = WK_SYAIN.店舗CD
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_ｻﾝｴﾊﾞｰ会計F SET 
					A_ｻﾝｴﾊﾞｰ会計F.送料 = A_ｻﾝｴﾊﾞｰ会計F.送料 + WK_A_ｻﾝｴﾊﾞｰ会計F.送料, 
					A_ｻﾝｴﾊﾞｰ会計F.社員CD = (CASE WHEN A_ｻﾝｴﾊﾞｰ会計F.売上日 > WK_SYAIN.売上日 THEN A_ｻﾝｴﾊﾞｰ会計F.社員CD ELSE WK_SYAIN.社員CD END), 
					A_ｻﾝｴﾊﾞｰ会計F.ﾕｰｻﾞID = @UserID,
					A_ｻﾝｴﾊﾞｰ会計F.更新日付 = @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ会計F
					INNER JOIN 
					    (SELECT A_ｻﾝｴﾊﾞｰ会計F.企業CD, A_ｻﾝｴﾊﾞｰ会計F.店舗CD,SUM(送料) AS 送料
					      FROM A_ｻﾝｴﾊﾞｰ会計F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ会計F.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
					     GROUP BY A_ｻﾝｴﾊﾞｰ会計F.企業CD ,A_ｻﾝｴﾊﾞｰ会計F.店舗CD,WAK_履歴F.新売上日
					    ) AS WK_A_ｻﾝｴﾊﾞｰ会計F
					ON A_ｻﾝｴﾊﾞｰ会計F.企業CD = WK_A_ｻﾝｴﾊﾞｰ会計F.企業CD
					AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = WK_A_ｻﾝｴﾊﾞｰ会計F.店舗CD
				    LEFT JOIN 
				    (SELECT A_ｻﾝｴﾊﾞｰ会計F.企業CD, A_ｻﾝｴﾊﾞｰ会計F.売上日,A_ｻﾝｴﾊﾞｰ会計F.店舗CD, 社員CD
				    FROM A_ｻﾝｴﾊﾞｰ会計F
				    WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
				    AND 売上日 = 
					    	(SELECT MAX(旧売上日) FROM WAK_履歴F 
					    	INNER JOIN A_ｻﾝｴﾊﾞｰ会計F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ会計F.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ会計F.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ会計F.売上日
					    	WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND 新売上日 = @strcNewYmd AND 処理ﾌﾗｸﾞ = 1
					    	AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					    	)				    
				    ) AS WK_SYAIN
				    ON WK_A_ｻﾝｴﾊﾞｰ会計F.企業CD = WK_SYAIN.企業CD
				    AND WK_A_ｻﾝｴﾊﾞｰ会計F.店舗CD = WK_SYAIN.店舗CD				    
					WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd AND A_ｻﾝｴﾊﾞｰ会計F.売上日 = @strcNewYmd

			END
		IF @@error <> 0 GOTO Error_Back

		-- ８）
		-- 【A_ｻﾝｴﾊﾞｰ日報報告F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_ｻﾝｴﾊﾞｰ日報報告F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_ｻﾝｴﾊﾞｰ日報報告F
					SELECT	A_ｻﾝｴﾊﾞｰ日報報告F.企業CD, A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, A_ｻﾝｴﾊﾞｰ日報報告F.売上日, 
							A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数, A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数, A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数, 
							A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数, A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額, A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数, 
							A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数, @UserID, @varSysDate
					FROM (
							SELECT	A_ｻﾝｴﾊﾞｰ日報報告F.企業CD, A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, WAK_履歴F.新売上日 売上日,
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数) ｺｰﾋｰﾁｹｯﾄ販売枚数, SUM(A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数) ｺｰﾋｰﾁｹｯﾄ回収枚数, 
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数) DMﾁｹｯﾄ回収枚数, SUM(A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数) 別注ｷﾞﾌﾄｾｯﾄ数, 
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額) 別注ｷﾞﾌﾄ金額, SUM(A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数) 無料試飲券回収枚数, 
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数) その他販促券回収枚数
							FROM A_ｻﾝｴﾊﾞｰ日報報告F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ日報報告F.企業CD
								AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
								AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ日報報告F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd and A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
							GROUP BY A_ｻﾝｴﾊﾞｰ日報報告F.企業CD, A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, WAK_履歴F.新売上日
						) A_ｻﾝｴﾊﾞｰ日報報告F
					WHERE A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_ｻﾝｴﾊﾞｰ日報報告F SET 
					A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数 = A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.ｺｰﾋｰﾁｹｯﾄ販売枚数,
					A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数 = A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.ｺｰﾋｰﾁｹｯﾄ回収枚数,
					A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数 = A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.DMﾁｹｯﾄ回収枚数,
					A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数 = A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.別注ｷﾞﾌﾄｾｯﾄ数,
					A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額 = A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.別注ｷﾞﾌﾄ金額,
					A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数 = A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.無料試飲券回収枚数,
					A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数 = A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数 + A_ｻﾝｴﾊﾞｰ日報報告F_合算元.その他販促券回収枚数,
					A_ｻﾝｴﾊﾞｰ日報報告F.ﾕｰｻﾞID = @UserID,
					A_ｻﾝｴﾊﾞｰ日報報告F.更新日付 = @varSysDate
				FROM A_ｻﾝｴﾊﾞｰ日報報告F
				INNER JOIN (
							SELECT	A_ｻﾝｴﾊﾞｰ日報報告F.企業CD, A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, WAK_履歴F.新売上日 売上日,
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ販売枚数) ｺｰﾋｰﾁｹｯﾄ販売枚数, SUM(A_ｻﾝｴﾊﾞｰ日報報告F.ｺｰﾋｰﾁｹｯﾄ回収枚数) ｺｰﾋｰﾁｹｯﾄ回収枚数, 
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.DMﾁｹｯﾄ回収枚数) DMﾁｹｯﾄ回収枚数, SUM(A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄｾｯﾄ数) 別注ｷﾞﾌﾄｾｯﾄ数, 
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.別注ｷﾞﾌﾄ金額) 別注ｷﾞﾌﾄ金額, SUM(A_ｻﾝｴﾊﾞｰ日報報告F.無料試飲券回収枚数) 無料試飲券回収枚数, 
									SUM(A_ｻﾝｴﾊﾞｰ日報報告F.その他販促券回収枚数) その他販促券回収枚数
							FROM A_ｻﾝｴﾊﾞｰ日報報告F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ日報報告F.企業CD
								AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
								AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ日報報告F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd and A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
							GROUP BY A_ｻﾝｴﾊﾞｰ日報報告F.企業CD, A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD, WAK_履歴F.新売上日
						) A_ｻﾝｴﾊﾞｰ日報報告F_合算元
					ON A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = A_ｻﾝｴﾊﾞｰ日報報告F_合算元.企業CD 
					AND A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = A_ｻﾝｴﾊﾞｰ日報報告F_合算元.店舗CD
					AND A_ｻﾝｴﾊﾞｰ日報報告F.売上日 = A_ｻﾝｴﾊﾞｰ日報報告F_合算元.売上日
				WHERE A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd

			END
		IF @@error <> 0 GOTO Error_Back

		-- ９）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票HF】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票HF
					    SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,@strcNewYmd, A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						,A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分,A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法
						,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.客数,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額
						,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数
						, @UserID, @varSysDate
						FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
						INNER JOIN 
						(SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,MAX(売上日) AS MAX売上日,A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) WK_MAX
						ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_MAX.企業CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_MAX.店舗CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日=WK_MAX.MAX売上日
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_MAX.伝票時間帯
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_MAX.連番
						INNER JOIN 
						(
						SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 AS 売上日, A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			    		, SUM(客数) AS 客数, SUM(伝票ﾏｽﾀ合計金額) AS 伝票ﾏｽﾀ合計金額, SUM(伝票合計金額) AS 伝票合計金額
			    		, SUM(ﾁｹｯﾄ枚数) AS ﾁｹｯﾄ枚数, SUM(ｾｯﾄ数) AS ｾｯﾄ数 
					      FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 , A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) AS WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF
						ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_ｻﾝｴﾊﾞｰ売上伝票HF SET 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分 =  (CASE WHEN A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 > WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.MAX売上日 THEN A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分 ELSE WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分 END), 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法 =  (CASE WHEN A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 > WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.MAX売上日 THEN A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法 ELSE WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法 END), 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.客数 = A_ｻﾝｴﾊﾞｰ売上伝票HF.客数 + WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.客数, 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額 = A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額 + WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額, 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額 = A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額 + WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額, 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数 = A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数 + WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数, 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数 = A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数 + WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数, 
					A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾕｰｻﾞID = @UserID,
					A_ｻﾝｴﾊﾞｰ売上伝票HF.更新日付 = @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
					INNER JOIN 
						(SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, MAX売上日, A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						,A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分,A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法
						,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.客数,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額
						,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数						
						FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
						INNER JOIN 
						(SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,MAX(売上日) AS MAX売上日,A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) WK_MAX
						ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_MAX.企業CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_MAX.店舗CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日=WK_MAX.MAX売上日
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_MAX.伝票時間帯
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_MAX.連番
						INNER JOIN 
						(
						SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 AS 売上日, A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			    		, SUM(客数) AS 客数, SUM(伝票ﾏｽﾀ合計金額) AS 伝票ﾏｽﾀ合計金額, SUM(伝票合計金額) AS 伝票合計金額
			    		, SUM(ﾁｹｯﾄ枚数) AS ﾁｹｯﾄ枚数, SUM(ｾｯﾄ数) AS ｾｯﾄ数 
					      FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 , A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) AS WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF
						ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					) AS WK_A_ｻﾝｴﾊﾞｰ売上伝票HF
					ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
					AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
				    AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯 = WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
				    AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番 = WK_A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日 = @strcNewYmd


				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票HF
					    SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,@strcNewYmd, A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						,A_ｻﾝｴﾊﾞｰ売上伝票HF.売上区分,A_ｻﾝｴﾊﾞｰ売上伝票HF.入力方法
						,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.客数,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票ﾏｽﾀ合計金額
						,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票合計金額,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.ﾁｹｯﾄ枚数,WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.ｾｯﾄ数
						, @UserID, @varSysDate
						FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
						INNER JOIN 
						(SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,MAX(売上日) AS MAX売上日,A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
					      INNER JOIN WAK_履歴F
					      ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD,A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) WK_MAX
						ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_MAX.企業CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_MAX.店舗CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日=WK_MAX.MAX売上日
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_MAX.伝票時間帯
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_MAX.連番
						INNER JOIN 
						(
						SELECT A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 AS 売上日, A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
			    		, SUM(客数) AS 客数, SUM(伝票ﾏｽﾀ合計金額) AS 伝票ﾏｽﾀ合計金額, SUM(伝票合計金額) AS 伝票合計金額
			    		, SUM(ﾁｹｯﾄ枚数) AS ﾁｹｯﾄ枚数, SUM(ｾｯﾄ数) AS ｾｯﾄ数 
					      FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
							AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
							AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
						GROUP BY A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD, WAK_履歴F.新売上日 , A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						) AS WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF
						ON A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
						AND A_ｻﾝｴﾊﾞｰ売上伝票HF.連番=WK_SUM_A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
					WHERE NOT EXISTS (
							SELECT * FROM A_ｻﾝｴﾊﾞｰ売上伝票HF EXISTS_TBL 
							WHERE EXISTS_TBL.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD 
							AND EXISTS_TBL.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD 
							AND EXISTS_TBL.売上日 = @strcNewYmd
							AND EXISTS_TBL.伝票時間帯 = A_ｻﾝｴﾊﾞｰ売上伝票HF.伝票時間帯
							AND EXISTS_TBL.連番 = A_ｻﾝｴﾊﾞｰ売上伝票HF.連番
						)
			END
		IF @@error <> 0 GOTO Error_Back

		-- １０）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票MF】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし) ※行番号は対象データで振り直し
				INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票MF
					SELECT	A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 売上日,
							A_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票MF.連番, 
							ROW_NUMBER() OVER (
								PARTITION BY A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 
								ORDER BY A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日, 
										A_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票MF.連番, A_ｻﾝｴﾊﾞｰ売上伝票MF.行番号
								) 行番号, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門名称, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰCD, A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ名称, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.数量, A_ｻﾝｴﾊﾞｰ売上伝票MF.増量, A_ｻﾝｴﾊﾞｰ売上伝票MF.内容量, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾏｽﾀ単価, A_ｻﾝｴﾊﾞｰ売上伝票MF.単価, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.原価, A_ｻﾝｴﾊﾞｰ売上伝票MF.金額, @UserID, @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
					INNER JOIN WAK_履歴F
						ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
						AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
						AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId
						AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					WHERE A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		※合算先データの行番号の最大値の続き行番号として登録する
				INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票MF
					SELECT	A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 売上日,
							A_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票MF.連番, 
							ROW_NUMBER() OVER (
								PARTITION BY A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日 
								ORDER BY A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD, WAK_履歴F.新売上日, 
										A_ｻﾝｴﾊﾞｰ売上伝票MF.伝票時間帯, A_ｻﾝｴﾊﾞｰ売上伝票MF.連番, A_ｻﾝｴﾊﾞｰ売上伝票MF.行番号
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
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門CD, A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ部門名称, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰCD, A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾒﾆｭｰ名称, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.数量, A_ｻﾝｴﾊﾞｰ売上伝票MF.増量, A_ｻﾝｴﾊﾞｰ売上伝票MF.内容量, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.ﾏｽﾀ単価, A_ｻﾝｴﾊﾞｰ売上伝票MF.単価, 
							A_ｻﾝｴﾊﾞｰ売上伝票MF.原価, A_ｻﾝｴﾊﾞｰ売上伝票MF.金額, @UserID, @varSysDate
					FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
					INNER JOIN WAK_履歴F
						ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
						AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
						AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
						AND WAK_履歴F.旧売上日 <> @strcNewYmd
						AND WAK_履歴F.新売上日 = @strcNewYmd
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
						AND WAK_履歴F.SESSIONID = @WkSessionId
						AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					WHERE A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = @numcKigyoCd AND A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = @numcTenpoCd

			END
		IF @@error <> 0 GOTO Error_Back

		-- １１）
		-- 【A_日別AG売上F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別AG売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別AG売上F
					SELECT	A_日別AG売上F.企業CD, A_日別AG売上F.店舗CD, A_日別AG売上F.売上日, 
							A_日別AG売上F.客数1, A_日別AG売上F.金額1, A_日別AG売上F.客数2, A_日別AG売上F.金額2, 
							A_日別AG売上F.客数3, A_日別AG売上F.金額3, A_日別AG売上F.客数4, A_日別AG売上F.金額4, 
							A_日別AG売上F.客数5, A_日別AG売上F.金額5, A_日別AG売上F.客数6, A_日別AG売上F.金額6, 
							A_日別AG売上F.客数7, A_日別AG売上F.金額7, A_日別AG売上F.客数8, A_日別AG売上F.金額8, 
							A_日別AG売上F.客数9, A_日別AG売上F.金額9, A_日別AG売上F.客数10, A_日別AG売上F.金額10, 
							A_日別AG売上F.客数11, A_日別AG売上F.金額11, A_日別AG売上F.客数12, A_日別AG売上F.金額12, 
							A_日別AG売上F.客数13, A_日別AG売上F.金額13, A_日別AG売上F.客数14, A_日別AG売上F.金額14, 
							A_日別AG売上F.客数15, A_日別AG売上F.金額15, A_日別AG売上F.客数16, A_日別AG売上F.金額16, 
							A_日別AG売上F.客数17, A_日別AG売上F.金額17, A_日別AG売上F.客数18, A_日別AG売上F.金額18, 
							A_日別AG売上F.客数19, A_日別AG売上F.金額19, A_日別AG売上F.客数20, A_日別AG売上F.金額20, 
							A_日別AG売上F.客数21, A_日別AG売上F.金額21, A_日別AG売上F.客数22, A_日別AG売上F.金額22, 
							A_日別AG売上F.客数23, A_日別AG売上F.金額23, A_日別AG売上F.客数24, A_日別AG売上F.金額24, 
							A_日別AG売上F.客数25, A_日別AG売上F.金額25, A_日別AG売上F.客数26, A_日別AG売上F.金額26, 
							A_日別AG売上F.客数27, A_日別AG売上F.金額27, A_日別AG売上F.客数28, A_日別AG売上F.金額28, 
							A_日別AG売上F.客数29, A_日別AG売上F.金額29, A_日別AG売上F.客数30, A_日別AG売上F.金額30, 
							A_日別AG売上F.客数31, A_日別AG売上F.金額31, A_日別AG売上F.客数32, A_日別AG売上F.金額32, 
							A_日別AG売上F.客数33, A_日別AG売上F.金額33, A_日別AG売上F.客数34, A_日別AG売上F.金額34, 
							A_日別AG売上F.客数35, A_日別AG売上F.金額35, A_日別AG売上F.客数36, A_日別AG売上F.金額36, 
							A_日別AG売上F.客数37, A_日別AG売上F.金額37, A_日別AG売上F.客数38, A_日別AG売上F.金額38, 
							A_日別AG売上F.客数39, A_日別AG売上F.金額39, A_日別AG売上F.客数40, A_日別AG売上F.金額40, 
							A_日別AG売上F.客数41, A_日別AG売上F.金額41, A_日別AG売上F.客数42, A_日別AG売上F.金額42, 
							A_日別AG売上F.客数43, A_日別AG売上F.金額43, A_日別AG売上F.客数44, A_日別AG売上F.金額44, 
							A_日別AG売上F.客数45, A_日別AG売上F.金額45, A_日別AG売上F.客数46, A_日別AG売上F.金額46, 
							A_日別AG売上F.客数47, A_日別AG売上F.金額47, A_日別AG売上F.客数48, A_日別AG売上F.金額48, 
							A_日別AG売上F.客数49, A_日別AG売上F.金額49, A_日別AG売上F.客数50, A_日別AG売上F.金額50, 
							A_日別AG売上F.客数51, A_日別AG売上F.金額51, A_日別AG売上F.客数52, A_日別AG売上F.金額52, 
							A_日別AG売上F.客数53, A_日別AG売上F.金額53, A_日別AG売上F.客数54, A_日別AG売上F.金額54, 
							A_日別AG売上F.客数55, A_日別AG売上F.金額55, A_日別AG売上F.客数56, A_日別AG売上F.金額56, 
							A_日別AG売上F.客数57, A_日別AG売上F.金額57, A_日別AG売上F.客数58, A_日別AG売上F.金額58, 
							A_日別AG売上F.客数59, A_日別AG売上F.金額59, A_日別AG売上F.客数60, A_日別AG売上F.金額60, 
							A_日別AG売上F.客数61, A_日別AG売上F.金額61, A_日別AG売上F.客数62, A_日別AG売上F.金額62, 
							A_日別AG売上F.客数63, A_日別AG売上F.金額63, A_日別AG売上F.客数64, A_日別AG売上F.金額64, 
							A_日別AG売上F.客数65, A_日別AG売上F.金額65, A_日別AG売上F.客数66, A_日別AG売上F.金額66, 
							A_日別AG売上F.客数67, A_日別AG売上F.金額67, A_日別AG売上F.客数68, A_日別AG売上F.金額68, 
							A_日別AG売上F.客数69, A_日別AG売上F.金額69, A_日別AG売上F.客数70, A_日別AG売上F.金額70, 
							A_日別AG売上F.客数71, A_日別AG売上F.金額71, A_日別AG売上F.客数72, A_日別AG売上F.金額72, 
							A_日別AG売上F.客数73, A_日別AG売上F.金額73, A_日別AG売上F.客数74, A_日別AG売上F.金額74, 
							A_日別AG売上F.客数75, A_日別AG売上F.金額75, A_日別AG売上F.客数76, A_日別AG売上F.金額76, 
							A_日別AG売上F.客数77, A_日別AG売上F.金額77, A_日別AG売上F.客数78, A_日別AG売上F.金額78, 
							A_日別AG売上F.客数79, A_日別AG売上F.金額79, A_日別AG売上F.客数80, A_日別AG売上F.金額80, 
							A_日別AG売上F.客数81, A_日別AG売上F.金額81, A_日別AG売上F.客数82, A_日別AG売上F.金額82, 
							A_日別AG売上F.客数83, A_日別AG売上F.金額83, A_日別AG売上F.客数84, A_日別AG売上F.金額84, 
							A_日別AG売上F.客数85, A_日別AG売上F.金額85, A_日別AG売上F.客数86, A_日別AG売上F.金額86, 
							A_日別AG売上F.客数87, A_日別AG売上F.金額87, A_日別AG売上F.客数88, A_日別AG売上F.金額88, 
							A_日別AG売上F.客数89, A_日別AG売上F.金額89, A_日別AG売上F.客数90, A_日別AG売上F.金額90, 
							A_日別AG売上F.客数91, A_日別AG売上F.金額91, A_日別AG売上F.客数92, A_日別AG売上F.金額92, 
							A_日別AG売上F.客数93, A_日別AG売上F.金額93, A_日別AG売上F.客数94, A_日別AG売上F.金額94, 
							A_日別AG売上F.客数95, A_日別AG売上F.金額95, A_日別AG売上F.客数96, A_日別AG売上F.金額96, 
							A_日別AG売上F.客数97, A_日別AG売上F.金額97, A_日別AG売上F.客数98, A_日別AG売上F.金額98, 
							A_日別AG売上F.客数99, A_日別AG売上F.金額99, A_日別AG売上F.客数999, A_日別AG売上F.金額999, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別AG売上F.企業CD, A_日別AG売上F.店舗CD, WAK_履歴F.新売上日 売上日,
								SUM(A_日別AG売上F.客数1) 客数1, SUM(A_日別AG売上F.金額1) 金額1, SUM(A_日別AG売上F.客数2) 客数2, SUM(A_日別AG売上F.金額2) 金額2, 
								SUM(A_日別AG売上F.客数3) 客数3, SUM(A_日別AG売上F.金額3) 金額3, SUM(A_日別AG売上F.客数4) 客数4, SUM(A_日別AG売上F.金額4) 金額4, 
								SUM(A_日別AG売上F.客数5) 客数5, SUM(A_日別AG売上F.金額5) 金額5, SUM(A_日別AG売上F.客数6) 客数6, SUM(A_日別AG売上F.金額6) 金額6, 
								SUM(A_日別AG売上F.客数7) 客数7, SUM(A_日別AG売上F.金額7) 金額7, SUM(A_日別AG売上F.客数8) 客数8, SUM(A_日別AG売上F.金額8) 金額8, 
								SUM(A_日別AG売上F.客数9) 客数9, SUM(A_日別AG売上F.金額9) 金額9, SUM(A_日別AG売上F.客数10) 客数10, SUM(A_日別AG売上F.金額10) 金額10, 
								SUM(A_日別AG売上F.客数11) 客数11, SUM(A_日別AG売上F.金額11) 金額11, SUM(A_日別AG売上F.客数12) 客数12, SUM(A_日別AG売上F.金額12) 金額12, 
								SUM(A_日別AG売上F.客数13) 客数13, SUM(A_日別AG売上F.金額13) 金額13, SUM(A_日別AG売上F.客数14) 客数14, SUM(A_日別AG売上F.金額14) 金額14, 
								SUM(A_日別AG売上F.客数15) 客数15, SUM(A_日別AG売上F.金額15) 金額15, SUM(A_日別AG売上F.客数16) 客数16, SUM(A_日別AG売上F.金額16) 金額16, 
								SUM(A_日別AG売上F.客数17) 客数17, SUM(A_日別AG売上F.金額17) 金額17, SUM(A_日別AG売上F.客数18) 客数18, SUM(A_日別AG売上F.金額18) 金額18, 
								SUM(A_日別AG売上F.客数19) 客数19, SUM(A_日別AG売上F.金額19) 金額19, SUM(A_日別AG売上F.客数20) 客数20, SUM(A_日別AG売上F.金額20) 金額20, 
								SUM(A_日別AG売上F.客数21) 客数21, SUM(A_日別AG売上F.金額21) 金額21, SUM(A_日別AG売上F.客数22) 客数22, SUM(A_日別AG売上F.金額22) 金額22, 
								SUM(A_日別AG売上F.客数23) 客数23, SUM(A_日別AG売上F.金額23) 金額23, SUM(A_日別AG売上F.客数24) 客数24, SUM(A_日別AG売上F.金額24) 金額24, 
								SUM(A_日別AG売上F.客数25) 客数25, SUM(A_日別AG売上F.金額25) 金額25, SUM(A_日別AG売上F.客数26) 客数26, SUM(A_日別AG売上F.金額26) 金額26, 
								SUM(A_日別AG売上F.客数27) 客数27, SUM(A_日別AG売上F.金額27) 金額27, SUM(A_日別AG売上F.客数28) 客数28, SUM(A_日別AG売上F.金額28) 金額28, 
								SUM(A_日別AG売上F.客数29) 客数29, SUM(A_日別AG売上F.金額29) 金額29, SUM(A_日別AG売上F.客数30) 客数30, SUM(A_日別AG売上F.金額30) 金額30, 
								SUM(A_日別AG売上F.客数31) 客数31, SUM(A_日別AG売上F.金額31) 金額31, SUM(A_日別AG売上F.客数32) 客数32, SUM(A_日別AG売上F.金額32) 金額32, 
								SUM(A_日別AG売上F.客数33) 客数33, SUM(A_日別AG売上F.金額33) 金額33, SUM(A_日別AG売上F.客数34) 客数34, SUM(A_日別AG売上F.金額34) 金額34, 
								SUM(A_日別AG売上F.客数35) 客数35, SUM(A_日別AG売上F.金額35) 金額35, SUM(A_日別AG売上F.客数36) 客数36, SUM(A_日別AG売上F.金額36) 金額36, 
								SUM(A_日別AG売上F.客数37) 客数37, SUM(A_日別AG売上F.金額37) 金額37, SUM(A_日別AG売上F.客数38) 客数38, SUM(A_日別AG売上F.金額38) 金額38, 
								SUM(A_日別AG売上F.客数39) 客数39, SUM(A_日別AG売上F.金額39) 金額39, SUM(A_日別AG売上F.客数40) 客数40, SUM(A_日別AG売上F.金額40) 金額40, 
								SUM(A_日別AG売上F.客数41) 客数41, SUM(A_日別AG売上F.金額41) 金額41, SUM(A_日別AG売上F.客数42) 客数42, SUM(A_日別AG売上F.金額42) 金額42, 
								SUM(A_日別AG売上F.客数43) 客数43, SUM(A_日別AG売上F.金額43) 金額43, SUM(A_日別AG売上F.客数44) 客数44, SUM(A_日別AG売上F.金額44) 金額44, 
								SUM(A_日別AG売上F.客数45) 客数45, SUM(A_日別AG売上F.金額45) 金額45, SUM(A_日別AG売上F.客数46) 客数46, SUM(A_日別AG売上F.金額46) 金額46, 
								SUM(A_日別AG売上F.客数47) 客数47, SUM(A_日別AG売上F.金額47) 金額47, SUM(A_日別AG売上F.客数48) 客数48, SUM(A_日別AG売上F.金額48) 金額48, 
								SUM(A_日別AG売上F.客数49) 客数49, SUM(A_日別AG売上F.金額49) 金額49, SUM(A_日別AG売上F.客数50) 客数50, SUM(A_日別AG売上F.金額50) 金額50, 
								SUM(A_日別AG売上F.客数51) 客数51, SUM(A_日別AG売上F.金額51) 金額51, SUM(A_日別AG売上F.客数52) 客数52, SUM(A_日別AG売上F.金額52) 金額52, 
								SUM(A_日別AG売上F.客数53) 客数53, SUM(A_日別AG売上F.金額53) 金額53, SUM(A_日別AG売上F.客数54) 客数54, SUM(A_日別AG売上F.金額54) 金額54, 
								SUM(A_日別AG売上F.客数55) 客数55, SUM(A_日別AG売上F.金額55) 金額55, SUM(A_日別AG売上F.客数56) 客数56, SUM(A_日別AG売上F.金額56) 金額56, 
								SUM(A_日別AG売上F.客数57) 客数57, SUM(A_日別AG売上F.金額57) 金額57, SUM(A_日別AG売上F.客数58) 客数58, SUM(A_日別AG売上F.金額58) 金額58, 
								SUM(A_日別AG売上F.客数59) 客数59, SUM(A_日別AG売上F.金額59) 金額59, SUM(A_日別AG売上F.客数60) 客数60, SUM(A_日別AG売上F.金額60) 金額60, 
								SUM(A_日別AG売上F.客数61) 客数61, SUM(A_日別AG売上F.金額61) 金額61, SUM(A_日別AG売上F.客数62) 客数62, SUM(A_日別AG売上F.金額62) 金額62, 
								SUM(A_日別AG売上F.客数63) 客数63, SUM(A_日別AG売上F.金額63) 金額63, SUM(A_日別AG売上F.客数64) 客数64, SUM(A_日別AG売上F.金額64) 金額64, 
								SUM(A_日別AG売上F.客数65) 客数65, SUM(A_日別AG売上F.金額65) 金額65, SUM(A_日別AG売上F.客数66) 客数66, SUM(A_日別AG売上F.金額66) 金額66, 
								SUM(A_日別AG売上F.客数67) 客数67, SUM(A_日別AG売上F.金額67) 金額67, SUM(A_日別AG売上F.客数68) 客数68, SUM(A_日別AG売上F.金額68) 金額68, 
								SUM(A_日別AG売上F.客数69) 客数69, SUM(A_日別AG売上F.金額69) 金額69, SUM(A_日別AG売上F.客数70) 客数70, SUM(A_日別AG売上F.金額70) 金額70, 
								SUM(A_日別AG売上F.客数71) 客数71, SUM(A_日別AG売上F.金額71) 金額71, SUM(A_日別AG売上F.客数72) 客数72, SUM(A_日別AG売上F.金額72) 金額72, 
								SUM(A_日別AG売上F.客数73) 客数73, SUM(A_日別AG売上F.金額73) 金額73, SUM(A_日別AG売上F.客数74) 客数74, SUM(A_日別AG売上F.金額74) 金額74, 
								SUM(A_日別AG売上F.客数75) 客数75, SUM(A_日別AG売上F.金額75) 金額75, SUM(A_日別AG売上F.客数76) 客数76, SUM(A_日別AG売上F.金額76) 金額76, 
								SUM(A_日別AG売上F.客数77) 客数77, SUM(A_日別AG売上F.金額77) 金額77, SUM(A_日別AG売上F.客数78) 客数78, SUM(A_日別AG売上F.金額78) 金額78, 
								SUM(A_日別AG売上F.客数79) 客数79, SUM(A_日別AG売上F.金額79) 金額79, SUM(A_日別AG売上F.客数80) 客数80, SUM(A_日別AG売上F.金額80) 金額80, 
								SUM(A_日別AG売上F.客数81) 客数81, SUM(A_日別AG売上F.金額81) 金額81, SUM(A_日別AG売上F.客数82) 客数82, SUM(A_日別AG売上F.金額82) 金額82, 
								SUM(A_日別AG売上F.客数83) 客数83, SUM(A_日別AG売上F.金額83) 金額83, SUM(A_日別AG売上F.客数84) 客数84, SUM(A_日別AG売上F.金額84) 金額84, 
								SUM(A_日別AG売上F.客数85) 客数85, SUM(A_日別AG売上F.金額85) 金額85, SUM(A_日別AG売上F.客数86) 客数86, SUM(A_日別AG売上F.金額86) 金額86, 
								SUM(A_日別AG売上F.客数87) 客数87, SUM(A_日別AG売上F.金額87) 金額87, SUM(A_日別AG売上F.客数88) 客数88, SUM(A_日別AG売上F.金額88) 金額88, 
								SUM(A_日別AG売上F.客数89) 客数89, SUM(A_日別AG売上F.金額89) 金額89, SUM(A_日別AG売上F.客数90) 客数90, SUM(A_日別AG売上F.金額90) 金額90, 
								SUM(A_日別AG売上F.客数91) 客数91, SUM(A_日別AG売上F.金額91) 金額91, SUM(A_日別AG売上F.客数92) 客数92, SUM(A_日別AG売上F.金額92) 金額92, 
								SUM(A_日別AG売上F.客数93) 客数93, SUM(A_日別AG売上F.金額93) 金額93, SUM(A_日別AG売上F.客数94) 客数94, SUM(A_日別AG売上F.金額94) 金額94, 
								SUM(A_日別AG売上F.客数95) 客数95, SUM(A_日別AG売上F.金額95) 金額95, SUM(A_日別AG売上F.客数96) 客数96, SUM(A_日別AG売上F.金額96) 金額96, 
								SUM(A_日別AG売上F.客数97) 客数97, SUM(A_日別AG売上F.金額97) 金額97, SUM(A_日別AG売上F.客数98) 客数98, SUM(A_日別AG売上F.金額98) 金額98, 
								SUM(A_日別AG売上F.客数99) 客数99, SUM(A_日別AG売上F.金額99) 金額99, SUM(A_日別AG売上F.客数999) 客数999, SUM(A_日別AG売上F.金額999) 金額999
							FROM A_日別AG売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別AG売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別AG売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別AG売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別AG売上F.企業CD = @numcKigyoCd and A_日別AG売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別AG売上F.企業CD, A_日別AG売上F.店舗CD, WAK_履歴F.新売上日
						) A_日別AG売上F
					WHERE A_日別AG売上F.企業CD = @numcKigyoCd AND A_日別AG売上F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別AG売上F SET 
					A_日別AG売上F.客数1 = A_日別AG売上F.客数1 + A_日別AG売上F_合算元.客数1, A_日別AG売上F.金額1 = A_日別AG売上F.金額1 + A_日別AG売上F_合算元.金額1,
					A_日別AG売上F.客数2 = A_日別AG売上F.客数2 + A_日別AG売上F_合算元.客数2, A_日別AG売上F.金額2 = A_日別AG売上F.金額2 + A_日別AG売上F_合算元.金額2,
					A_日別AG売上F.客数3 = A_日別AG売上F.客数3 + A_日別AG売上F_合算元.客数3, A_日別AG売上F.金額3 = A_日別AG売上F.金額3 + A_日別AG売上F_合算元.金額3,
					A_日別AG売上F.客数4 = A_日別AG売上F.客数4 + A_日別AG売上F_合算元.客数4, A_日別AG売上F.金額4 = A_日別AG売上F.金額4 + A_日別AG売上F_合算元.金額4,
					A_日別AG売上F.客数5 = A_日別AG売上F.客数5 + A_日別AG売上F_合算元.客数5, A_日別AG売上F.金額5 = A_日別AG売上F.金額5 + A_日別AG売上F_合算元.金額5,
					A_日別AG売上F.客数6 = A_日別AG売上F.客数6 + A_日別AG売上F_合算元.客数6, A_日別AG売上F.金額6 = A_日別AG売上F.金額6 + A_日別AG売上F_合算元.金額6,
					A_日別AG売上F.客数7 = A_日別AG売上F.客数7 + A_日別AG売上F_合算元.客数7, A_日別AG売上F.金額7 = A_日別AG売上F.金額7 + A_日別AG売上F_合算元.金額7,
					A_日別AG売上F.客数8 = A_日別AG売上F.客数8 + A_日別AG売上F_合算元.客数8, A_日別AG売上F.金額8 = A_日別AG売上F.金額8 + A_日別AG売上F_合算元.金額8,
					A_日別AG売上F.客数9 = A_日別AG売上F.客数9 + A_日別AG売上F_合算元.客数9, A_日別AG売上F.金額9 = A_日別AG売上F.金額9 + A_日別AG売上F_合算元.金額9,
					A_日別AG売上F.客数10 = A_日別AG売上F.客数10 + A_日別AG売上F_合算元.客数10, A_日別AG売上F.金額10 = A_日別AG売上F.金額10 + A_日別AG売上F_合算元.金額10,
					A_日別AG売上F.客数11 = A_日別AG売上F.客数11 + A_日別AG売上F_合算元.客数11, A_日別AG売上F.金額11 = A_日別AG売上F.金額11 + A_日別AG売上F_合算元.金額11,
					A_日別AG売上F.客数12 = A_日別AG売上F.客数12 + A_日別AG売上F_合算元.客数12, A_日別AG売上F.金額12 = A_日別AG売上F.金額12 + A_日別AG売上F_合算元.金額12,
					A_日別AG売上F.客数13 = A_日別AG売上F.客数13 + A_日別AG売上F_合算元.客数13, A_日別AG売上F.金額13 = A_日別AG売上F.金額13 + A_日別AG売上F_合算元.金額13,
					A_日別AG売上F.客数14 = A_日別AG売上F.客数14 + A_日別AG売上F_合算元.客数14, A_日別AG売上F.金額14 = A_日別AG売上F.金額14 + A_日別AG売上F_合算元.金額14,
					A_日別AG売上F.客数15 = A_日別AG売上F.客数15 + A_日別AG売上F_合算元.客数15, A_日別AG売上F.金額15 = A_日別AG売上F.金額15 + A_日別AG売上F_合算元.金額15,
					A_日別AG売上F.客数16 = A_日別AG売上F.客数16 + A_日別AG売上F_合算元.客数16, A_日別AG売上F.金額16 = A_日別AG売上F.金額16 + A_日別AG売上F_合算元.金額16,
					A_日別AG売上F.客数17 = A_日別AG売上F.客数17 + A_日別AG売上F_合算元.客数17, A_日別AG売上F.金額17 = A_日別AG売上F.金額17 + A_日別AG売上F_合算元.金額17,
					A_日別AG売上F.客数18 = A_日別AG売上F.客数18 + A_日別AG売上F_合算元.客数18, A_日別AG売上F.金額18 = A_日別AG売上F.金額18 + A_日別AG売上F_合算元.金額18,
					A_日別AG売上F.客数19 = A_日別AG売上F.客数19 + A_日別AG売上F_合算元.客数19, A_日別AG売上F.金額19 = A_日別AG売上F.金額19 + A_日別AG売上F_合算元.金額19,
					A_日別AG売上F.客数20 = A_日別AG売上F.客数20 + A_日別AG売上F_合算元.客数20, A_日別AG売上F.金額20 = A_日別AG売上F.金額20 + A_日別AG売上F_合算元.金額20,
					A_日別AG売上F.客数21 = A_日別AG売上F.客数21 + A_日別AG売上F_合算元.客数21, A_日別AG売上F.金額21 = A_日別AG売上F.金額21 + A_日別AG売上F_合算元.金額21,
					A_日別AG売上F.客数22 = A_日別AG売上F.客数22 + A_日別AG売上F_合算元.客数22, A_日別AG売上F.金額22 = A_日別AG売上F.金額22 + A_日別AG売上F_合算元.金額22,
					A_日別AG売上F.客数23 = A_日別AG売上F.客数23 + A_日別AG売上F_合算元.客数23, A_日別AG売上F.金額23 = A_日別AG売上F.金額23 + A_日別AG売上F_合算元.金額23,
					A_日別AG売上F.客数24 = A_日別AG売上F.客数24 + A_日別AG売上F_合算元.客数24, A_日別AG売上F.金額24 = A_日別AG売上F.金額24 + A_日別AG売上F_合算元.金額24,
					A_日別AG売上F.客数25 = A_日別AG売上F.客数25 + A_日別AG売上F_合算元.客数25, A_日別AG売上F.金額25 = A_日別AG売上F.金額25 + A_日別AG売上F_合算元.金額25,
					A_日別AG売上F.客数26 = A_日別AG売上F.客数26 + A_日別AG売上F_合算元.客数26, A_日別AG売上F.金額26 = A_日別AG売上F.金額26 + A_日別AG売上F_合算元.金額26,
					A_日別AG売上F.客数27 = A_日別AG売上F.客数27 + A_日別AG売上F_合算元.客数27, A_日別AG売上F.金額27 = A_日別AG売上F.金額27 + A_日別AG売上F_合算元.金額27,
					A_日別AG売上F.客数28 = A_日別AG売上F.客数28 + A_日別AG売上F_合算元.客数28, A_日別AG売上F.金額28 = A_日別AG売上F.金額28 + A_日別AG売上F_合算元.金額28,
					A_日別AG売上F.客数29 = A_日別AG売上F.客数29 + A_日別AG売上F_合算元.客数29, A_日別AG売上F.金額29 = A_日別AG売上F.金額29 + A_日別AG売上F_合算元.金額29,
					A_日別AG売上F.客数30 = A_日別AG売上F.客数30 + A_日別AG売上F_合算元.客数30, A_日別AG売上F.金額30 = A_日別AG売上F.金額30 + A_日別AG売上F_合算元.金額30,
					A_日別AG売上F.客数31 = A_日別AG売上F.客数31 + A_日別AG売上F_合算元.客数31, A_日別AG売上F.金額31 = A_日別AG売上F.金額31 + A_日別AG売上F_合算元.金額31,
					A_日別AG売上F.客数32 = A_日別AG売上F.客数32 + A_日別AG売上F_合算元.客数32, A_日別AG売上F.金額32 = A_日別AG売上F.金額32 + A_日別AG売上F_合算元.金額32,
					A_日別AG売上F.客数33 = A_日別AG売上F.客数33 + A_日別AG売上F_合算元.客数33, A_日別AG売上F.金額33 = A_日別AG売上F.金額33 + A_日別AG売上F_合算元.金額33,
					A_日別AG売上F.客数34 = A_日別AG売上F.客数34 + A_日別AG売上F_合算元.客数34, A_日別AG売上F.金額34 = A_日別AG売上F.金額34 + A_日別AG売上F_合算元.金額34,
					A_日別AG売上F.客数35 = A_日別AG売上F.客数35 + A_日別AG売上F_合算元.客数35, A_日別AG売上F.金額35 = A_日別AG売上F.金額35 + A_日別AG売上F_合算元.金額35,
					A_日別AG売上F.客数36 = A_日別AG売上F.客数36 + A_日別AG売上F_合算元.客数36, A_日別AG売上F.金額36 = A_日別AG売上F.金額36 + A_日別AG売上F_合算元.金額36,
					A_日別AG売上F.客数37 = A_日別AG売上F.客数37 + A_日別AG売上F_合算元.客数37, A_日別AG売上F.金額37 = A_日別AG売上F.金額37 + A_日別AG売上F_合算元.金額37,
					A_日別AG売上F.客数38 = A_日別AG売上F.客数38 + A_日別AG売上F_合算元.客数38, A_日別AG売上F.金額38 = A_日別AG売上F.金額38 + A_日別AG売上F_合算元.金額38,
					A_日別AG売上F.客数39 = A_日別AG売上F.客数39 + A_日別AG売上F_合算元.客数39, A_日別AG売上F.金額39 = A_日別AG売上F.金額39 + A_日別AG売上F_合算元.金額39,
					A_日別AG売上F.客数40 = A_日別AG売上F.客数40 + A_日別AG売上F_合算元.客数40, A_日別AG売上F.金額40 = A_日別AG売上F.金額40 + A_日別AG売上F_合算元.金額40,
					A_日別AG売上F.客数41 = A_日別AG売上F.客数41 + A_日別AG売上F_合算元.客数41, A_日別AG売上F.金額41 = A_日別AG売上F.金額41 + A_日別AG売上F_合算元.金額41,
					A_日別AG売上F.客数42 = A_日別AG売上F.客数42 + A_日別AG売上F_合算元.客数42, A_日別AG売上F.金額42 = A_日別AG売上F.金額42 + A_日別AG売上F_合算元.金額42,
					A_日別AG売上F.客数43 = A_日別AG売上F.客数43 + A_日別AG売上F_合算元.客数43, A_日別AG売上F.金額43 = A_日別AG売上F.金額43 + A_日別AG売上F_合算元.金額43,
					A_日別AG売上F.客数44 = A_日別AG売上F.客数44 + A_日別AG売上F_合算元.客数44, A_日別AG売上F.金額44 = A_日別AG売上F.金額44 + A_日別AG売上F_合算元.金額44,
					A_日別AG売上F.客数45 = A_日別AG売上F.客数45 + A_日別AG売上F_合算元.客数45, A_日別AG売上F.金額45 = A_日別AG売上F.金額45 + A_日別AG売上F_合算元.金額45,
					A_日別AG売上F.客数46 = A_日別AG売上F.客数46 + A_日別AG売上F_合算元.客数46, A_日別AG売上F.金額46 = A_日別AG売上F.金額46 + A_日別AG売上F_合算元.金額46,
					A_日別AG売上F.客数47 = A_日別AG売上F.客数47 + A_日別AG売上F_合算元.客数47, A_日別AG売上F.金額47 = A_日別AG売上F.金額47 + A_日別AG売上F_合算元.金額47,
					A_日別AG売上F.客数48 = A_日別AG売上F.客数48 + A_日別AG売上F_合算元.客数48, A_日別AG売上F.金額48 = A_日別AG売上F.金額48 + A_日別AG売上F_合算元.金額48,
					A_日別AG売上F.客数49 = A_日別AG売上F.客数49 + A_日別AG売上F_合算元.客数49, A_日別AG売上F.金額49 = A_日別AG売上F.金額49 + A_日別AG売上F_合算元.金額49,
					A_日別AG売上F.客数50 = A_日別AG売上F.客数50 + A_日別AG売上F_合算元.客数50, A_日別AG売上F.金額50 = A_日別AG売上F.金額50 + A_日別AG売上F_合算元.金額50,
					A_日別AG売上F.客数51 = A_日別AG売上F.客数51 + A_日別AG売上F_合算元.客数51, A_日別AG売上F.金額51 = A_日別AG売上F.金額51 + A_日別AG売上F_合算元.金額51,
					A_日別AG売上F.客数52 = A_日別AG売上F.客数52 + A_日別AG売上F_合算元.客数52, A_日別AG売上F.金額52 = A_日別AG売上F.金額52 + A_日別AG売上F_合算元.金額52,
					A_日別AG売上F.客数53 = A_日別AG売上F.客数53 + A_日別AG売上F_合算元.客数53, A_日別AG売上F.金額53 = A_日別AG売上F.金額53 + A_日別AG売上F_合算元.金額53,
					A_日別AG売上F.客数54 = A_日別AG売上F.客数54 + A_日別AG売上F_合算元.客数54, A_日別AG売上F.金額54 = A_日別AG売上F.金額54 + A_日別AG売上F_合算元.金額54,
					A_日別AG売上F.客数55 = A_日別AG売上F.客数55 + A_日別AG売上F_合算元.客数55, A_日別AG売上F.金額55 = A_日別AG売上F.金額55 + A_日別AG売上F_合算元.金額55,
					A_日別AG売上F.客数56 = A_日別AG売上F.客数56 + A_日別AG売上F_合算元.客数56, A_日別AG売上F.金額56 = A_日別AG売上F.金額56 + A_日別AG売上F_合算元.金額56,
					A_日別AG売上F.客数57 = A_日別AG売上F.客数57 + A_日別AG売上F_合算元.客数57, A_日別AG売上F.金額57 = A_日別AG売上F.金額57 + A_日別AG売上F_合算元.金額57,
					A_日別AG売上F.客数58 = A_日別AG売上F.客数58 + A_日別AG売上F_合算元.客数58, A_日別AG売上F.金額58 = A_日別AG売上F.金額58 + A_日別AG売上F_合算元.金額58,
					A_日別AG売上F.客数59 = A_日別AG売上F.客数59 + A_日別AG売上F_合算元.客数59, A_日別AG売上F.金額59 = A_日別AG売上F.金額59 + A_日別AG売上F_合算元.金額59,
					A_日別AG売上F.客数60 = A_日別AG売上F.客数60 + A_日別AG売上F_合算元.客数60, A_日別AG売上F.金額60 = A_日別AG売上F.金額60 + A_日別AG売上F_合算元.金額60,
					A_日別AG売上F.客数61 = A_日別AG売上F.客数61 + A_日別AG売上F_合算元.客数61, A_日別AG売上F.金額61 = A_日別AG売上F.金額61 + A_日別AG売上F_合算元.金額61,
					A_日別AG売上F.客数62 = A_日別AG売上F.客数62 + A_日別AG売上F_合算元.客数62, A_日別AG売上F.金額62 = A_日別AG売上F.金額62 + A_日別AG売上F_合算元.金額62,
					A_日別AG売上F.客数63 = A_日別AG売上F.客数63 + A_日別AG売上F_合算元.客数63, A_日別AG売上F.金額63 = A_日別AG売上F.金額63 + A_日別AG売上F_合算元.金額63,
					A_日別AG売上F.客数64 = A_日別AG売上F.客数64 + A_日別AG売上F_合算元.客数64, A_日別AG売上F.金額64 = A_日別AG売上F.金額64 + A_日別AG売上F_合算元.金額64,
					A_日別AG売上F.客数65 = A_日別AG売上F.客数65 + A_日別AG売上F_合算元.客数65, A_日別AG売上F.金額65 = A_日別AG売上F.金額65 + A_日別AG売上F_合算元.金額65,
					A_日別AG売上F.客数66 = A_日別AG売上F.客数66 + A_日別AG売上F_合算元.客数66, A_日別AG売上F.金額66 = A_日別AG売上F.金額66 + A_日別AG売上F_合算元.金額66,
					A_日別AG売上F.客数67 = A_日別AG売上F.客数67 + A_日別AG売上F_合算元.客数67, A_日別AG売上F.金額67 = A_日別AG売上F.金額67 + A_日別AG売上F_合算元.金額67,
					A_日別AG売上F.客数68 = A_日別AG売上F.客数68 + A_日別AG売上F_合算元.客数68, A_日別AG売上F.金額68 = A_日別AG売上F.金額68 + A_日別AG売上F_合算元.金額68,
					A_日別AG売上F.客数69 = A_日別AG売上F.客数69 + A_日別AG売上F_合算元.客数69, A_日別AG売上F.金額69 = A_日別AG売上F.金額69 + A_日別AG売上F_合算元.金額69,
					A_日別AG売上F.客数70 = A_日別AG売上F.客数70 + A_日別AG売上F_合算元.客数70, A_日別AG売上F.金額70 = A_日別AG売上F.金額70 + A_日別AG売上F_合算元.金額70,
					A_日別AG売上F.客数71 = A_日別AG売上F.客数71 + A_日別AG売上F_合算元.客数71, A_日別AG売上F.金額71 = A_日別AG売上F.金額71 + A_日別AG売上F_合算元.金額71,
					A_日別AG売上F.客数72 = A_日別AG売上F.客数72 + A_日別AG売上F_合算元.客数72, A_日別AG売上F.金額72 = A_日別AG売上F.金額72 + A_日別AG売上F_合算元.金額72,
					A_日別AG売上F.客数73 = A_日別AG売上F.客数73 + A_日別AG売上F_合算元.客数73, A_日別AG売上F.金額73 = A_日別AG売上F.金額73 + A_日別AG売上F_合算元.金額73,
					A_日別AG売上F.客数74 = A_日別AG売上F.客数74 + A_日別AG売上F_合算元.客数74, A_日別AG売上F.金額74 = A_日別AG売上F.金額74 + A_日別AG売上F_合算元.金額74,
					A_日別AG売上F.客数75 = A_日別AG売上F.客数75 + A_日別AG売上F_合算元.客数75, A_日別AG売上F.金額75 = A_日別AG売上F.金額75 + A_日別AG売上F_合算元.金額75,
					A_日別AG売上F.客数76 = A_日別AG売上F.客数76 + A_日別AG売上F_合算元.客数76, A_日別AG売上F.金額76 = A_日別AG売上F.金額76 + A_日別AG売上F_合算元.金額76,
					A_日別AG売上F.客数77 = A_日別AG売上F.客数77 + A_日別AG売上F_合算元.客数77, A_日別AG売上F.金額77 = A_日別AG売上F.金額77 + A_日別AG売上F_合算元.金額77,
					A_日別AG売上F.客数78 = A_日別AG売上F.客数78 + A_日別AG売上F_合算元.客数78, A_日別AG売上F.金額78 = A_日別AG売上F.金額78 + A_日別AG売上F_合算元.金額78,
					A_日別AG売上F.客数79 = A_日別AG売上F.客数79 + A_日別AG売上F_合算元.客数79, A_日別AG売上F.金額79 = A_日別AG売上F.金額79 + A_日別AG売上F_合算元.金額79,
					A_日別AG売上F.客数80 = A_日別AG売上F.客数80 + A_日別AG売上F_合算元.客数80, A_日別AG売上F.金額80 = A_日別AG売上F.金額80 + A_日別AG売上F_合算元.金額80,
					A_日別AG売上F.客数81 = A_日別AG売上F.客数81 + A_日別AG売上F_合算元.客数81, A_日別AG売上F.金額81 = A_日別AG売上F.金額81 + A_日別AG売上F_合算元.金額81,
					A_日別AG売上F.客数82 = A_日別AG売上F.客数82 + A_日別AG売上F_合算元.客数82, A_日別AG売上F.金額82 = A_日別AG売上F.金額82 + A_日別AG売上F_合算元.金額82,
					A_日別AG売上F.客数83 = A_日別AG売上F.客数83 + A_日別AG売上F_合算元.客数83, A_日別AG売上F.金額83 = A_日別AG売上F.金額83 + A_日別AG売上F_合算元.金額83,
					A_日別AG売上F.客数84 = A_日別AG売上F.客数84 + A_日別AG売上F_合算元.客数84, A_日別AG売上F.金額84 = A_日別AG売上F.金額84 + A_日別AG売上F_合算元.金額84,
					A_日別AG売上F.客数85 = A_日別AG売上F.客数85 + A_日別AG売上F_合算元.客数85, A_日別AG売上F.金額85 = A_日別AG売上F.金額85 + A_日別AG売上F_合算元.金額85,
					A_日別AG売上F.客数86 = A_日別AG売上F.客数86 + A_日別AG売上F_合算元.客数86, A_日別AG売上F.金額86 = A_日別AG売上F.金額86 + A_日別AG売上F_合算元.金額86,
					A_日別AG売上F.客数87 = A_日別AG売上F.客数87 + A_日別AG売上F_合算元.客数87, A_日別AG売上F.金額87 = A_日別AG売上F.金額87 + A_日別AG売上F_合算元.金額87,
					A_日別AG売上F.客数88 = A_日別AG売上F.客数88 + A_日別AG売上F_合算元.客数88, A_日別AG売上F.金額88 = A_日別AG売上F.金額88 + A_日別AG売上F_合算元.金額88,
					A_日別AG売上F.客数89 = A_日別AG売上F.客数89 + A_日別AG売上F_合算元.客数89, A_日別AG売上F.金額89 = A_日別AG売上F.金額89 + A_日別AG売上F_合算元.金額89,
					A_日別AG売上F.客数90 = A_日別AG売上F.客数90 + A_日別AG売上F_合算元.客数90, A_日別AG売上F.金額90 = A_日別AG売上F.金額90 + A_日別AG売上F_合算元.金額90,
					A_日別AG売上F.客数91 = A_日別AG売上F.客数91 + A_日別AG売上F_合算元.客数91, A_日別AG売上F.金額91 = A_日別AG売上F.金額91 + A_日別AG売上F_合算元.金額91,
					A_日別AG売上F.客数92 = A_日別AG売上F.客数92 + A_日別AG売上F_合算元.客数92, A_日別AG売上F.金額92 = A_日別AG売上F.金額92 + A_日別AG売上F_合算元.金額92,
					A_日別AG売上F.客数93 = A_日別AG売上F.客数93 + A_日別AG売上F_合算元.客数93, A_日別AG売上F.金額93 = A_日別AG売上F.金額93 + A_日別AG売上F_合算元.金額93,
					A_日別AG売上F.客数94 = A_日別AG売上F.客数94 + A_日別AG売上F_合算元.客数94, A_日別AG売上F.金額94 = A_日別AG売上F.金額94 + A_日別AG売上F_合算元.金額94,
					A_日別AG売上F.客数95 = A_日別AG売上F.客数95 + A_日別AG売上F_合算元.客数95, A_日別AG売上F.金額95 = A_日別AG売上F.金額95 + A_日別AG売上F_合算元.金額95,
					A_日別AG売上F.客数96 = A_日別AG売上F.客数96 + A_日別AG売上F_合算元.客数96, A_日別AG売上F.金額96 = A_日別AG売上F.金額96 + A_日別AG売上F_合算元.金額96,
					A_日別AG売上F.客数97 = A_日別AG売上F.客数97 + A_日別AG売上F_合算元.客数97, A_日別AG売上F.金額97 = A_日別AG売上F.金額97 + A_日別AG売上F_合算元.金額97,
					A_日別AG売上F.客数98 = A_日別AG売上F.客数98 + A_日別AG売上F_合算元.客数98, A_日別AG売上F.金額98 = A_日別AG売上F.金額98 + A_日別AG売上F_合算元.金額98,
					A_日別AG売上F.客数99 = A_日別AG売上F.客数99 + A_日別AG売上F_合算元.客数99, A_日別AG売上F.金額99 = A_日別AG売上F.金額99 + A_日別AG売上F_合算元.金額99,
					A_日別AG売上F.客数999 = A_日別AG売上F.客数999 + A_日別AG売上F_合算元.客数999, A_日別AG売上F.金額999 = A_日別AG売上F.金額999 + A_日別AG売上F_合算元.金額999,
					A_日別AG売上F.ﾕｰｻﾞID = @UserID,
					A_日別AG売上F.更新日付 = @varSysDate
				FROM A_日別AG売上F
				INNER JOIN (
							SELECT	A_日別AG売上F.企業CD, A_日別AG売上F.店舗CD, WAK_履歴F.新売上日 売上日,
								SUM(A_日別AG売上F.客数1) 客数1, SUM(A_日別AG売上F.金額1) 金額1, SUM(A_日別AG売上F.客数2) 客数2, SUM(A_日別AG売上F.金額2) 金額2, 
								SUM(A_日別AG売上F.客数3) 客数3, SUM(A_日別AG売上F.金額3) 金額3, SUM(A_日別AG売上F.客数4) 客数4, SUM(A_日別AG売上F.金額4) 金額4, 
								SUM(A_日別AG売上F.客数5) 客数5, SUM(A_日別AG売上F.金額5) 金額5, SUM(A_日別AG売上F.客数6) 客数6, SUM(A_日別AG売上F.金額6) 金額6, 
								SUM(A_日別AG売上F.客数7) 客数7, SUM(A_日別AG売上F.金額7) 金額7, SUM(A_日別AG売上F.客数8) 客数8, SUM(A_日別AG売上F.金額8) 金額8, 
								SUM(A_日別AG売上F.客数9) 客数9, SUM(A_日別AG売上F.金額9) 金額9, SUM(A_日別AG売上F.客数10) 客数10, SUM(A_日別AG売上F.金額10) 金額10, 
								SUM(A_日別AG売上F.客数11) 客数11, SUM(A_日別AG売上F.金額11) 金額11, SUM(A_日別AG売上F.客数12) 客数12, SUM(A_日別AG売上F.金額12) 金額12, 
								SUM(A_日別AG売上F.客数13) 客数13, SUM(A_日別AG売上F.金額13) 金額13, SUM(A_日別AG売上F.客数14) 客数14, SUM(A_日別AG売上F.金額14) 金額14, 
								SUM(A_日別AG売上F.客数15) 客数15, SUM(A_日別AG売上F.金額15) 金額15, SUM(A_日別AG売上F.客数16) 客数16, SUM(A_日別AG売上F.金額16) 金額16, 
								SUM(A_日別AG売上F.客数17) 客数17, SUM(A_日別AG売上F.金額17) 金額17, SUM(A_日別AG売上F.客数18) 客数18, SUM(A_日別AG売上F.金額18) 金額18, 
								SUM(A_日別AG売上F.客数19) 客数19, SUM(A_日別AG売上F.金額19) 金額19, SUM(A_日別AG売上F.客数20) 客数20, SUM(A_日別AG売上F.金額20) 金額20, 
								SUM(A_日別AG売上F.客数21) 客数21, SUM(A_日別AG売上F.金額21) 金額21, SUM(A_日別AG売上F.客数22) 客数22, SUM(A_日別AG売上F.金額22) 金額22, 
								SUM(A_日別AG売上F.客数23) 客数23, SUM(A_日別AG売上F.金額23) 金額23, SUM(A_日別AG売上F.客数24) 客数24, SUM(A_日別AG売上F.金額24) 金額24, 
								SUM(A_日別AG売上F.客数25) 客数25, SUM(A_日別AG売上F.金額25) 金額25, SUM(A_日別AG売上F.客数26) 客数26, SUM(A_日別AG売上F.金額26) 金額26, 
								SUM(A_日別AG売上F.客数27) 客数27, SUM(A_日別AG売上F.金額27) 金額27, SUM(A_日別AG売上F.客数28) 客数28, SUM(A_日別AG売上F.金額28) 金額28, 
								SUM(A_日別AG売上F.客数29) 客数29, SUM(A_日別AG売上F.金額29) 金額29, SUM(A_日別AG売上F.客数30) 客数30, SUM(A_日別AG売上F.金額30) 金額30, 
								SUM(A_日別AG売上F.客数31) 客数31, SUM(A_日別AG売上F.金額31) 金額31, SUM(A_日別AG売上F.客数32) 客数32, SUM(A_日別AG売上F.金額32) 金額32, 
								SUM(A_日別AG売上F.客数33) 客数33, SUM(A_日別AG売上F.金額33) 金額33, SUM(A_日別AG売上F.客数34) 客数34, SUM(A_日別AG売上F.金額34) 金額34, 
								SUM(A_日別AG売上F.客数35) 客数35, SUM(A_日別AG売上F.金額35) 金額35, SUM(A_日別AG売上F.客数36) 客数36, SUM(A_日別AG売上F.金額36) 金額36, 
								SUM(A_日別AG売上F.客数37) 客数37, SUM(A_日別AG売上F.金額37) 金額37, SUM(A_日別AG売上F.客数38) 客数38, SUM(A_日別AG売上F.金額38) 金額38, 
								SUM(A_日別AG売上F.客数39) 客数39, SUM(A_日別AG売上F.金額39) 金額39, SUM(A_日別AG売上F.客数40) 客数40, SUM(A_日別AG売上F.金額40) 金額40, 
								SUM(A_日別AG売上F.客数41) 客数41, SUM(A_日別AG売上F.金額41) 金額41, SUM(A_日別AG売上F.客数42) 客数42, SUM(A_日別AG売上F.金額42) 金額42, 
								SUM(A_日別AG売上F.客数43) 客数43, SUM(A_日別AG売上F.金額43) 金額43, SUM(A_日別AG売上F.客数44) 客数44, SUM(A_日別AG売上F.金額44) 金額44, 
								SUM(A_日別AG売上F.客数45) 客数45, SUM(A_日別AG売上F.金額45) 金額45, SUM(A_日別AG売上F.客数46) 客数46, SUM(A_日別AG売上F.金額46) 金額46, 
								SUM(A_日別AG売上F.客数47) 客数47, SUM(A_日別AG売上F.金額47) 金額47, SUM(A_日別AG売上F.客数48) 客数48, SUM(A_日別AG売上F.金額48) 金額48, 
								SUM(A_日別AG売上F.客数49) 客数49, SUM(A_日別AG売上F.金額49) 金額49, SUM(A_日別AG売上F.客数50) 客数50, SUM(A_日別AG売上F.金額50) 金額50, 
								SUM(A_日別AG売上F.客数51) 客数51, SUM(A_日別AG売上F.金額51) 金額51, SUM(A_日別AG売上F.客数52) 客数52, SUM(A_日別AG売上F.金額52) 金額52, 
								SUM(A_日別AG売上F.客数53) 客数53, SUM(A_日別AG売上F.金額53) 金額53, SUM(A_日別AG売上F.客数54) 客数54, SUM(A_日別AG売上F.金額54) 金額54, 
								SUM(A_日別AG売上F.客数55) 客数55, SUM(A_日別AG売上F.金額55) 金額55, SUM(A_日別AG売上F.客数56) 客数56, SUM(A_日別AG売上F.金額56) 金額56, 
								SUM(A_日別AG売上F.客数57) 客数57, SUM(A_日別AG売上F.金額57) 金額57, SUM(A_日別AG売上F.客数58) 客数58, SUM(A_日別AG売上F.金額58) 金額58, 
								SUM(A_日別AG売上F.客数59) 客数59, SUM(A_日別AG売上F.金額59) 金額59, SUM(A_日別AG売上F.客数60) 客数60, SUM(A_日別AG売上F.金額60) 金額60, 
								SUM(A_日別AG売上F.客数61) 客数61, SUM(A_日別AG売上F.金額61) 金額61, SUM(A_日別AG売上F.客数62) 客数62, SUM(A_日別AG売上F.金額62) 金額62, 
								SUM(A_日別AG売上F.客数63) 客数63, SUM(A_日別AG売上F.金額63) 金額63, SUM(A_日別AG売上F.客数64) 客数64, SUM(A_日別AG売上F.金額64) 金額64, 
								SUM(A_日別AG売上F.客数65) 客数65, SUM(A_日別AG売上F.金額65) 金額65, SUM(A_日別AG売上F.客数66) 客数66, SUM(A_日別AG売上F.金額66) 金額66, 
								SUM(A_日別AG売上F.客数67) 客数67, SUM(A_日別AG売上F.金額67) 金額67, SUM(A_日別AG売上F.客数68) 客数68, SUM(A_日別AG売上F.金額68) 金額68, 
								SUM(A_日別AG売上F.客数69) 客数69, SUM(A_日別AG売上F.金額69) 金額69, SUM(A_日別AG売上F.客数70) 客数70, SUM(A_日別AG売上F.金額70) 金額70, 
								SUM(A_日別AG売上F.客数71) 客数71, SUM(A_日別AG売上F.金額71) 金額71, SUM(A_日別AG売上F.客数72) 客数72, SUM(A_日別AG売上F.金額72) 金額72, 
								SUM(A_日別AG売上F.客数73) 客数73, SUM(A_日別AG売上F.金額73) 金額73, SUM(A_日別AG売上F.客数74) 客数74, SUM(A_日別AG売上F.金額74) 金額74, 
								SUM(A_日別AG売上F.客数75) 客数75, SUM(A_日別AG売上F.金額75) 金額75, SUM(A_日別AG売上F.客数76) 客数76, SUM(A_日別AG売上F.金額76) 金額76, 
								SUM(A_日別AG売上F.客数77) 客数77, SUM(A_日別AG売上F.金額77) 金額77, SUM(A_日別AG売上F.客数78) 客数78, SUM(A_日別AG売上F.金額78) 金額78, 
								SUM(A_日別AG売上F.客数79) 客数79, SUM(A_日別AG売上F.金額79) 金額79, SUM(A_日別AG売上F.客数80) 客数80, SUM(A_日別AG売上F.金額80) 金額80, 
								SUM(A_日別AG売上F.客数81) 客数81, SUM(A_日別AG売上F.金額81) 金額81, SUM(A_日別AG売上F.客数82) 客数82, SUM(A_日別AG売上F.金額82) 金額82, 
								SUM(A_日別AG売上F.客数83) 客数83, SUM(A_日別AG売上F.金額83) 金額83, SUM(A_日別AG売上F.客数84) 客数84, SUM(A_日別AG売上F.金額84) 金額84, 
								SUM(A_日別AG売上F.客数85) 客数85, SUM(A_日別AG売上F.金額85) 金額85, SUM(A_日別AG売上F.客数86) 客数86, SUM(A_日別AG売上F.金額86) 金額86, 
								SUM(A_日別AG売上F.客数87) 客数87, SUM(A_日別AG売上F.金額87) 金額87, SUM(A_日別AG売上F.客数88) 客数88, SUM(A_日別AG売上F.金額88) 金額88, 
								SUM(A_日別AG売上F.客数89) 客数89, SUM(A_日別AG売上F.金額89) 金額89, SUM(A_日別AG売上F.客数90) 客数90, SUM(A_日別AG売上F.金額90) 金額90, 
								SUM(A_日別AG売上F.客数91) 客数91, SUM(A_日別AG売上F.金額91) 金額91, SUM(A_日別AG売上F.客数92) 客数92, SUM(A_日別AG売上F.金額92) 金額92, 
								SUM(A_日別AG売上F.客数93) 客数93, SUM(A_日別AG売上F.金額93) 金額93, SUM(A_日別AG売上F.客数94) 客数94, SUM(A_日別AG売上F.金額94) 金額94, 
								SUM(A_日別AG売上F.客数95) 客数95, SUM(A_日別AG売上F.金額95) 金額95, SUM(A_日別AG売上F.客数96) 客数96, SUM(A_日別AG売上F.金額96) 金額96, 
								SUM(A_日別AG売上F.客数97) 客数97, SUM(A_日別AG売上F.金額97) 金額97, SUM(A_日別AG売上F.客数98) 客数98, SUM(A_日別AG売上F.金額98) 金額98, 
								SUM(A_日別AG売上F.客数99) 客数99, SUM(A_日別AG売上F.金額99) 金額99, SUM(A_日別AG売上F.客数999) 客数999, SUM(A_日別AG売上F.金額999) 金額999
							FROM A_日別AG売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別AG売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別AG売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別AG売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別AG売上F.企業CD = @numcKigyoCd and A_日別AG売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別AG売上F.企業CD, A_日別AG売上F.店舗CD, WAK_履歴F.新売上日
						) A_日別AG売上F_合算元
					ON A_日別AG売上F.企業CD = A_日別AG売上F_合算元.企業CD 
					AND A_日別AG売上F.店舗CD = A_日別AG売上F_合算元.店舗CD
					AND A_日別AG売上F.売上日 = A_日別AG売上F_合算元.売上日
				WHERE A_日別AG売上F.企業CD = @numcKigyoCd AND A_日別AG売上F.店舗CD = @numcTenpoCd

			END
		IF @@error <> 0 GOTO Error_Back

		-- １２）
		-- 【A_日別時間別客層F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別時間別客層F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別時間別客層F
					SELECT	A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, A_日別時間別客層F.売上日, 
							A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, 
							A_日別時間別客層F.組数, A_日別時間別客層F.客数, A_日別時間別客層F.金額, 
							A_日別時間別客層F.男性人数, A_日別時間別客層F.女性人数, A_日別時間別客層F.子供人数, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, 
									SUM(A_日別時間別客層F.組数) 組数, SUM(A_日別時間別客層F.客数) 客数, SUM(A_日別時間別客層F.金額) 金額, 
									SUM(A_日別時間別客層F.男性人数) 男性人数, SUM(A_日別時間別客層F.女性人数) 女性人数, SUM(A_日別時間別客層F.子供人数) 子供人数 
							FROM A_日別時間別客層F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別客層F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別客層F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別客層F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別時間別客層F.企業CD = @numcKigyoCd and A_日別時間別客層F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, WAK_履歴F.新売上日
						) A_日別時間別客層F
					WHERE A_日別時間別客層F.企業CD = @numcKigyoCd AND A_日別時間別客層F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別時間別客層F SET 
					A_日別時間別客層F.組数 = A_日別時間別客層F.組数 + A_日別時間別客層F_合算元.組数,
					A_日別時間別客層F.客数 = A_日別時間別客層F.客数 + A_日別時間別客層F_合算元.客数,
					A_日別時間別客層F.金額 = A_日別時間別客層F.金額 + A_日別時間別客層F_合算元.金額,
					A_日別時間別客層F.男性人数 = A_日別時間別客層F.男性人数 + A_日別時間別客層F_合算元.男性人数,
					A_日別時間別客層F.女性人数 = A_日別時間別客層F.女性人数 + A_日別時間別客層F_合算元.女性人数,
					A_日別時間別客層F.子供人数 = A_日別時間別客層F.子供人数 + A_日別時間別客層F_合算元.子供人数,
					A_日別時間別客層F.ﾕｰｻﾞID = @UserID,
					A_日別時間別客層F.更新日付 = @varSysDate
				FROM A_日別時間別客層F
				INNER JOIN (
							SELECT	A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, 
									SUM(A_日別時間別客層F.組数) 組数, SUM(A_日別時間別客層F.客数) 客数, SUM(A_日別時間別客層F.金額) 金額, 
									SUM(A_日別時間別客層F.男性人数) 男性人数, SUM(A_日別時間別客層F.女性人数) 女性人数, SUM(A_日別時間別客層F.子供人数) 子供人数 
							FROM A_日別時間別客層F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別客層F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別客層F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別客層F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別時間別客層F.企業CD = @numcKigyoCd and A_日別時間別客層F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, WAK_履歴F.新売上日
						) A_日別時間別客層F_合算元
					ON A_日別時間別客層F.企業CD = A_日別時間別客層F_合算元.企業CD 
					AND A_日別時間別客層F.店舗CD = A_日別時間別客層F_合算元.店舗CD
					AND A_日別時間別客層F.売上日 = A_日別時間別客層F_合算元.売上日
					AND A_日別時間別客層F.時間帯区分 = A_日別時間別客層F_合算元.時間帯区分
					AND A_日別時間別客層F.客層CD = A_日別時間別客層F_合算元.客層CD
				WHERE A_日別時間別客層F.企業CD = @numcKigyoCd AND A_日別時間別客層F.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別時間別客層F
					SELECT	A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, A_日別時間別客層F.売上日, 
							A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, 
							A_日別時間別客層F.組数, A_日別時間別客層F.客数, A_日別時間別客層F.金額, 
							A_日別時間別客層F.男性人数, A_日別時間別客層F.女性人数, A_日別時間別客層F.子供人数, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, 
									SUM(A_日別時間別客層F.組数) 組数, SUM(A_日別時間別客層F.客数) 客数, SUM(A_日別時間別客層F.金額) 金額, 
									SUM(A_日別時間別客層F.男性人数) 男性人数, SUM(A_日別時間別客層F.女性人数) 女性人数, SUM(A_日別時間別客層F.子供人数) 子供人数 
							FROM A_日別時間別客層F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別客層F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別客層F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別客層F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別時間別客層F.企業CD = @numcKigyoCd and A_日別時間別客層F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間別客層F.企業CD, A_日別時間別客層F.店舗CD, A_日別時間別客層F.時間帯区分, A_日別時間別客層F.客層CD, WAK_履歴F.新売上日
						) A_日別時間別客層F
					WHERE A_日別時間別客層F.企業CD = @numcKigyoCd AND A_日別時間別客層F.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_日別時間別客層F A_日別時間別客層F_合算先 
							WHERE A_日別時間別客層F_合算先.企業CD = A_日別時間別客層F.企業CD 
							AND A_日別時間別客層F_合算先.店舗CD = A_日別時間別客層F.店舗CD 
							AND A_日別時間別客層F_合算先.売上日 = A_日別時間別客層F.売上日
							AND A_日別時間別客層F_合算先.時間帯区分 = A_日別時間別客層F.時間帯区分
							AND A_日別時間別客層F_合算先.客層CD = A_日別時間別客層F.客層CD
						)
			END
		IF @@error <> 0 GOTO Error_Back

		-- １２－２）
		-- 【A_日別時間別客層2017F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別時間別客層2017F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別時間別客層2017F
					SELECT	A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, A_日別時間別客層2017F.売上日, 
							A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD,
							O組数, O客数, O金額, S組数, S客数, S金額,
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD, 
									SUM(A_日別時間別客層2017F.O組数) AS O組数, SUM(A_日別時間別客層2017F.O客数) AS O客数, SUM(A_日別時間別客層2017F.O金額) AS O金額,
									SUM(A_日別時間別客層2017F.S組数) AS S組数, SUM(A_日別時間別客層2017F.S客数) AS S客数, SUM(A_日別時間別客層2017F.S金額) AS S金額
							FROM A_日別時間別客層2017F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別客層2017F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別客層2017F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別客層2017F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd and A_日別時間別客層2017F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日,
							         A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD
						) A_日別時間別客層2017F
					WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd AND A_日別時間別客層2017F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別時間別客層2017F SET 
					A_日別時間別客層2017F.O組数 = (A_日別時間別客層2017F.O組数 + A_日別時間別客層2017F_合算元.O組数),
					A_日別時間別客層2017F.O客数 = (A_日別時間別客層2017F.O客数 + A_日別時間別客層2017F_合算元.O客数),
					A_日別時間別客層2017F.O金額 = (A_日別時間別客層2017F.O金額 + A_日別時間別客層2017F_合算元.O金額),
					A_日別時間別客層2017F.S組数 = (A_日別時間別客層2017F.S組数 + A_日別時間別客層2017F_合算元.S組数),
					A_日別時間別客層2017F.S客数 = (A_日別時間別客層2017F.S客数 + A_日別時間別客層2017F_合算元.S客数),
					A_日別時間別客層2017F.S金額 = (A_日別時間別客層2017F.S金額 + A_日別時間別客層2017F_合算元.S金額),
					A_日別時間別客層2017F.ﾕｰｻﾞID = @UserID,
					A_日別時間別客層2017F.更新日付 = @varSysDate
				FROM A_日別時間別客層2017F
				INNER JOIN (
							SELECT	A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD, 
									SUM(A_日別時間別客層2017F.O組数) AS O組数, SUM(A_日別時間別客層2017F.O客数) AS O客数, SUM(A_日別時間別客層2017F.O金額) AS O金額,
									SUM(A_日別時間別客層2017F.S組数) AS S組数, SUM(A_日別時間別客層2017F.S客数) AS S客数, SUM(A_日別時間別客層2017F.S金額) AS S金額
							FROM A_日別時間別客層2017F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別客層2017F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別客層2017F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別客層2017F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd and A_日別時間別客層2017F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日,
							         A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD
						) A_日別時間別客層2017F_合算元
					ON A_日別時間別客層2017F.企業CD = A_日別時間別客層2017F_合算元.企業CD 
					AND A_日別時間別客層2017F.店舗CD = A_日別時間別客層2017F_合算元.店舗CD
					AND A_日別時間別客層2017F.売上日 = A_日別時間別客層2017F_合算元.売上日
					AND A_日別時間別客層2017F.時間   = A_日別時間別客層2017F_合算元.時間
					AND A_日別時間別客層2017F.分     = A_日別時間別客層2017F_合算元.分
					AND A_日別時間別客層2017F.客層CD = A_日別時間別客層2017F_合算元.客層CD
				WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd AND A_日別時間別客層2017F.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別時間別客層2017F
					SELECT	A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, A_日別時間別客層2017F.売上日, 
							A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD, 
							O組数, O客数, O金額, S組数, S客数, S金額,
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日 売上日,
									A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD, 
									SUM(A_日別時間別客層2017F.O組数) AS O組数, SUM(A_日別時間別客層2017F.O客数) AS O客数, SUM(A_日別時間別客層2017F.O金額) AS O金額,
									SUM(A_日別時間別客層2017F.S組数) AS S組数, SUM(A_日別時間別客層2017F.S客数) AS S客数, SUM(A_日別時間別客層2017F.S金額) AS S金額
							FROM A_日別時間別客層2017F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別時間別客層2017F.企業CD
								AND WAK_履歴F.店舗CD = A_日別時間別客層2017F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別時間別客層2017F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd and A_日別時間別客層2017F.店舗CD = @numcTenpoCd
							GROUP BY A_日別時間別客層2017F.企業CD, A_日別時間別客層2017F.店舗CD, WAK_履歴F.新売上日,
							         A_日別時間別客層2017F.時間, A_日別時間別客層2017F.分, A_日別時間別客層2017F.客層CD
						) A_日別時間別客層2017F
					WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd AND A_日別時間別客層2017F.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_日別時間別客層2017F A_日別時間別客層2017F_合算先 
							WHERE A_日別時間別客層2017F_合算先.企業CD = A_日別時間別客層2017F.企業CD 
							AND A_日別時間別客層2017F_合算先.店舗CD = A_日別時間別客層2017F.店舗CD 
							AND A_日別時間別客層2017F_合算先.売上日 = A_日別時間別客層2017F.売上日
							AND A_日別時間別客層2017F_合算先.時間   = A_日別時間別客層2017F.時間
							AND A_日別時間別客層2017F_合算先.分     = A_日別時間別客層2017F.分
							AND A_日別時間別客層2017F_合算先.客層CD = A_日別時間別客層2017F.客層CD
						)
			END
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
		-- 【A_日別客層F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別客層F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別客層F
					SELECT	A_日別客層F.企業CD, A_日別客層F.店舗CD, A_日別客層F.売上日, A_日別客層F.客層CD, 
							A_日別客層F.組数, A_日別客層F.客数, A_日別客層F.金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別客層F.企業CD, A_日別客層F.店舗CD, WAK_履歴F.新売上日 売上日, A_日別客層F.客層CD, 
									SUM(A_日別客層F.組数) 組数, SUM(A_日別客層F.客数) 客数, SUM(A_日別客層F.金額) 金額
							FROM A_日別客層F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別客層F.企業CD
								AND WAK_履歴F.店舗CD = A_日別客層F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別客層F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別客層F.企業CD = @numcKigyoCd and A_日別客層F.店舗CD = @numcTenpoCd
							GROUP BY A_日別客層F.企業CD, A_日別客層F.店舗CD, A_日別客層F.客層CD, WAK_履歴F.新売上日
						) A_日別客層F
					WHERE A_日別客層F.企業CD = @numcKigyoCd AND A_日別客層F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別客層F SET 
					A_日別客層F.組数 = A_日別客層F.組数 + A_日別客層F_合算元.組数,
					A_日別客層F.客数 = A_日別客層F.客数 + A_日別客層F_合算元.客数,
					A_日別客層F.金額 = A_日別客層F.金額 + A_日別客層F_合算元.金額,
					A_日別客層F.ﾕｰｻﾞID = @UserID,
					A_日別客層F.更新日付 = @varSysDate
				FROM A_日別客層F
				INNER JOIN (
							SELECT	A_日別客層F.企業CD, A_日別客層F.店舗CD, WAK_履歴F.新売上日 売上日, A_日別客層F.客層CD, 
									SUM(A_日別客層F.組数) 組数, SUM(A_日別客層F.客数) 客数, SUM(A_日別客層F.金額) 金額
							FROM A_日別客層F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別客層F.企業CD
								AND WAK_履歴F.店舗CD = A_日別客層F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別客層F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別客層F.企業CD = @numcKigyoCd and A_日別客層F.店舗CD = @numcTenpoCd
							GROUP BY A_日別客層F.企業CD, A_日別客層F.店舗CD, A_日別客層F.客層CD, WAK_履歴F.新売上日
						) A_日別客層F_合算元
					ON A_日別客層F.企業CD = A_日別客層F_合算元.企業CD 
					AND A_日別客層F.店舗CD = A_日別客層F_合算元.店舗CD
					AND A_日別客層F.売上日 = A_日別客層F_合算元.売上日
					AND A_日別客層F.客層CD = A_日別客層F_合算元.客層CD
				WHERE A_日別客層F.企業CD = @numcKigyoCd AND A_日別客層F.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別客層F
					SELECT	A_日別客層F.企業CD, A_日別客層F.店舗CD, A_日別客層F.売上日, A_日別客層F.客層CD, 
							A_日別客層F.組数, A_日別客層F.客数, A_日別客層F.金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別客層F.企業CD, A_日別客層F.店舗CD, WAK_履歴F.新売上日 売上日, A_日別客層F.客層CD, 
									SUM(A_日別客層F.組数) 組数, SUM(A_日別客層F.客数) 客数, SUM(A_日別客層F.金額) 金額
							FROM A_日別客層F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別客層F.企業CD
								AND WAK_履歴F.店舗CD = A_日別客層F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別客層F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別客層F.企業CD = @numcKigyoCd and A_日別客層F.店舗CD = @numcTenpoCd
							GROUP BY A_日別客層F.企業CD, A_日別客層F.店舗CD, A_日別客層F.客層CD, WAK_履歴F.新売上日
						) A_日別客層F
					WHERE A_日別客層F.企業CD = @numcKigyoCd AND A_日別客層F.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_日別客層F A_日別客層F_合算先 
							WHERE A_日別客層F_合算先.企業CD = A_日別客層F.企業CD 
							AND A_日別客層F_合算先.店舗CD = A_日別客層F.店舗CD 
							AND A_日別客層F_合算先.売上日 = A_日別客層F.売上日
							AND A_日別客層F_合算先.客層CD = A_日別客層F.客層CD
						)
			END
		IF @@error <> 0 GOTO Error_Back

		-- １４）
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
			SET @numKyujituKbn = CASE @numYoubiKbn
									WHEN 7 THEN 1
									WHEN 1 THEN 2
									ELSE 0
								END
		ELSE
			SET @numKyujituKbn = 2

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
		SELECT @intwCnt = COUNT(*) FROM WAK_履歴F
		LEFT JOIN A_日別売上F
			ON WAK_履歴F.企業CD = A_日別売上F.企業CD
			AND WAK_履歴F.店舗CD = A_日別売上F.店舗CD
			AND WAK_履歴F.旧売上日 = A_日別売上F.売上日
		WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd 
		AND WAK_履歴F.新売上日 = @strcNewYmd
		AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime
		AND A_日別売上F.企業CD IS NULL
		
		IF @@error <> 0 GOTO Error_Back
		IF @intwCnt <> 0
		BEGIN
			SET @intError = 3
			GOTO Error_Back
		END

		-- 【A_日別売上F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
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
						       WK_A_日別売上F.企業CD
						       , WK_A_日別売上F.店舗CD
						       , @strcNewYmd
					           , @numUriNendo
							   , @numSyuCd
							   , @numYoubiKbn
							   , @numKyujituKbn
							   , WK_TENKO.天候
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
					      FROM 
						    (SELECT 
							   A_日別売上F.企業CD
							   , A_日別売上F.店舗CD
						       , SUM(A_日別売上F.総売上) AS 総売上
							   , SUM(割引件数) AS 割引件数
							   , SUM(割引金額) AS 割引金額
					           , SUM(値引件数) AS 値引件数
							   , SUM(値引金額) AS 値引金額
							   , SUM(販促券件数) AS 販促券件数
							   , SUM(販促券金額) AS 販促券金額
							   , SUM(ｻｰﾋﾞｽ料) AS ｻｰﾋﾞｽ料
							   , SUM(A_日別売上F.純売上) AS 純売上
					           , SUM(外税対象売上) AS 外税対象売上
							   , SUM(内税対象売上) AS 内税対象売上
							   , SUM(非課税対象売上) AS 非課税対象売上
							   , SUM(消費税) AS 消費税
							   , SUM(内税消費税) AS 内税消費税
							   , SUM(組数) AS 組数
							   , SUM(客数) AS 客数
					           , SUM(現金売上件数) AS 現金売上件数
							   , SUM(現金売上金額) AS 現金売上金額
							   , SUM(ｸﾚｼﾞｯﾄ売上件数) AS ｸﾚｼﾞｯﾄ売上件数
							   , SUM(ｸﾚｼﾞｯﾄ売上金額) AS ｸﾚｼﾞｯﾄ売上金額
							   , SUM(金券売上件数) AS 金券売上件数
							   , SUM(金券売上金額) AS 金券売上金額
					           , SUM(ｸｰﾎﾟﾝ売上釣銭あり件数) AS ｸｰﾎﾟﾝ売上釣銭あり件数
							   , SUM(ｸｰﾎﾟﾝ売上釣銭あり金額) AS ｸｰﾎﾟﾝ売上釣銭あり金額
							   , SUM(ｸｰﾎﾟﾝ売上釣銭なし件数) AS ｸｰﾎﾟﾝ売上釣銭なし件数
							   , SUM(ｸｰﾎﾟﾝ売上釣銭なし金額) AS ｸｰﾎﾟﾝ売上釣銭なし金額
					           , SUM(掛売売上件数) AS 掛売売上件数
							   , SUM(掛売売上金額) AS 掛売売上金額
							   , SUM(端数値引件数) AS 端数値引件数
							   , SUM(端数値引金額) AS 端数値引金額
							   , SUM(戻し件数) AS 戻し件数
							   , SUM(戻し金額) AS 戻し金額
					           , SUM(訂正件数) AS 訂正件数
							   , SUM(訂正金額) AS 訂正金額
							   , SUM(準備金) AS 準備金
							   , SUM(入金件数) AS 入金件数
							   , SUM(入金金額) AS 入金金額
							   , SUM(出金件数) AS 出金件数
							   , SUM(出金金額) AS 出金金額
							   , SUM(返金件数) AS 返金件数
							   , SUM(返金金額) AS 返金金額
							   , SUM(ﾚｼﾞ残高) AS ﾚｼﾞ残高
					           , SUM(銀行入金額) AS 銀行入金額
							   , SUM(釣銭回収額) AS 釣銭回収額
							   , SUM(過不足) AS 過不足
							   , SUM(仕入準備金) AS 仕入準備金
							   , SUM(仕入金) AS 仕入金
							   , SUM(繰越準備金) AS 繰越準備金
							   , SUM(入金後過不足) AS 入金後過不足
					           , SUM(金種10000) AS 金種10000
							   , SUM(金種5000) AS 金種5000
							   , SUM(金種2000) AS 金種2000
							   , SUM(金種1000) AS 金種1000
							   , SUM(金種500) AS 金種500
							   , SUM(金種100) AS 金種100
							   , SUM(金種50) AS 金種50
							   , SUM(金種10) AS 金種10
							   , SUM(金種5) AS 金種5
							   , SUM(金種1) AS 金種1
							   , SUM(値割引税) AS 値割引税
							   , SUM(外税対象売上_標準税率分) AS 外税対象売上_標準税率分
							   , SUM(外税対象売上_軽減税率分) AS 外税対象売上_軽減税率分
							   , SUM(内税対象売上_標準税率分) AS 内税対象売上_標準税率分
							   , SUM(内税対象売上_軽減税率分) AS 内税対象売上_軽減税率分
							   , SUM(消費税_標準税率分) AS 消費税_標準税率分
							   , SUM(消費税_軽減税率分) AS 消費税_軽減税率分
							   , SUM(内税消費税_標準税率分) AS 内税消費税_標準税率分
							   , SUM(内税消費税_軽減税率分) AS 内税消費税_軽減税率分
						      FROM A_日別売上F
								INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上F.売上日
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
						     WHERE A_日別売上F.企業CD = @numcKigyoCd AND A_日別売上F.店舗CD = @numcTenpoCd
						     GROUP BY A_日別売上F.企業CD ,A_日別売上F.店舗CD,WAK_履歴F.新売上日
						    ) AS WK_A_日別売上F
					      LEFT JOIN
					    (SELECT A_日別売上F.企業CD, A_日別売上F.店舗CD, 天候
					    FROM A_日別売上F
					    WHERE A_日別売上F.企業CD = @numcKigyoCd AND A_日別売上F.店舗CD = @numcTenpoCd
					    AND 売上日 = 
					    	(SELECT MAX(旧売上日) FROM WAK_履歴F 
					    	INNER JOIN A_日別売上F
							ON WAK_履歴F.企業CD = A_日別売上F.企業CD
							AND WAK_履歴F.店舗CD = A_日別売上F.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別売上F.売上日
					    	WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND 新売上日 = @strcNewYmd AND 処理ﾌﾗｸﾞ = 1
					    	AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					    	)				    
					    ) AS WK_TENKO
					    ON WK_A_日別売上F.企業CD = WK_TENKO.企業CD
					    AND WK_A_日別売上F.店舗CD = WK_TENKO.店舗CD
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
					UPDATE A_日別売上F SET
					A_日別売上F.売上年度 = @numUriNendo,
					A_日別売上F.週CD = @numSyuCd, 
					A_日別売上F.曜日区分 = @numYoubiKbn, 
					A_日別売上F.休日区分 = @numKyujituKbn,
					A_日別売上F.天候 = CASE WHEN A_日別売上F.売上日 > WK_TENKO.売上日 THEN
													A_日別売上F.天候
												ELSE
													WK_TENKO.天候
												END, 
					A_日別売上F.総売上 = A_日別売上F.総売上 + WK_A_日別売上F.総売上,
					A_日別売上F.割引件数 = A_日別売上F.割引件数 + WK_A_日別売上F.割引件数,
					A_日別売上F.割引金額 = A_日別売上F.割引金額 + WK_A_日別売上F.割引金額,
					A_日別売上F.値引件数 = A_日別売上F.値引件数 + WK_A_日別売上F.値引件数,
					A_日別売上F.値引金額 = A_日別売上F.値引金額 + WK_A_日別売上F.値引金額,
					A_日別売上F.販促券件数 = A_日別売上F.販促券件数 + WK_A_日別売上F.販促券件数,
					A_日別売上F.販促券金額 = A_日別売上F.販促券金額 + WK_A_日別売上F.販促券金額,
					A_日別売上F.純売上 = A_日別売上F.純売上 + WK_A_日別売上F.純売上,
					A_日別売上F.ｻｰﾋﾞｽ料 = A_日別売上F.ｻｰﾋﾞｽ料 + WK_A_日別売上F.ｻｰﾋﾞｽ料,
					A_日別売上F.外税対象売上 = A_日別売上F.外税対象売上 + WK_A_日別売上F.外税対象売上,
					A_日別売上F.内税対象売上 = A_日別売上F.内税対象売上 + WK_A_日別売上F.内税対象売上,
					A_日別売上F.非課税対象売上 = A_日別売上F.非課税対象売上 + WK_A_日別売上F.非課税対象売上,
					A_日別売上F.消費税 = A_日別売上F.消費税 + WK_A_日別売上F.消費税,
					A_日別売上F.内税消費税 = A_日別売上F.内税消費税 + WK_A_日別売上F.内税消費税,
					A_日別売上F.組数 = A_日別売上F.組数 + WK_A_日別売上F.組数,
					A_日別売上F.客数 = A_日別売上F.客数 + WK_A_日別売上F.客数,
					A_日別売上F.現金売上件数 = A_日別売上F.現金売上件数 + WK_A_日別売上F.現金売上件数,
					A_日別売上F.現金売上金額 = A_日別売上F.現金売上金額 + WK_A_日別売上F.現金売上金額,
					A_日別売上F.ｸﾚｼﾞｯﾄ売上件数 = A_日別売上F.ｸﾚｼﾞｯﾄ売上件数 + WK_A_日別売上F.ｸﾚｼﾞｯﾄ売上件数,
					A_日別売上F.ｸﾚｼﾞｯﾄ売上金額 = A_日別売上F.ｸﾚｼﾞｯﾄ売上金額 + WK_A_日別売上F.ｸﾚｼﾞｯﾄ売上金額,
					A_日別売上F.金券売上件数 = A_日別売上F.金券売上件数 + WK_A_日別売上F.金券売上件数,
					A_日別売上F.金券売上金額 = A_日別売上F.金券売上金額 + WK_A_日別売上F.金券売上金額,
					A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数 = A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数 + WK_A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数,
					A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額 = A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額 + WK_A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額,
					A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数 = A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数 + WK_A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数,
					A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額 = A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額 + WK_A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額,
					A_日別売上F.掛売売上件数 = A_日別売上F.掛売売上件数 + WK_A_日別売上F.掛売売上件数,
					A_日別売上F.掛売売上金額 = A_日別売上F.掛売売上金額 + WK_A_日別売上F.掛売売上金額,
					A_日別売上F.端数値引件数 = A_日別売上F.端数値引件数 + WK_A_日別売上F.端数値引件数,
					A_日別売上F.端数値引金額 = A_日別売上F.端数値引金額 + WK_A_日別売上F.端数値引金額,
					A_日別売上F.戻し件数 = A_日別売上F.戻し件数 + WK_A_日別売上F.戻し件数,
					A_日別売上F.戻し金額 = A_日別売上F.戻し金額 + WK_A_日別売上F.戻し金額,
					A_日別売上F.訂正件数 = A_日別売上F.訂正件数 + WK_A_日別売上F.訂正件数,
					A_日別売上F.訂正金額 = A_日別売上F.訂正金額 + WK_A_日別売上F.訂正金額,
					A_日別売上F.準備金 = A_日別売上F.準備金 + WK_A_日別売上F.準備金,
					A_日別売上F.入金件数 = A_日別売上F.入金件数 + WK_A_日別売上F.入金件数,
					A_日別売上F.入金金額 = A_日別売上F.入金金額 + WK_A_日別売上F.入金金額,
					A_日別売上F.出金件数 = A_日別売上F.出金件数 + WK_A_日別売上F.出金件数,
					A_日別売上F.出金金額 = A_日別売上F.出金金額 + WK_A_日別売上F.出金金額,
					A_日別売上F.返金件数 = A_日別売上F.返金件数 + WK_A_日別売上F.返金件数,
					A_日別売上F.返金金額 = A_日別売上F.返金金額 + WK_A_日別売上F.返金金額,
					A_日別売上F.ﾚｼﾞ残高 = A_日別売上F.ﾚｼﾞ残高 + WK_A_日別売上F.ﾚｼﾞ残高,
					A_日別売上F.銀行入金額 = A_日別売上F.銀行入金額 + WK_A_日別売上F.銀行入金額,
					A_日別売上F.釣銭回収額 = A_日別売上F.釣銭回収額 + WK_A_日別売上F.釣銭回収額,
					A_日別売上F.過不足 = A_日別売上F.過不足 + WK_A_日別売上F.過不足,
					A_日別売上F.仕入準備金 = A_日別売上F.仕入準備金 + WK_A_日別売上F.仕入準備金,
					A_日別売上F.仕入金 = A_日別売上F.仕入金 + WK_A_日別売上F.仕入金,
					A_日別売上F.繰越準備金 = A_日別売上F.繰越準備金 + WK_A_日別売上F.繰越準備金,
					A_日別売上F.入金後過不足 = A_日別売上F.入金後過不足 + WK_A_日別売上F.入金後過不足,
					A_日別売上F.金種10000 = A_日別売上F.金種10000 + WK_A_日別売上F.金種10000,
					A_日別売上F.金種5000 = A_日別売上F.金種5000 + WK_A_日別売上F.金種5000,
					A_日別売上F.金種2000 = A_日別売上F.金種2000 + WK_A_日別売上F.金種2000,
					A_日別売上F.金種1000 = A_日別売上F.金種1000 + WK_A_日別売上F.金種1000,
					A_日別売上F.金種500 = A_日別売上F.金種500 + WK_A_日別売上F.金種500,
					A_日別売上F.金種100 = A_日別売上F.金種100 + WK_A_日別売上F.金種100,
					A_日別売上F.金種50 = A_日別売上F.金種50 + WK_A_日別売上F.金種50,
					A_日別売上F.金種10 = A_日別売上F.金種10 + WK_A_日別売上F.金種10,
					A_日別売上F.金種5 = A_日別売上F.金種5 + WK_A_日別売上F.金種5,
					A_日別売上F.金種1 = A_日別売上F.金種1 + WK_A_日別売上F.金種1,
					A_日別売上F.値割引税 = A_日別売上F.値割引税 + WK_A_日別売上F.値割引税,
					A_日別売上F.ﾕｰｻﾞID = @UserID,
					A_日別売上F.更新日付 = @varSysDate,
					A_日別売上F.外税対象売上_標準税率分 = A_日別売上F.外税対象売上_標準税率分 + WK_A_日別売上F.外税対象売上_標準税率分,
					A_日別売上F.外税対象売上_軽減税率分 = A_日別売上F.外税対象売上_軽減税率分 + WK_A_日別売上F.外税対象売上_軽減税率分,
					A_日別売上F.内税対象売上_標準税率分 = A_日別売上F.内税対象売上_標準税率分 + WK_A_日別売上F.内税対象売上_標準税率分,
					A_日別売上F.内税対象売上_軽減税率分 = A_日別売上F.内税対象売上_軽減税率分 + WK_A_日別売上F.内税対象売上_軽減税率分,
					A_日別売上F.消費税_標準税率分 = A_日別売上F.消費税_標準税率分 + WK_A_日別売上F.消費税_標準税率分,
					A_日別売上F.消費税_軽減税率分 = A_日別売上F.消費税_軽減税率分 + WK_A_日別売上F.消費税_軽減税率分,
					A_日別売上F.内税消費税_標準税率分 = A_日別売上F.内税消費税_標準税率分 + WK_A_日別売上F.内税消費税_標準税率分,
					A_日別売上F.内税消費税_軽減税率分 = A_日別売上F.内税消費税_軽減税率分 + WK_A_日別売上F.内税消費税_軽減税率分
					FROM A_日別売上F
					INNER JOIN 
					    (SELECT A_日別売上F.企業CD, A_日別売上F.店舗CD,
						       SUM(A_日別売上F.総売上) AS 総売上, SUM(割引件数) AS 割引件数, SUM(割引金額) AS 割引金額,
					           SUM(値引件数) AS 値引件数, SUM(値引金額) AS 値引金額, SUM(販促券件数) AS 販促券件数, SUM(販促券金額) AS 販促券金額, SUM(ｻｰﾋﾞｽ料) AS ｻｰﾋﾞｽ料, SUM(A_日別売上F.純売上) AS 純売上,
					           SUM(外税対象売上) AS 外税対象売上, SUM(内税対象売上) AS 内税対象売上, SUM(非課税対象売上) AS 非課税対象売上, SUM(消費税) AS 消費税, SUM(内税消費税) AS 内税消費税, SUM(組数) AS 組数, SUM(客数) AS 客数,
					           SUM(現金売上件数) AS 現金売上件数, SUM(現金売上金額) AS 現金売上金額, SUM(ｸﾚｼﾞｯﾄ売上件数) AS ｸﾚｼﾞｯﾄ売上件数, SUM(ｸﾚｼﾞｯﾄ売上金額) AS ｸﾚｼﾞｯﾄ売上金額, SUM(金券売上件数) AS 金券売上件数, SUM(金券売上金額) AS 金券売上金額,
					           SUM(ｸｰﾎﾟﾝ売上釣銭あり件数) AS ｸｰﾎﾟﾝ売上釣銭あり件数, SUM(ｸｰﾎﾟﾝ売上釣銭あり金額) AS ｸｰﾎﾟﾝ売上釣銭あり金額, SUM(ｸｰﾎﾟﾝ売上釣銭なし件数) AS ｸｰﾎﾟﾝ売上釣銭なし件数, SUM(ｸｰﾎﾟﾝ売上釣銭なし金額) AS ｸｰﾎﾟﾝ売上釣銭なし金額,
					           SUM(掛売売上件数) AS 掛売売上件数, SUM(掛売売上金額) AS 掛売売上金額, SUM(端数値引件数) AS 端数値引件数, SUM(端数値引金額) AS 端数値引金額, SUM(戻し件数) AS 戻し件数, SUM(戻し金額) AS 戻し金額,
					           SUM(訂正件数) AS 訂正件数, SUM(訂正金額) AS 訂正金額, SUM(準備金) AS 準備金, SUM(入金件数) AS 入金件数, SUM(入金金額) AS 入金金額, SUM(出金件数) AS 出金件数, SUM(出金金額) AS 出金金額, SUM(返金件数) AS 返金件数, SUM(返金金額) AS 返金金額, SUM(ﾚｼﾞ残高) AS ﾚｼﾞ残高,
					           SUM(銀行入金額) AS 銀行入金額, SUM(釣銭回収額) AS 釣銭回収額, SUM(過不足) AS 過不足, SUM(仕入準備金) AS 仕入準備金, SUM(仕入金) AS 仕入金, SUM(繰越準備金) AS 繰越準備金, SUM(入金後過不足) AS 入金後過不足,
					           SUM(金種10000) AS 金種10000, SUM(金種5000) AS 金種5000, SUM(金種2000) AS 金種2000, SUM(金種1000) AS 金種1000, SUM(金種500) AS 金種500, SUM(金種100) AS 金種100, SUM(金種50) AS 金種50, SUM(金種10) AS 金種10, SUM(金種5) AS 金種5, SUM(金種1) AS 金種1,SUM(値割引税) AS 値割引税,
							   SUM(外税対象売上_標準税率分) AS 外税対象売上_標準税率分,
							   SUM(外税対象売上_軽減税率分) AS 外税対象売上_軽減税率分,
							   SUM(内税対象売上_標準税率分) AS 内税対象売上_標準税率分,
							   SUM(内税対象売上_軽減税率分) AS 内税対象売上_軽減税率分,
							   SUM(消費税_標準税率分) AS 消費税_標準税率分,
							   SUM(消費税_軽減税率分) AS 消費税_軽減税率分,
							   SUM(内税消費税_標準税率分) AS 内税消費税_標準税率分,
							   SUM(内税消費税_軽減税率分) AS 内税消費税_軽減税率分
					      FROM A_日別売上F
							INNER JOIN WAK_履歴F
							ON WAK_履歴F.企業CD = A_日別売上F.企業CD
							AND WAK_履歴F.店舗CD = A_日別売上F.店舗CD
							AND WAK_履歴F.旧売上日 = A_日別売上F.売上日
							AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
							AND WAK_履歴F.新売上日 = @strcNewYmd
							AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
							AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					     WHERE A_日別売上F.企業CD = @numcKigyoCd AND A_日別売上F.店舗CD = @numcTenpoCd
					     GROUP BY A_日別売上F.企業CD ,A_日別売上F.店舗CD,WAK_履歴F.新売上日
					    ) AS WK_A_日別売上F
					ON A_日別売上F.企業CD = WK_A_日別売上F.企業CD
					AND A_日別売上F.店舗CD = WK_A_日別売上F.店舗CD
				    LEFT JOIN 
				    (SELECT A_日別売上F.企業CD, A_日別売上F.店舗CD,A_日別売上F.売上日, 天候
				    FROM A_日別売上F
				    WHERE A_日別売上F.企業CD = @numcKigyoCd AND A_日別売上F.店舗CD = @numcTenpoCd
				    AND 売上日 = 
				    	(SELECT MAX(旧売上日) FROM WAK_履歴F 
				    	INNER JOIN A_日別売上F
						ON WAK_履歴F.企業CD = A_日別売上F.企業CD
						AND WAK_履歴F.店舗CD = A_日別売上F.店舗CD
						AND WAK_履歴F.旧売上日 = A_日別売上F.売上日
				    	WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND 新売上日 = @strcNewYmd AND 処理ﾌﾗｸﾞ = 1
				    	AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				    	)				    
				    ) AS WK_TENKO
				    ON WK_A_日別売上F.企業CD = WK_TENKO.企業CD
				    AND WK_A_日別売上F.店舗CD = WK_TENKO.店舗CD				    
					WHERE A_日別売上F.企業CD = @numcKigyoCd AND A_日別売上F.店舗CD = @numcTenpoCd AND A_日別売上F.売上日 = @strcNewYmd

			END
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
		-- 【A_日別売上支払明細F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別売上支払明細F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別売上支払明細F
					SELECT	A_日別売上支払明細F.企業CD, A_日別売上支払明細F.店舗CD, A_日別売上支払明細F.売上日,  
							A_日別売上支払明細F.計0回数, A_日別売上支払明細F.計0金額, A_日別売上支払明細F.計1回数, A_日別売上支払明細F.計1金額, 
							A_日別売上支払明細F.計2回数, A_日別売上支払明細F.計2金額, A_日別売上支払明細F.計3回数, A_日別売上支払明細F.計3金額, 
							A_日別売上支払明細F.計4回数, A_日別売上支払明細F.計4金額, A_日別売上支払明細F.計5回数, A_日別売上支払明細F.計5金額, 
							A_日別売上支払明細F.計6回数, A_日別売上支払明細F.計6金額, A_日別売上支払明細F.計7回数, A_日別売上支払明細F.計7金額, 
							A_日別売上支払明細F.計8回数, A_日別売上支払明細F.計8金額, A_日別売上支払明細F.計9回数, A_日別売上支払明細F.計9金額, 
							A_日別売上支払明細F.計10回数, A_日別売上支払明細F.計10金額, A_日別売上支払明細F.計11回数, A_日別売上支払明細F.計11金額, 
							A_日別売上支払明細F.計12回数, A_日別売上支払明細F.計12金額, A_日別売上支払明細F.計13回数, A_日別売上支払明細F.計13金額, 
							A_日別売上支払明細F.計14回数, A_日別売上支払明細F.計14金額, A_日別売上支払明細F.計15回数, A_日別売上支払明細F.計15金額, 
							A_日別売上支払明細F.計16回数, A_日別売上支払明細F.計16金額, A_日別売上支払明細F.計17回数, A_日別売上支払明細F.計17金額, 
							A_日別売上支払明細F.計18回数, A_日別売上支払明細F.計18金額, A_日別売上支払明細F.計19回数, A_日別売上支払明細F.計19金額, 
							A_日別売上支払明細F.計20回数, A_日別売上支払明細F.計20金額, A_日別売上支払明細F.計21回数, A_日別売上支払明細F.計21金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別売上支払明細F.企業CD, A_日別売上支払明細F.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別売上支払明細F.計0回数) 計0回数, SUM(A_日別売上支払明細F.計0金額) 計0金額, SUM(A_日別売上支払明細F.計1回数) 計1回数, SUM(A_日別売上支払明細F.計1金額) 計1金額, 
									SUM(A_日別売上支払明細F.計2回数) 計2回数, SUM(A_日別売上支払明細F.計2金額) 計2金額, SUM(A_日別売上支払明細F.計3回数) 計3回数, SUM(A_日別売上支払明細F.計3金額) 計3金額, 
									SUM(A_日別売上支払明細F.計4回数) 計4回数, SUM(A_日別売上支払明細F.計4金額) 計4金額, SUM(A_日別売上支払明細F.計5回数) 計5回数, SUM(A_日別売上支払明細F.計5金額) 計5金額, 
									SUM(A_日別売上支払明細F.計6回数) 計6回数, SUM(A_日別売上支払明細F.計6金額) 計6金額, SUM(A_日別売上支払明細F.計7回数) 計7回数, SUM(A_日別売上支払明細F.計7金額) 計7金額, 
									SUM(A_日別売上支払明細F.計8回数) 計8回数, SUM(A_日別売上支払明細F.計8金額) 計8金額, SUM(A_日別売上支払明細F.計9回数) 計9回数, SUM(A_日別売上支払明細F.計9金額) 計9金額, 
									SUM(A_日別売上支払明細F.計10回数) 計10回数, SUM(A_日別売上支払明細F.計10金額) 計10金額, SUM(A_日別売上支払明細F.計11回数) 計11回数, SUM(A_日別売上支払明細F.計11金額) 計11金額, 
									SUM(A_日別売上支払明細F.計12回数) 計12回数, SUM(A_日別売上支払明細F.計12金額) 計12金額, SUM(A_日別売上支払明細F.計13回数) 計13回数, SUM(A_日別売上支払明細F.計13金額) 計13金額, 
									SUM(A_日別売上支払明細F.計14回数) 計14回数, SUM(A_日別売上支払明細F.計14金額) 計14金額, SUM(A_日別売上支払明細F.計15回数) 計15回数, SUM(A_日別売上支払明細F.計15金額) 計15金額, 
									SUM(A_日別売上支払明細F.計16回数) 計16回数, SUM(A_日別売上支払明細F.計16金額) 計16金額, SUM(A_日別売上支払明細F.計17回数) 計17回数, SUM(A_日別売上支払明細F.計17金額) 計17金額, 
									SUM(A_日別売上支払明細F.計18回数) 計18回数, SUM(A_日別売上支払明細F.計18金額) 計18金額, SUM(A_日別売上支払明細F.計19回数) 計19回数, SUM(A_日別売上支払明細F.計19金額) 計19金額, 
									SUM(A_日別売上支払明細F.計20回数) 計20回数, SUM(A_日別売上支払明細F.計20金額) 計20金額, SUM(A_日別売上支払明細F.計21回数) 計21回数, SUM(A_日別売上支払明細F.計21金額) 計21金額 
							FROM A_日別売上支払明細F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上支払明細F.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上支払明細F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上支払明細F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別売上支払明細F.企業CD = @numcKigyoCd and A_日別売上支払明細F.店舗CD = @numcTenpoCd
							GROUP BY A_日別売上支払明細F.企業CD, A_日別売上支払明細F.店舗CD, WAK_履歴F.新売上日
						) A_日別売上支払明細F
					WHERE A_日別売上支払明細F.企業CD = @numcKigyoCd AND A_日別売上支払明細F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別売上支払明細F SET 
					A_日別売上支払明細F.計0回数 = A_日別売上支払明細F.計0回数 + A_日別売上支払明細F_合算元.計0回数,
					A_日別売上支払明細F.計0金額 = A_日別売上支払明細F.計0金額 + A_日別売上支払明細F_合算元.計0金額,
					A_日別売上支払明細F.計1回数 = A_日別売上支払明細F.計1回数 + A_日別売上支払明細F_合算元.計1回数,
					A_日別売上支払明細F.計1金額 = A_日別売上支払明細F.計1金額 + A_日別売上支払明細F_合算元.計1金額,
					A_日別売上支払明細F.計2回数 = A_日別売上支払明細F.計2回数 + A_日別売上支払明細F_合算元.計2回数,
					A_日別売上支払明細F.計2金額 = A_日別売上支払明細F.計2金額 + A_日別売上支払明細F_合算元.計2金額,
					A_日別売上支払明細F.計3回数 = A_日別売上支払明細F.計3回数 + A_日別売上支払明細F_合算元.計3回数,
					A_日別売上支払明細F.計3金額 = A_日別売上支払明細F.計3金額 + A_日別売上支払明細F_合算元.計3金額,
					A_日別売上支払明細F.計4回数 = A_日別売上支払明細F.計4回数 + A_日別売上支払明細F_合算元.計4回数,
					A_日別売上支払明細F.計4金額 = A_日別売上支払明細F.計4金額 + A_日別売上支払明細F_合算元.計4金額,
					A_日別売上支払明細F.計5回数 = A_日別売上支払明細F.計5回数 + A_日別売上支払明細F_合算元.計5回数,
					A_日別売上支払明細F.計5金額 = A_日別売上支払明細F.計5金額 + A_日別売上支払明細F_合算元.計5金額,
					A_日別売上支払明細F.計6回数 = A_日別売上支払明細F.計6回数 + A_日別売上支払明細F_合算元.計6回数,
					A_日別売上支払明細F.計6金額 = A_日別売上支払明細F.計6金額 + A_日別売上支払明細F_合算元.計6金額,
					A_日別売上支払明細F.計7回数 = A_日別売上支払明細F.計7回数 + A_日別売上支払明細F_合算元.計7回数,
					A_日別売上支払明細F.計7金額 = A_日別売上支払明細F.計7金額 + A_日別売上支払明細F_合算元.計7金額,
					A_日別売上支払明細F.計8回数 = A_日別売上支払明細F.計8回数 + A_日別売上支払明細F_合算元.計8回数,
					A_日別売上支払明細F.計8金額 = A_日別売上支払明細F.計8金額 + A_日別売上支払明細F_合算元.計8金額,
					A_日別売上支払明細F.計9回数 = A_日別売上支払明細F.計9回数 + A_日別売上支払明細F_合算元.計9回数,
					A_日別売上支払明細F.計9金額 = A_日別売上支払明細F.計9金額 + A_日別売上支払明細F_合算元.計9金額,
					A_日別売上支払明細F.計10回数 = A_日別売上支払明細F.計10回数 + A_日別売上支払明細F_合算元.計10回数,
					A_日別売上支払明細F.計10金額 = A_日別売上支払明細F.計10金額 + A_日別売上支払明細F_合算元.計10金額,
					A_日別売上支払明細F.計11回数 = A_日別売上支払明細F.計11回数 + A_日別売上支払明細F_合算元.計11回数,
					A_日別売上支払明細F.計11金額 = A_日別売上支払明細F.計11金額 + A_日別売上支払明細F_合算元.計11金額,
					A_日別売上支払明細F.計12回数 = A_日別売上支払明細F.計12回数 + A_日別売上支払明細F_合算元.計12回数,
					A_日別売上支払明細F.計12金額 = A_日別売上支払明細F.計12金額 + A_日別売上支払明細F_合算元.計12金額,
					A_日別売上支払明細F.計13回数 = A_日別売上支払明細F.計13回数 + A_日別売上支払明細F_合算元.計13回数,
					A_日別売上支払明細F.計13金額 = A_日別売上支払明細F.計13金額 + A_日別売上支払明細F_合算元.計13金額,
					A_日別売上支払明細F.計14回数 = A_日別売上支払明細F.計14回数 + A_日別売上支払明細F_合算元.計14回数,
					A_日別売上支払明細F.計14金額 = A_日別売上支払明細F.計14金額 + A_日別売上支払明細F_合算元.計14金額,
					A_日別売上支払明細F.計15回数 = A_日別売上支払明細F.計15回数 + A_日別売上支払明細F_合算元.計15回数,
					A_日別売上支払明細F.計15金額 = A_日別売上支払明細F.計15金額 + A_日別売上支払明細F_合算元.計15金額,
					A_日別売上支払明細F.計16回数 = A_日別売上支払明細F.計16回数 + A_日別売上支払明細F_合算元.計16回数,
					A_日別売上支払明細F.計16金額 = A_日別売上支払明細F.計16金額 + A_日別売上支払明細F_合算元.計16金額,
					A_日別売上支払明細F.計17回数 = A_日別売上支払明細F.計17回数 + A_日別売上支払明細F_合算元.計17回数,
					A_日別売上支払明細F.計17金額 = A_日別売上支払明細F.計17金額 + A_日別売上支払明細F_合算元.計17金額,
					A_日別売上支払明細F.計18回数 = A_日別売上支払明細F.計18回数 + A_日別売上支払明細F_合算元.計18回数,
					A_日別売上支払明細F.計18金額 = A_日別売上支払明細F.計18金額 + A_日別売上支払明細F_合算元.計18金額,
					A_日別売上支払明細F.計19回数 = A_日別売上支払明細F.計19回数 + A_日別売上支払明細F_合算元.計19回数,
					A_日別売上支払明細F.計19金額 = A_日別売上支払明細F.計19金額 + A_日別売上支払明細F_合算元.計19金額,
					A_日別売上支払明細F.計20回数 = A_日別売上支払明細F.計20回数 + A_日別売上支払明細F_合算元.計20回数,
					A_日別売上支払明細F.計20金額 = A_日別売上支払明細F.計20金額 + A_日別売上支払明細F_合算元.計20金額,
					A_日別売上支払明細F.計21回数 = A_日別売上支払明細F.計21回数 + A_日別売上支払明細F_合算元.計21回数,
					A_日別売上支払明細F.計21金額 = A_日別売上支払明細F.計21金額 + A_日別売上支払明細F_合算元.計21金額,
					A_日別売上支払明細F.ﾕｰｻﾞID = @UserID,
					A_日別売上支払明細F.更新日付 = @varSysDate
				FROM A_日別売上支払明細F
				INNER JOIN (
							SELECT	A_日別売上支払明細F.企業CD, A_日別売上支払明細F.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別売上支払明細F.計0回数) 計0回数, SUM(A_日別売上支払明細F.計0金額) 計0金額, SUM(A_日別売上支払明細F.計1回数) 計1回数, SUM(A_日別売上支払明細F.計1金額) 計1金額, 
									SUM(A_日別売上支払明細F.計2回数) 計2回数, SUM(A_日別売上支払明細F.計2金額) 計2金額, SUM(A_日別売上支払明細F.計3回数) 計3回数, SUM(A_日別売上支払明細F.計3金額) 計3金額, 
									SUM(A_日別売上支払明細F.計4回数) 計4回数, SUM(A_日別売上支払明細F.計4金額) 計4金額, SUM(A_日別売上支払明細F.計5回数) 計5回数, SUM(A_日別売上支払明細F.計5金額) 計5金額, 
									SUM(A_日別売上支払明細F.計6回数) 計6回数, SUM(A_日別売上支払明細F.計6金額) 計6金額, SUM(A_日別売上支払明細F.計7回数) 計7回数, SUM(A_日別売上支払明細F.計7金額) 計7金額, 
									SUM(A_日別売上支払明細F.計8回数) 計8回数, SUM(A_日別売上支払明細F.計8金額) 計8金額, SUM(A_日別売上支払明細F.計9回数) 計9回数, SUM(A_日別売上支払明細F.計9金額) 計9金額, 
									SUM(A_日別売上支払明細F.計10回数) 計10回数, SUM(A_日別売上支払明細F.計10金額) 計10金額, SUM(A_日別売上支払明細F.計11回数) 計11回数, SUM(A_日別売上支払明細F.計11金額) 計11金額, 
									SUM(A_日別売上支払明細F.計12回数) 計12回数, SUM(A_日別売上支払明細F.計12金額) 計12金額, SUM(A_日別売上支払明細F.計13回数) 計13回数, SUM(A_日別売上支払明細F.計13金額) 計13金額, 
									SUM(A_日別売上支払明細F.計14回数) 計14回数, SUM(A_日別売上支払明細F.計14金額) 計14金額, SUM(A_日別売上支払明細F.計15回数) 計15回数, SUM(A_日別売上支払明細F.計15金額) 計15金額, 
									SUM(A_日別売上支払明細F.計16回数) 計16回数, SUM(A_日別売上支払明細F.計16金額) 計16金額, SUM(A_日別売上支払明細F.計17回数) 計17回数, SUM(A_日別売上支払明細F.計17金額) 計17金額, 
									SUM(A_日別売上支払明細F.計18回数) 計18回数, SUM(A_日別売上支払明細F.計18金額) 計18金額, SUM(A_日別売上支払明細F.計19回数) 計19回数, SUM(A_日別売上支払明細F.計19金額) 計19金額, 
									SUM(A_日別売上支払明細F.計20回数) 計20回数, SUM(A_日別売上支払明細F.計20金額) 計20金額, SUM(A_日別売上支払明細F.計21回数) 計21回数, SUM(A_日別売上支払明細F.計21金額) 計21金額 
							FROM A_日別売上支払明細F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上支払明細F.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上支払明細F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上支払明細F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別売上支払明細F.企業CD = @numcKigyoCd and A_日別売上支払明細F.店舗CD = @numcTenpoCd
							GROUP BY A_日別売上支払明細F.企業CD, A_日別売上支払明細F.店舗CD, WAK_履歴F.新売上日
						) A_日別売上支払明細F_合算元
					ON A_日別売上支払明細F.企業CD = A_日別売上支払明細F_合算元.企業CD 
					AND A_日別売上支払明細F.店舗CD = A_日別売上支払明細F_合算元.店舗CD
					AND A_日別売上支払明細F.売上日 = A_日別売上支払明細F_合算元.売上日
				WHERE A_日別売上支払明細F.企業CD = @numcKigyoCd AND A_日別売上支払明細F.店舗CD = @numcTenpoCd

			END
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
		-- 【A_日別値引明細F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別値引明細F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別値引明細F
					SELECT	A_日別値引明細F.企業CD, A_日別値引明細F.店舗CD, A_日別値引明細F.売上日,  
							A_日別値引明細F.単品値引回数, A_日別値引明細F.単品値引金額, A_日別値引明細F.値引1回数, A_日別値引明細F.値引1金額, 
							A_日別値引明細F.値引2回数, A_日別値引明細F.値引2金額, A_日別値引明細F.値引3回数, A_日別値引明細F.値引3金額, 
							A_日別値引明細F.値引4回数, A_日別値引明細F.値引4金額, A_日別値引明細F.値引5回数, A_日別値引明細F.値引5金額, 
							A_日別値引明細F.値引6回数, A_日別値引明細F.値引6金額, A_日別値引明細F.値引7回数, A_日別値引明細F.値引7金額, 
							A_日別値引明細F.値引8回数, A_日別値引明細F.値引8金額, A_日別値引明細F.値引9回数, A_日別値引明細F.値引9金額, 
							A_日別値引明細F.値引10回数, A_日別値引明細F.値引10金額, A_日別値引明細F.値引11回数, A_日別値引明細F.値引11金額, 
							A_日別値引明細F.値引12回数, A_日別値引明細F.値引12金額, A_日別値引明細F.値引13回数, A_日別値引明細F.値引13金額, 
							A_日別値引明細F.値引14回数, A_日別値引明細F.値引14金額, A_日別値引明細F.値引15回数, A_日別値引明細F.値引15金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別値引明細F.企業CD, A_日別値引明細F.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別値引明細F.単品値引回数) 単品値引回数, SUM(A_日別値引明細F.単品値引金額) 単品値引金額, SUM(A_日別値引明細F.値引1回数) 値引1回数, SUM(A_日別値引明細F.値引1金額) 値引1金額, 
									SUM(A_日別値引明細F.値引2回数) 値引2回数, SUM(A_日別値引明細F.値引2金額) 値引2金額, SUM(A_日別値引明細F.値引3回数) 値引3回数, SUM(A_日別値引明細F.値引3金額) 値引3金額, 
									SUM(A_日別値引明細F.値引4回数) 値引4回数, SUM(A_日別値引明細F.値引4金額) 値引4金額, SUM(A_日別値引明細F.値引5回数) 値引5回数, SUM(A_日別値引明細F.値引5金額) 値引5金額, 
									SUM(A_日別値引明細F.値引6回数) 値引6回数, SUM(A_日別値引明細F.値引6金額) 値引6金額, SUM(A_日別値引明細F.値引7回数) 値引7回数, SUM(A_日別値引明細F.値引7金額) 値引7金額, 
									SUM(A_日別値引明細F.値引8回数) 値引8回数, SUM(A_日別値引明細F.値引8金額) 値引8金額, SUM(A_日別値引明細F.値引9回数) 値引9回数, SUM(A_日別値引明細F.値引9金額) 値引9金額, 
									SUM(A_日別値引明細F.値引10回数) 値引10回数, SUM(A_日別値引明細F.値引10金額) 値引10金額, SUM(A_日別値引明細F.値引11回数) 値引11回数, SUM(A_日別値引明細F.値引11金額) 値引11金額, 
									SUM(A_日別値引明細F.値引12回数) 値引12回数, SUM(A_日別値引明細F.値引12金額) 値引12金額, SUM(A_日別値引明細F.値引13回数) 値引13回数, SUM(A_日別値引明細F.値引13金額) 値引13金額, 
									SUM(A_日別値引明細F.値引14回数) 値引14回数, SUM(A_日別値引明細F.値引14金額) 値引14金額, SUM(A_日別値引明細F.値引15回数) 値引15回数, SUM(A_日別値引明細F.値引15金額) 値引15金額
							FROM A_日別値引明細F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別値引明細F.企業CD
								AND WAK_履歴F.店舗CD = A_日別値引明細F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別値引明細F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別値引明細F.企業CD = @numcKigyoCd and A_日別値引明細F.店舗CD = @numcTenpoCd
							GROUP BY A_日別値引明細F.企業CD, A_日別値引明細F.店舗CD, WAK_履歴F.新売上日
						) A_日別値引明細F
					WHERE A_日別値引明細F.企業CD = @numcKigyoCd AND A_日別値引明細F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別値引明細F SET 
					A_日別値引明細F.単品値引回数 = A_日別値引明細F.単品値引回数 + A_日別値引明細F_合算元.単品値引回数,
					A_日別値引明細F.単品値引金額 = A_日別値引明細F.単品値引金額 + A_日別値引明細F_合算元.単品値引金額,
					A_日別値引明細F.値引1回数 = A_日別値引明細F.値引1回数 + A_日別値引明細F_合算元.値引1回数,
					A_日別値引明細F.値引1金額 = A_日別値引明細F.値引1金額 + A_日別値引明細F_合算元.値引1金額,
					A_日別値引明細F.値引2回数 = A_日別値引明細F.値引2回数 + A_日別値引明細F_合算元.値引2回数,
					A_日別値引明細F.値引2金額 = A_日別値引明細F.値引2金額 + A_日別値引明細F_合算元.値引2金額,
					A_日別値引明細F.値引3回数 = A_日別値引明細F.値引3回数 + A_日別値引明細F_合算元.値引3回数,
					A_日別値引明細F.値引3金額 = A_日別値引明細F.値引3金額 + A_日別値引明細F_合算元.値引3金額,
					A_日別値引明細F.値引4回数 = A_日別値引明細F.値引4回数 + A_日別値引明細F_合算元.値引4回数,
					A_日別値引明細F.値引4金額 = A_日別値引明細F.値引4金額 + A_日別値引明細F_合算元.値引4金額,
					A_日別値引明細F.値引5回数 = A_日別値引明細F.値引5回数 + A_日別値引明細F_合算元.値引5回数,
					A_日別値引明細F.値引5金額 = A_日別値引明細F.値引5金額 + A_日別値引明細F_合算元.値引5金額,
					A_日別値引明細F.値引6回数 = A_日別値引明細F.値引6回数 + A_日別値引明細F_合算元.値引6回数,
					A_日別値引明細F.値引6金額 = A_日別値引明細F.値引6金額 + A_日別値引明細F_合算元.値引6金額,
					A_日別値引明細F.値引7回数 = A_日別値引明細F.値引7回数 + A_日別値引明細F_合算元.値引7回数,
					A_日別値引明細F.値引7金額 = A_日別値引明細F.値引7金額 + A_日別値引明細F_合算元.値引7金額,
					A_日別値引明細F.値引8回数 = A_日別値引明細F.値引8回数 + A_日別値引明細F_合算元.値引8回数,
					A_日別値引明細F.値引8金額 = A_日別値引明細F.値引8金額 + A_日別値引明細F_合算元.値引8金額,
					A_日別値引明細F.値引9回数 = A_日別値引明細F.値引9回数 + A_日別値引明細F_合算元.値引9回数,
					A_日別値引明細F.値引9金額 = A_日別値引明細F.値引9金額 + A_日別値引明細F_合算元.値引9金額,
					A_日別値引明細F.値引10回数 = A_日別値引明細F.値引10回数 + A_日別値引明細F_合算元.値引10回数,
					A_日別値引明細F.値引10金額 = A_日別値引明細F.値引10金額 + A_日別値引明細F_合算元.値引10金額,
					A_日別値引明細F.値引11回数 = A_日別値引明細F.値引11回数 + A_日別値引明細F_合算元.値引11回数,
					A_日別値引明細F.値引11金額 = A_日別値引明細F.値引11金額 + A_日別値引明細F_合算元.値引11金額,
					A_日別値引明細F.値引12回数 = A_日別値引明細F.値引12回数 + A_日別値引明細F_合算元.値引12回数,
					A_日別値引明細F.値引12金額 = A_日別値引明細F.値引12金額 + A_日別値引明細F_合算元.値引12金額,
					A_日別値引明細F.値引13回数 = A_日別値引明細F.値引13回数 + A_日別値引明細F_合算元.値引13回数,
					A_日別値引明細F.値引13金額 = A_日別値引明細F.値引13金額 + A_日別値引明細F_合算元.値引13金額,
					A_日別値引明細F.値引14回数 = A_日別値引明細F.値引14回数 + A_日別値引明細F_合算元.値引14回数,
					A_日別値引明細F.値引14金額 = A_日別値引明細F.値引14金額 + A_日別値引明細F_合算元.値引14金額,
					A_日別値引明細F.値引15回数 = A_日別値引明細F.値引15回数 + A_日別値引明細F_合算元.値引15回数,
					A_日別値引明細F.値引15金額 = A_日別値引明細F.値引15金額 + A_日別値引明細F_合算元.値引15金額,
					A_日別値引明細F.ﾕｰｻﾞID = @UserID,
					A_日別値引明細F.更新日付 = @varSysDate
				FROM A_日別値引明細F
				INNER JOIN (
							SELECT	A_日別値引明細F.企業CD, A_日別値引明細F.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別値引明細F.単品値引回数) 単品値引回数, SUM(A_日別値引明細F.単品値引金額) 単品値引金額, SUM(A_日別値引明細F.値引1回数) 値引1回数, SUM(A_日別値引明細F.値引1金額) 値引1金額, 
									SUM(A_日別値引明細F.値引2回数) 値引2回数, SUM(A_日別値引明細F.値引2金額) 値引2金額, SUM(A_日別値引明細F.値引3回数) 値引3回数, SUM(A_日別値引明細F.値引3金額) 値引3金額, 
									SUM(A_日別値引明細F.値引4回数) 値引4回数, SUM(A_日別値引明細F.値引4金額) 値引4金額, SUM(A_日別値引明細F.値引5回数) 値引5回数, SUM(A_日別値引明細F.値引5金額) 値引5金額, 
									SUM(A_日別値引明細F.値引6回数) 値引6回数, SUM(A_日別値引明細F.値引6金額) 値引6金額, SUM(A_日別値引明細F.値引7回数) 値引7回数, SUM(A_日別値引明細F.値引7金額) 値引7金額, 
									SUM(A_日別値引明細F.値引8回数) 値引8回数, SUM(A_日別値引明細F.値引8金額) 値引8金額, SUM(A_日別値引明細F.値引9回数) 値引9回数, SUM(A_日別値引明細F.値引9金額) 値引9金額, 
									SUM(A_日別値引明細F.値引10回数) 値引10回数, SUM(A_日別値引明細F.値引10金額) 値引10金額, SUM(A_日別値引明細F.値引11回数) 値引11回数, SUM(A_日別値引明細F.値引11金額) 値引11金額, 
									SUM(A_日別値引明細F.値引12回数) 値引12回数, SUM(A_日別値引明細F.値引12金額) 値引12金額, SUM(A_日別値引明細F.値引13回数) 値引13回数, SUM(A_日別値引明細F.値引13金額) 値引13金額, 
									SUM(A_日別値引明細F.値引14回数) 値引14回数, SUM(A_日別値引明細F.値引14金額) 値引14金額, SUM(A_日別値引明細F.値引15回数) 値引15回数, SUM(A_日別値引明細F.値引15金額) 値引15金額
							FROM A_日別値引明細F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別値引明細F.企業CD
								AND WAK_履歴F.店舗CD = A_日別値引明細F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別値引明細F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別値引明細F.企業CD = @numcKigyoCd and A_日別値引明細F.店舗CD = @numcTenpoCd
							GROUP BY A_日別値引明細F.企業CD, A_日別値引明細F.店舗CD, WAK_履歴F.新売上日
						) A_日別値引明細F_合算元
					ON A_日別値引明細F.企業CD = A_日別値引明細F_合算元.企業CD 
					AND A_日別値引明細F.店舗CD = A_日別値引明細F_合算元.店舗CD
					AND A_日別値引明細F.売上日 = A_日別値引明細F_合算元.売上日
				WHERE A_日別値引明細F.企業CD = @numcKigyoCd AND A_日別値引明細F.店舗CD = @numcTenpoCd

			END
		IF @@error <> 0 GOTO Error_Back

		-- １７）
		-- 【A_ｴﾗｰ日別ﾒﾆｭｰF】 合算
		--	①-1存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_ｴﾗｰ日別ﾒﾆｭｰF
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	①-2確認ﾌﾗｸﾞ取得
		--	対象のﾃﾞｰﾀに確認ﾌﾗｸﾞ<>1のﾃﾞｰﾀが1件でもあれば未確認(確認ﾌﾗｸﾞ=0)とする
		SELECT @intFlg = COUNT(*) 
		FROM A_ｴﾗｰ日別ﾒﾆｭｰF
		WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
				and (A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = @strcNewYmd
						or A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 in (
								SELECT 旧売上日 from WAK_履歴F
									WHERE WAK_履歴F.企業CD = @numcKigyoCd
										AND WAK_履歴F.店舗CD = @numcTenpoCd
										AND WAK_履歴F.新売上日 = @strcNewYmd
										AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
										AND WAK_履歴F.SESSIONID = @WkSessionId
										AND WAK_履歴F.作成日時 = @strcUpdCheckTime) 
					)
				and (確認ﾌﾗｸﾞ<>1 or 確認ﾌﾗｸﾞ is null)
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_ｴﾗｰ日別ﾒﾆｭｰF
					SELECT	A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, A_ｴﾗｰ日別ﾒﾆｭｰF.売上日, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.数量, A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価, A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額, CASE WHEN @intFlg = 0 THEN 1 ELSE 0 END 確認ﾌﾗｸﾞ, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 売上日, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
									SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.数量) 数量, A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価, 
									SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額) 売価金額, SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額) 原価金額
							FROM A_ｴﾗｰ日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_ｴﾗｰ日別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
							GROUP BY A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価 
						) A_ｴﾗｰ日別ﾒﾆｭｰF
					WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_ｴﾗｰ日別ﾒﾆｭｰF SET 
					A_ｴﾗｰ日別ﾒﾆｭｰF.数量 = A_ｴﾗｰ日別ﾒﾆｭｰF.数量 + A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.数量,
					A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額 = A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額 + A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.売価金額,
					A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額 = A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額 + A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.原価金額,
					A_ｴﾗｰ日別ﾒﾆｭｰF.確認ﾌﾗｸﾞ = CASE WHEN @intFlg = 0 THEN 1 ELSE 0 END, 
					A_ｴﾗｰ日別ﾒﾆｭｰF.ﾕｰｻﾞID = @UserID,
					A_ｴﾗｰ日別ﾒﾆｭｰF.更新日付 = @varSysDate
				FROM A_ｴﾗｰ日別ﾒﾆｭｰF
				INNER JOIN (
							SELECT	A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 売上日, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価, 
									SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.数量) 数量, SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額) 売価金額, SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額) 原価金額
							FROM A_ｴﾗｰ日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_ｴﾗｰ日別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
							GROUP BY A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価 
						) A_ｴﾗｰ日別ﾒﾆｭｰF_合算元
					ON A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.企業CD 
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.店舗CD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.売上日
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.ﾒﾆｭｰ部門CD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.ﾒﾆｭｰCD
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.ﾒﾆｭｰ部門名称
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.ﾒﾆｭｰ名称
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.売価 = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.売価
					AND A_ｴﾗｰ日別ﾒﾆｭｰF.原価 = A_ｴﾗｰ日別ﾒﾆｭｰF_合算元.原価
				WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_ｴﾗｰ日別ﾒﾆｭｰF
					SELECT	A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, A_ｴﾗｰ日別ﾒﾆｭｰF.売上日, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.数量, A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価, A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額, 
							A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額, CASE WHEN @intFlg = 0 THEN 1 ELSE 0 END 確認ﾌﾗｸﾞ, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日 売上日, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価, 
									SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.数量) 数量, SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.売価金額) 売価金額, SUM(A_ｴﾗｰ日別ﾒﾆｭｰF.原価金額) 原価金額
							FROM A_ｴﾗｰ日別ﾒﾆｭｰF
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
								AND WAK_履歴F.店舗CD = A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
								AND WAK_履歴F.旧売上日 = A_ｴﾗｰ日別ﾒﾆｭｰF.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
							GROUP BY A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD, A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_履歴F.新売上日, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称, A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称, 
									A_ｴﾗｰ日別ﾒﾆｭｰF.売価, A_ｴﾗｰ日別ﾒﾆｭｰF.原価 
						) A_ｴﾗｰ日別ﾒﾆｭｰF
					WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd AND A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_ｴﾗｰ日別ﾒﾆｭｰF A_ｴﾗｰ日別ﾒﾆｭｰF_合算先 
							WHERE A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.企業CD = A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD 
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.店舗CD = A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD 
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.売上日 = A_ｴﾗｰ日別ﾒﾆｭｰF.売上日
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.ﾒﾆｭｰ部門CD = A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.ﾒﾆｭｰCD = A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 = A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.ﾒﾆｭｰ部門名称 = A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.ﾒﾆｭｰ名称 = A_ｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ名称
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.売価 = A_ｴﾗｰ日別ﾒﾆｭｰF.売価
							AND A_ｴﾗｰ日別ﾒﾆｭｰF_合算先.原価 = A_ｴﾗｰ日別ﾒﾆｭｰF.原価
						)
			END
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
		-- 【A_日別売上支払明細F2】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別売上支払明細F2
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別売上支払明細F2
					SELECT	A_日別売上支払明細F2.企業CD, A_日別売上支払明細F2.店舗CD, A_日別売上支払明細F2.売上日, 
							A_日別売上支払明細F2.計22回数, A_日別売上支払明細F2.計22金額, A_日別売上支払明細F2.計23回数, A_日別売上支払明細F2.計23金額, 
							A_日別売上支払明細F2.計24回数, A_日別売上支払明細F2.計24金額, A_日別売上支払明細F2.計25回数, A_日別売上支払明細F2.計25金額, 
							A_日別売上支払明細F2.計26回数, A_日別売上支払明細F2.計26金額, A_日別売上支払明細F2.計27回数, A_日別売上支払明細F2.計27金額, 
							A_日別売上支払明細F2.計28回数, A_日別売上支払明細F2.計28金額, A_日別売上支払明細F2.計29回数, A_日別売上支払明細F2.計29金額, 
							A_日別売上支払明細F2.計30回数, A_日別売上支払明細F2.計30金額, A_日別売上支払明細F2.計31回数, A_日別売上支払明細F2.計31金額, 
							A_日別売上支払明細F2.計32回数, A_日別売上支払明細F2.計32金額, A_日別売上支払明細F2.計33回数, A_日別売上支払明細F2.計33金額, 
							A_日別売上支払明細F2.計34回数, A_日別売上支払明細F2.計34金額, A_日別売上支払明細F2.計35回数, A_日別売上支払明細F2.計35金額, 
							A_日別売上支払明細F2.計36回数, A_日別売上支払明細F2.計36金額, A_日別売上支払明細F2.計37回数, A_日別売上支払明細F2.計37金額, 
							A_日別売上支払明細F2.計38回数, A_日別売上支払明細F2.計38金額, A_日別売上支払明細F2.計39回数, A_日別売上支払明細F2.計39金額, 
							A_日別売上支払明細F2.計40回数, A_日別売上支払明細F2.計40金額, A_日別売上支払明細F2.計41回数, A_日別売上支払明細F2.計41金額, 
							A_日別売上支払明細F2.計42回数, A_日別売上支払明細F2.計42金額, A_日別売上支払明細F2.計43回数, A_日別売上支払明細F2.計43金額, 
							A_日別売上支払明細F2.計44回数, A_日別売上支払明細F2.計44金額, A_日別売上支払明細F2.計45回数, A_日別売上支払明細F2.計45金額, 
							A_日別売上支払明細F2.計46回数, A_日別売上支払明細F2.計46金額, A_日別売上支払明細F2.計47回数, A_日別売上支払明細F2.計47金額, 
							A_日別売上支払明細F2.計48回数, A_日別売上支払明細F2.計48金額, A_日別売上支払明細F2.計49回数, A_日別売上支払明細F2.計49金額, 
							A_日別売上支払明細F2.計50回数, A_日別売上支払明細F2.計50金額, A_日別売上支払明細F2.計51回数, A_日別売上支払明細F2.計51金額, 
							A_日別売上支払明細F2.計52回数, A_日別売上支払明細F2.計52金額, A_日別売上支払明細F2.計53回数, A_日別売上支払明細F2.計53金額, 
							A_日別売上支払明細F2.計54回数, A_日別売上支払明細F2.計54金額, A_日別売上支払明細F2.計55回数, A_日別売上支払明細F2.計55金額, 
							A_日別売上支払明細F2.計56回数, A_日別売上支払明細F2.計56金額, A_日別売上支払明細F2.計57回数, A_日別売上支払明細F2.計57金額, 
							A_日別売上支払明細F2.計58回数, A_日別売上支払明細F2.計58金額, A_日別売上支払明細F2.計59回数, A_日別売上支払明細F2.計59金額, 
							A_日別売上支払明細F2.計60回数, A_日別売上支払明細F2.計60金額, A_日別売上支払明細F2.計61回数, A_日別売上支払明細F2.計61金額, 
							A_日別売上支払明細F2.計62回数, A_日別売上支払明細F2.計62金額, A_日別売上支払明細F2.計63回数, A_日別売上支払明細F2.計63金額, 
							A_日別売上支払明細F2.計64回数, A_日別売上支払明細F2.計64金額, A_日別売上支払明細F2.計65回数, A_日別売上支払明細F2.計65金額, 
							A_日別売上支払明細F2.計66回数, A_日別売上支払明細F2.計66金額, A_日別売上支払明細F2.計67回数, A_日別売上支払明細F2.計67金額, 
							A_日別売上支払明細F2.計68回数, A_日別売上支払明細F2.計68金額, A_日別売上支払明細F2.計69回数, A_日別売上支払明細F2.計69金額, 
							A_日別売上支払明細F2.計70回数, A_日別売上支払明細F2.計70金額, A_日別売上支払明細F2.計71回数, A_日別売上支払明細F2.計71金額, 
							A_日別売上支払明細F2.計72回数, A_日別売上支払明細F2.計72金額, A_日別売上支払明細F2.計73回数, A_日別売上支払明細F2.計73金額, 
							A_日別売上支払明細F2.計74回数, A_日別売上支払明細F2.計74金額, A_日別売上支払明細F2.計75回数, A_日別売上支払明細F2.計75金額, 
							A_日別売上支払明細F2.計76回数, A_日別売上支払明細F2.計76金額, A_日別売上支払明細F2.計77回数, A_日別売上支払明細F2.計77金額, 
							A_日別売上支払明細F2.計78回数, A_日別売上支払明細F2.計78金額, A_日別売上支払明細F2.計79回数, A_日別売上支払明細F2.計79金額, 
							A_日別売上支払明細F2.計80回数, A_日別売上支払明細F2.計80金額, A_日別売上支払明細F2.計81回数, A_日別売上支払明細F2.計81金額, 
							A_日別売上支払明細F2.計82回数, A_日別売上支払明細F2.計82金額, A_日別売上支払明細F2.計83回数, A_日別売上支払明細F2.計83金額, 
							A_日別売上支払明細F2.計84回数, A_日別売上支払明細F2.計84金額, A_日別売上支払明細F2.計85回数, A_日別売上支払明細F2.計85金額, 
							A_日別売上支払明細F2.計86回数, A_日別売上支払明細F2.計86金額, A_日別売上支払明細F2.計87回数, A_日別売上支払明細F2.計87金額, 
							A_日別売上支払明細F2.計88回数, A_日別売上支払明細F2.計88金額, A_日別売上支払明細F2.計89回数, A_日別売上支払明細F2.計89金額, 
							A_日別売上支払明細F2.計90回数, A_日別売上支払明細F2.計90金額, A_日別売上支払明細F2.計91回数, A_日別売上支払明細F2.計91金額, 
							A_日別売上支払明細F2.計92回数, A_日別売上支払明細F2.計92金額, A_日別売上支払明細F2.計93回数, A_日別売上支払明細F2.計93金額, 
							A_日別売上支払明細F2.計94回数, A_日別売上支払明細F2.計94金額, A_日別売上支払明細F2.計95回数, A_日別売上支払明細F2.計95金額, 
							A_日別売上支払明細F2.計96回数, A_日別売上支払明細F2.計96金額, A_日別売上支払明細F2.計97回数, A_日別売上支払明細F2.計97金額, 
							A_日別売上支払明細F2.計98回数, A_日別売上支払明細F2.計98金額, A_日別売上支払明細F2.計99回数, A_日別売上支払明細F2.計99金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別売上支払明細F2.企業CD, A_日別売上支払明細F2.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別売上支払明細F2.計22回数) 計22回数, SUM(A_日別売上支払明細F2.計22金額) 計22金額, SUM(A_日別売上支払明細F2.計23回数) 計23回数, SUM(A_日別売上支払明細F2.計23金額) 計23金額, 
									SUM(A_日別売上支払明細F2.計24回数) 計24回数, SUM(A_日別売上支払明細F2.計24金額) 計24金額, SUM(A_日別売上支払明細F2.計25回数) 計25回数, SUM(A_日別売上支払明細F2.計25金額) 計25金額, 
									SUM(A_日別売上支払明細F2.計26回数) 計26回数, SUM(A_日別売上支払明細F2.計26金額) 計26金額, SUM(A_日別売上支払明細F2.計27回数) 計27回数, SUM(A_日別売上支払明細F2.計27金額) 計27金額, 
									SUM(A_日別売上支払明細F2.計28回数) 計28回数, SUM(A_日別売上支払明細F2.計28金額) 計28金額, SUM(A_日別売上支払明細F2.計29回数) 計29回数, SUM(A_日別売上支払明細F2.計29金額) 計29金額, 
									SUM(A_日別売上支払明細F2.計30回数) 計30回数, SUM(A_日別売上支払明細F2.計30金額) 計30金額, SUM(A_日別売上支払明細F2.計31回数) 計31回数, SUM(A_日別売上支払明細F2.計31金額) 計31金額, 
									SUM(A_日別売上支払明細F2.計32回数) 計32回数, SUM(A_日別売上支払明細F2.計32金額) 計32金額, SUM(A_日別売上支払明細F2.計33回数) 計33回数, SUM(A_日別売上支払明細F2.計33金額) 計33金額, 
									SUM(A_日別売上支払明細F2.計34回数) 計34回数, SUM(A_日別売上支払明細F2.計34金額) 計34金額, SUM(A_日別売上支払明細F2.計35回数) 計35回数, SUM(A_日別売上支払明細F2.計35金額) 計35金額, 
									SUM(A_日別売上支払明細F2.計36回数) 計36回数, SUM(A_日別売上支払明細F2.計36金額) 計36金額, SUM(A_日別売上支払明細F2.計37回数) 計37回数, SUM(A_日別売上支払明細F2.計37金額) 計37金額, 
									SUM(A_日別売上支払明細F2.計38回数) 計38回数, SUM(A_日別売上支払明細F2.計38金額) 計38金額, SUM(A_日別売上支払明細F2.計39回数) 計39回数, SUM(A_日別売上支払明細F2.計39金額) 計39金額, 
									SUM(A_日別売上支払明細F2.計40回数) 計40回数, SUM(A_日別売上支払明細F2.計40金額) 計40金額, SUM(A_日別売上支払明細F2.計41回数) 計41回数, SUM(A_日別売上支払明細F2.計41金額) 計41金額, 
									SUM(A_日別売上支払明細F2.計42回数) 計42回数, SUM(A_日別売上支払明細F2.計42金額) 計42金額, SUM(A_日別売上支払明細F2.計43回数) 計43回数, SUM(A_日別売上支払明細F2.計43金額) 計43金額, 
									SUM(A_日別売上支払明細F2.計44回数) 計44回数, SUM(A_日別売上支払明細F2.計44金額) 計44金額, SUM(A_日別売上支払明細F2.計45回数) 計45回数, SUM(A_日別売上支払明細F2.計45金額) 計45金額, 
									SUM(A_日別売上支払明細F2.計46回数) 計46回数, SUM(A_日別売上支払明細F2.計46金額) 計46金額, SUM(A_日別売上支払明細F2.計47回数) 計47回数, SUM(A_日別売上支払明細F2.計47金額) 計47金額, 
									SUM(A_日別売上支払明細F2.計48回数) 計48回数, SUM(A_日別売上支払明細F2.計48金額) 計48金額, SUM(A_日別売上支払明細F2.計49回数) 計49回数, SUM(A_日別売上支払明細F2.計49金額) 計49金額, 
									SUM(A_日別売上支払明細F2.計50回数) 計50回数, SUM(A_日別売上支払明細F2.計50金額) 計50金額, SUM(A_日別売上支払明細F2.計51回数) 計51回数, SUM(A_日別売上支払明細F2.計51金額) 計51金額, 
									SUM(A_日別売上支払明細F2.計52回数) 計52回数, SUM(A_日別売上支払明細F2.計52金額) 計52金額, SUM(A_日別売上支払明細F2.計53回数) 計53回数, SUM(A_日別売上支払明細F2.計53金額) 計53金額, 
									SUM(A_日別売上支払明細F2.計54回数) 計54回数, SUM(A_日別売上支払明細F2.計54金額) 計54金額, SUM(A_日別売上支払明細F2.計55回数) 計55回数, SUM(A_日別売上支払明細F2.計55金額) 計55金額, 
									SUM(A_日別売上支払明細F2.計56回数) 計56回数, SUM(A_日別売上支払明細F2.計56金額) 計56金額, SUM(A_日別売上支払明細F2.計57回数) 計57回数, SUM(A_日別売上支払明細F2.計57金額) 計57金額, 
									SUM(A_日別売上支払明細F2.計58回数) 計58回数, SUM(A_日別売上支払明細F2.計58金額) 計58金額, SUM(A_日別売上支払明細F2.計59回数) 計59回数, SUM(A_日別売上支払明細F2.計59金額) 計59金額, 
									SUM(A_日別売上支払明細F2.計60回数) 計60回数, SUM(A_日別売上支払明細F2.計60金額) 計60金額, SUM(A_日別売上支払明細F2.計61回数) 計61回数, SUM(A_日別売上支払明細F2.計61金額) 計61金額, 
									SUM(A_日別売上支払明細F2.計62回数) 計62回数, SUM(A_日別売上支払明細F2.計62金額) 計62金額, SUM(A_日別売上支払明細F2.計63回数) 計63回数, SUM(A_日別売上支払明細F2.計63金額) 計63金額, 
									SUM(A_日別売上支払明細F2.計64回数) 計64回数, SUM(A_日別売上支払明細F2.計64金額) 計64金額, SUM(A_日別売上支払明細F2.計65回数) 計65回数, SUM(A_日別売上支払明細F2.計65金額) 計65金額, 
									SUM(A_日別売上支払明細F2.計66回数) 計66回数, SUM(A_日別売上支払明細F2.計66金額) 計66金額, SUM(A_日別売上支払明細F2.計67回数) 計67回数, SUM(A_日別売上支払明細F2.計67金額) 計67金額, 
									SUM(A_日別売上支払明細F2.計68回数) 計68回数, SUM(A_日別売上支払明細F2.計68金額) 計68金額, SUM(A_日別売上支払明細F2.計69回数) 計69回数, SUM(A_日別売上支払明細F2.計69金額) 計69金額, 
									SUM(A_日別売上支払明細F2.計70回数) 計70回数, SUM(A_日別売上支払明細F2.計70金額) 計70金額, SUM(A_日別売上支払明細F2.計71回数) 計71回数, SUM(A_日別売上支払明細F2.計71金額) 計71金額, 
									SUM(A_日別売上支払明細F2.計72回数) 計72回数, SUM(A_日別売上支払明細F2.計72金額) 計72金額, SUM(A_日別売上支払明細F2.計73回数) 計73回数, SUM(A_日別売上支払明細F2.計73金額) 計73金額, 
									SUM(A_日別売上支払明細F2.計74回数) 計74回数, SUM(A_日別売上支払明細F2.計74金額) 計74金額, SUM(A_日別売上支払明細F2.計75回数) 計75回数, SUM(A_日別売上支払明細F2.計75金額) 計75金額, 
									SUM(A_日別売上支払明細F2.計76回数) 計76回数, SUM(A_日別売上支払明細F2.計76金額) 計76金額, SUM(A_日別売上支払明細F2.計77回数) 計77回数, SUM(A_日別売上支払明細F2.計77金額) 計77金額, 
									SUM(A_日別売上支払明細F2.計78回数) 計78回数, SUM(A_日別売上支払明細F2.計78金額) 計78金額, SUM(A_日別売上支払明細F2.計79回数) 計79回数, SUM(A_日別売上支払明細F2.計79金額) 計79金額, 
									SUM(A_日別売上支払明細F2.計80回数) 計80回数, SUM(A_日別売上支払明細F2.計80金額) 計80金額, SUM(A_日別売上支払明細F2.計81回数) 計81回数, SUM(A_日別売上支払明細F2.計81金額) 計81金額, 
									SUM(A_日別売上支払明細F2.計82回数) 計82回数, SUM(A_日別売上支払明細F2.計82金額) 計82金額, SUM(A_日別売上支払明細F2.計83回数) 計83回数, SUM(A_日別売上支払明細F2.計83金額) 計83金額, 
									SUM(A_日別売上支払明細F2.計84回数) 計84回数, SUM(A_日別売上支払明細F2.計84金額) 計84金額, SUM(A_日別売上支払明細F2.計85回数) 計85回数, SUM(A_日別売上支払明細F2.計85金額) 計85金額, 
									SUM(A_日別売上支払明細F2.計86回数) 計86回数, SUM(A_日別売上支払明細F2.計86金額) 計86金額, SUM(A_日別売上支払明細F2.計87回数) 計87回数, SUM(A_日別売上支払明細F2.計87金額) 計87金額, 
									SUM(A_日別売上支払明細F2.計88回数) 計88回数, SUM(A_日別売上支払明細F2.計88金額) 計88金額, SUM(A_日別売上支払明細F2.計89回数) 計89回数, SUM(A_日別売上支払明細F2.計89金額) 計89金額, 
									SUM(A_日別売上支払明細F2.計90回数) 計90回数, SUM(A_日別売上支払明細F2.計90金額) 計90金額, SUM(A_日別売上支払明細F2.計91回数) 計91回数, SUM(A_日別売上支払明細F2.計91金額) 計91金額, 
									SUM(A_日別売上支払明細F2.計92回数) 計92回数, SUM(A_日別売上支払明細F2.計92金額) 計92金額, SUM(A_日別売上支払明細F2.計93回数) 計93回数, SUM(A_日別売上支払明細F2.計93金額) 計93金額, 
									SUM(A_日別売上支払明細F2.計94回数) 計94回数, SUM(A_日別売上支払明細F2.計94金額) 計94金額, SUM(A_日別売上支払明細F2.計95回数) 計95回数, SUM(A_日別売上支払明細F2.計95金額) 計95金額, 
									SUM(A_日別売上支払明細F2.計96回数) 計96回数, SUM(A_日別売上支払明細F2.計96金額) 計96金額, SUM(A_日別売上支払明細F2.計97回数) 計97回数, SUM(A_日別売上支払明細F2.計97金額) 計97金額, 
									SUM(A_日別売上支払明細F2.計98回数) 計98回数, SUM(A_日別売上支払明細F2.計98金額) 計98金額, SUM(A_日別売上支払明細F2.計99回数) 計99回数, SUM(A_日別売上支払明細F2.計99金額) 計99金額 
							FROM A_日別売上支払明細F2
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上支払明細F2.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上支払明細F2.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上支払明細F2.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別売上支払明細F2.企業CD = @numcKigyoCd and A_日別売上支払明細F2.店舗CD = @numcTenpoCd
							GROUP BY A_日別売上支払明細F2.企業CD, A_日別売上支払明細F2.店舗CD, WAK_履歴F.新売上日
						) A_日別売上支払明細F2
					WHERE A_日別売上支払明細F2.企業CD = @numcKigyoCd AND A_日別売上支払明細F2.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別売上支払明細F2 SET 
					A_日別売上支払明細F2.計22回数 = A_日別売上支払明細F2.計22回数 + A_日別売上支払明細F2_合算元.計22回数,
					A_日別売上支払明細F2.計22金額 = A_日別売上支払明細F2.計22金額 + A_日別売上支払明細F2_合算元.計22金額,
					A_日別売上支払明細F2.計23回数 = A_日別売上支払明細F2.計23回数 + A_日別売上支払明細F2_合算元.計23回数,
					A_日別売上支払明細F2.計23金額 = A_日別売上支払明細F2.計23金額 + A_日別売上支払明細F2_合算元.計23金額,
					A_日別売上支払明細F2.計24回数 = A_日別売上支払明細F2.計24回数 + A_日別売上支払明細F2_合算元.計24回数,
					A_日別売上支払明細F2.計24金額 = A_日別売上支払明細F2.計24金額 + A_日別売上支払明細F2_合算元.計24金額,
					A_日別売上支払明細F2.計25回数 = A_日別売上支払明細F2.計25回数 + A_日別売上支払明細F2_合算元.計25回数,
					A_日別売上支払明細F2.計25金額 = A_日別売上支払明細F2.計25金額 + A_日別売上支払明細F2_合算元.計25金額,
					A_日別売上支払明細F2.計26回数 = A_日別売上支払明細F2.計26回数 + A_日別売上支払明細F2_合算元.計26回数,
					A_日別売上支払明細F2.計26金額 = A_日別売上支払明細F2.計26金額 + A_日別売上支払明細F2_合算元.計26金額,
					A_日別売上支払明細F2.計27回数 = A_日別売上支払明細F2.計27回数 + A_日別売上支払明細F2_合算元.計27回数,
					A_日別売上支払明細F2.計27金額 = A_日別売上支払明細F2.計27金額 + A_日別売上支払明細F2_合算元.計27金額,
					A_日別売上支払明細F2.計28回数 = A_日別売上支払明細F2.計28回数 + A_日別売上支払明細F2_合算元.計28回数,
					A_日別売上支払明細F2.計28金額 = A_日別売上支払明細F2.計28金額 + A_日別売上支払明細F2_合算元.計28金額,
					A_日別売上支払明細F2.計29回数 = A_日別売上支払明細F2.計29回数 + A_日別売上支払明細F2_合算元.計29回数,
					A_日別売上支払明細F2.計29金額 = A_日別売上支払明細F2.計29金額 + A_日別売上支払明細F2_合算元.計29金額,
					A_日別売上支払明細F2.計30回数 = A_日別売上支払明細F2.計30回数 + A_日別売上支払明細F2_合算元.計30回数,
					A_日別売上支払明細F2.計30金額 = A_日別売上支払明細F2.計30金額 + A_日別売上支払明細F2_合算元.計30金額,
					A_日別売上支払明細F2.計31回数 = A_日別売上支払明細F2.計31回数 + A_日別売上支払明細F2_合算元.計31回数,
					A_日別売上支払明細F2.計31金額 = A_日別売上支払明細F2.計31金額 + A_日別売上支払明細F2_合算元.計31金額,
					A_日別売上支払明細F2.計32回数 = A_日別売上支払明細F2.計32回数 + A_日別売上支払明細F2_合算元.計32回数,
					A_日別売上支払明細F2.計32金額 = A_日別売上支払明細F2.計32金額 + A_日別売上支払明細F2_合算元.計32金額,
					A_日別売上支払明細F2.計33回数 = A_日別売上支払明細F2.計33回数 + A_日別売上支払明細F2_合算元.計33回数,
					A_日別売上支払明細F2.計33金額 = A_日別売上支払明細F2.計33金額 + A_日別売上支払明細F2_合算元.計33金額,
					A_日別売上支払明細F2.計34回数 = A_日別売上支払明細F2.計34回数 + A_日別売上支払明細F2_合算元.計34回数,
					A_日別売上支払明細F2.計34金額 = A_日別売上支払明細F2.計34金額 + A_日別売上支払明細F2_合算元.計34金額,
					A_日別売上支払明細F2.計35回数 = A_日別売上支払明細F2.計35回数 + A_日別売上支払明細F2_合算元.計35回数,
					A_日別売上支払明細F2.計35金額 = A_日別売上支払明細F2.計35金額 + A_日別売上支払明細F2_合算元.計35金額,
					A_日別売上支払明細F2.計36回数 = A_日別売上支払明細F2.計36回数 + A_日別売上支払明細F2_合算元.計36回数,
					A_日別売上支払明細F2.計36金額 = A_日別売上支払明細F2.計36金額 + A_日別売上支払明細F2_合算元.計36金額,
					A_日別売上支払明細F2.計37回数 = A_日別売上支払明細F2.計37回数 + A_日別売上支払明細F2_合算元.計37回数,
					A_日別売上支払明細F2.計37金額 = A_日別売上支払明細F2.計37金額 + A_日別売上支払明細F2_合算元.計37金額,
					A_日別売上支払明細F2.計38回数 = A_日別売上支払明細F2.計38回数 + A_日別売上支払明細F2_合算元.計38回数,
					A_日別売上支払明細F2.計38金額 = A_日別売上支払明細F2.計38金額 + A_日別売上支払明細F2_合算元.計38金額,
					A_日別売上支払明細F2.計39回数 = A_日別売上支払明細F2.計39回数 + A_日別売上支払明細F2_合算元.計39回数,
					A_日別売上支払明細F2.計39金額 = A_日別売上支払明細F2.計39金額 + A_日別売上支払明細F2_合算元.計39金額,
					A_日別売上支払明細F2.計40回数 = A_日別売上支払明細F2.計40回数 + A_日別売上支払明細F2_合算元.計40回数,
					A_日別売上支払明細F2.計40金額 = A_日別売上支払明細F2.計40金額 + A_日別売上支払明細F2_合算元.計40金額,
					A_日別売上支払明細F2.計41回数 = A_日別売上支払明細F2.計41回数 + A_日別売上支払明細F2_合算元.計41回数,
					A_日別売上支払明細F2.計41金額 = A_日別売上支払明細F2.計41金額 + A_日別売上支払明細F2_合算元.計41金額,
					A_日別売上支払明細F2.計42回数 = A_日別売上支払明細F2.計42回数 + A_日別売上支払明細F2_合算元.計42回数,
					A_日別売上支払明細F2.計42金額 = A_日別売上支払明細F2.計42金額 + A_日別売上支払明細F2_合算元.計42金額,
					A_日別売上支払明細F2.計43回数 = A_日別売上支払明細F2.計43回数 + A_日別売上支払明細F2_合算元.計43回数,
					A_日別売上支払明細F2.計43金額 = A_日別売上支払明細F2.計43金額 + A_日別売上支払明細F2_合算元.計43金額,
					A_日別売上支払明細F2.計44回数 = A_日別売上支払明細F2.計44回数 + A_日別売上支払明細F2_合算元.計44回数,
					A_日別売上支払明細F2.計44金額 = A_日別売上支払明細F2.計44金額 + A_日別売上支払明細F2_合算元.計44金額,
					A_日別売上支払明細F2.計45回数 = A_日別売上支払明細F2.計45回数 + A_日別売上支払明細F2_合算元.計45回数,
					A_日別売上支払明細F2.計45金額 = A_日別売上支払明細F2.計45金額 + A_日別売上支払明細F2_合算元.計45金額,
					A_日別売上支払明細F2.計46回数 = A_日別売上支払明細F2.計46回数 + A_日別売上支払明細F2_合算元.計46回数,
					A_日別売上支払明細F2.計46金額 = A_日別売上支払明細F2.計46金額 + A_日別売上支払明細F2_合算元.計46金額,
					A_日別売上支払明細F2.計47回数 = A_日別売上支払明細F2.計47回数 + A_日別売上支払明細F2_合算元.計47回数,
					A_日別売上支払明細F2.計47金額 = A_日別売上支払明細F2.計47金額 + A_日別売上支払明細F2_合算元.計47金額,
					A_日別売上支払明細F2.計48回数 = A_日別売上支払明細F2.計48回数 + A_日別売上支払明細F2_合算元.計48回数,
					A_日別売上支払明細F2.計48金額 = A_日別売上支払明細F2.計48金額 + A_日別売上支払明細F2_合算元.計48金額,
					A_日別売上支払明細F2.計49回数 = A_日別売上支払明細F2.計49回数 + A_日別売上支払明細F2_合算元.計49回数,
					A_日別売上支払明細F2.計49金額 = A_日別売上支払明細F2.計49金額 + A_日別売上支払明細F2_合算元.計49金額,
					A_日別売上支払明細F2.計50回数 = A_日別売上支払明細F2.計50回数 + A_日別売上支払明細F2_合算元.計50回数,
					A_日別売上支払明細F2.計50金額 = A_日別売上支払明細F2.計50金額 + A_日別売上支払明細F2_合算元.計50金額,
					A_日別売上支払明細F2.計51回数 = A_日別売上支払明細F2.計51回数 + A_日別売上支払明細F2_合算元.計51回数,
					A_日別売上支払明細F2.計51金額 = A_日別売上支払明細F2.計51金額 + A_日別売上支払明細F2_合算元.計51金額,
					A_日別売上支払明細F2.計52回数 = A_日別売上支払明細F2.計52回数 + A_日別売上支払明細F2_合算元.計52回数,
					A_日別売上支払明細F2.計52金額 = A_日別売上支払明細F2.計52金額 + A_日別売上支払明細F2_合算元.計52金額,
					A_日別売上支払明細F2.計53回数 = A_日別売上支払明細F2.計53回数 + A_日別売上支払明細F2_合算元.計53回数,
					A_日別売上支払明細F2.計53金額 = A_日別売上支払明細F2.計53金額 + A_日別売上支払明細F2_合算元.計53金額,
					A_日別売上支払明細F2.計54回数 = A_日別売上支払明細F2.計54回数 + A_日別売上支払明細F2_合算元.計54回数,
					A_日別売上支払明細F2.計54金額 = A_日別売上支払明細F2.計54金額 + A_日別売上支払明細F2_合算元.計54金額,
					A_日別売上支払明細F2.計55回数 = A_日別売上支払明細F2.計55回数 + A_日別売上支払明細F2_合算元.計55回数,
					A_日別売上支払明細F2.計55金額 = A_日別売上支払明細F2.計55金額 + A_日別売上支払明細F2_合算元.計55金額,
					A_日別売上支払明細F2.計56回数 = A_日別売上支払明細F2.計56回数 + A_日別売上支払明細F2_合算元.計56回数,
					A_日別売上支払明細F2.計56金額 = A_日別売上支払明細F2.計56金額 + A_日別売上支払明細F2_合算元.計56金額,
					A_日別売上支払明細F2.計57回数 = A_日別売上支払明細F2.計57回数 + A_日別売上支払明細F2_合算元.計57回数,
					A_日別売上支払明細F2.計57金額 = A_日別売上支払明細F2.計57金額 + A_日別売上支払明細F2_合算元.計57金額,
					A_日別売上支払明細F2.計58回数 = A_日別売上支払明細F2.計58回数 + A_日別売上支払明細F2_合算元.計58回数,
					A_日別売上支払明細F2.計58金額 = A_日別売上支払明細F2.計58金額 + A_日別売上支払明細F2_合算元.計58金額,
					A_日別売上支払明細F2.計59回数 = A_日別売上支払明細F2.計59回数 + A_日別売上支払明細F2_合算元.計59回数,
					A_日別売上支払明細F2.計59金額 = A_日別売上支払明細F2.計59金額 + A_日別売上支払明細F2_合算元.計59金額,
					A_日別売上支払明細F2.計60回数 = A_日別売上支払明細F2.計60回数 + A_日別売上支払明細F2_合算元.計60回数,
					A_日別売上支払明細F2.計60金額 = A_日別売上支払明細F2.計60金額 + A_日別売上支払明細F2_合算元.計60金額,
					A_日別売上支払明細F2.計61回数 = A_日別売上支払明細F2.計61回数 + A_日別売上支払明細F2_合算元.計61回数,
					A_日別売上支払明細F2.計61金額 = A_日別売上支払明細F2.計61金額 + A_日別売上支払明細F2_合算元.計61金額,
					A_日別売上支払明細F2.計62回数 = A_日別売上支払明細F2.計62回数 + A_日別売上支払明細F2_合算元.計62回数,
					A_日別売上支払明細F2.計62金額 = A_日別売上支払明細F2.計62金額 + A_日別売上支払明細F2_合算元.計62金額,
					A_日別売上支払明細F2.計63回数 = A_日別売上支払明細F2.計63回数 + A_日別売上支払明細F2_合算元.計63回数,
					A_日別売上支払明細F2.計63金額 = A_日別売上支払明細F2.計63金額 + A_日別売上支払明細F2_合算元.計63金額,
					A_日別売上支払明細F2.計64回数 = A_日別売上支払明細F2.計64回数 + A_日別売上支払明細F2_合算元.計64回数,
					A_日別売上支払明細F2.計64金額 = A_日別売上支払明細F2.計64金額 + A_日別売上支払明細F2_合算元.計64金額,
					A_日別売上支払明細F2.計65回数 = A_日別売上支払明細F2.計65回数 + A_日別売上支払明細F2_合算元.計65回数,
					A_日別売上支払明細F2.計65金額 = A_日別売上支払明細F2.計65金額 + A_日別売上支払明細F2_合算元.計65金額,
					A_日別売上支払明細F2.計66回数 = A_日別売上支払明細F2.計66回数 + A_日別売上支払明細F2_合算元.計66回数,
					A_日別売上支払明細F2.計66金額 = A_日別売上支払明細F2.計66金額 + A_日別売上支払明細F2_合算元.計66金額,
					A_日別売上支払明細F2.計67回数 = A_日別売上支払明細F2.計67回数 + A_日別売上支払明細F2_合算元.計67回数,
					A_日別売上支払明細F2.計67金額 = A_日別売上支払明細F2.計67金額 + A_日別売上支払明細F2_合算元.計67金額,
					A_日別売上支払明細F2.計68回数 = A_日別売上支払明細F2.計68回数 + A_日別売上支払明細F2_合算元.計68回数,
					A_日別売上支払明細F2.計68金額 = A_日別売上支払明細F2.計68金額 + A_日別売上支払明細F2_合算元.計68金額,
					A_日別売上支払明細F2.計69回数 = A_日別売上支払明細F2.計69回数 + A_日別売上支払明細F2_合算元.計69回数,
					A_日別売上支払明細F2.計69金額 = A_日別売上支払明細F2.計69金額 + A_日別売上支払明細F2_合算元.計69金額,
					A_日別売上支払明細F2.計70回数 = A_日別売上支払明細F2.計70回数 + A_日別売上支払明細F2_合算元.計70回数,
					A_日別売上支払明細F2.計70金額 = A_日別売上支払明細F2.計70金額 + A_日別売上支払明細F2_合算元.計70金額,
					A_日別売上支払明細F2.計71回数 = A_日別売上支払明細F2.計71回数 + A_日別売上支払明細F2_合算元.計71回数,
					A_日別売上支払明細F2.計71金額 = A_日別売上支払明細F2.計71金額 + A_日別売上支払明細F2_合算元.計71金額,
					A_日別売上支払明細F2.計72回数 = A_日別売上支払明細F2.計72回数 + A_日別売上支払明細F2_合算元.計72回数,
					A_日別売上支払明細F2.計72金額 = A_日別売上支払明細F2.計72金額 + A_日別売上支払明細F2_合算元.計72金額,
					A_日別売上支払明細F2.計73回数 = A_日別売上支払明細F2.計73回数 + A_日別売上支払明細F2_合算元.計73回数,
					A_日別売上支払明細F2.計73金額 = A_日別売上支払明細F2.計73金額 + A_日別売上支払明細F2_合算元.計73金額,
					A_日別売上支払明細F2.計74回数 = A_日別売上支払明細F2.計74回数 + A_日別売上支払明細F2_合算元.計74回数,
					A_日別売上支払明細F2.計74金額 = A_日別売上支払明細F2.計74金額 + A_日別売上支払明細F2_合算元.計74金額,
					A_日別売上支払明細F2.計75回数 = A_日別売上支払明細F2.計75回数 + A_日別売上支払明細F2_合算元.計75回数,
					A_日別売上支払明細F2.計75金額 = A_日別売上支払明細F2.計75金額 + A_日別売上支払明細F2_合算元.計75金額,
					A_日別売上支払明細F2.計76回数 = A_日別売上支払明細F2.計76回数 + A_日別売上支払明細F2_合算元.計76回数,
					A_日別売上支払明細F2.計76金額 = A_日別売上支払明細F2.計76金額 + A_日別売上支払明細F2_合算元.計76金額,
					A_日別売上支払明細F2.計77回数 = A_日別売上支払明細F2.計77回数 + A_日別売上支払明細F2_合算元.計77回数,
					A_日別売上支払明細F2.計77金額 = A_日別売上支払明細F2.計77金額 + A_日別売上支払明細F2_合算元.計77金額,
					A_日別売上支払明細F2.計78回数 = A_日別売上支払明細F2.計78回数 + A_日別売上支払明細F2_合算元.計78回数,
					A_日別売上支払明細F2.計78金額 = A_日別売上支払明細F2.計78金額 + A_日別売上支払明細F2_合算元.計78金額,
					A_日別売上支払明細F2.計79回数 = A_日別売上支払明細F2.計79回数 + A_日別売上支払明細F2_合算元.計79回数,
					A_日別売上支払明細F2.計79金額 = A_日別売上支払明細F2.計79金額 + A_日別売上支払明細F2_合算元.計79金額,
					A_日別売上支払明細F2.計80回数 = A_日別売上支払明細F2.計80回数 + A_日別売上支払明細F2_合算元.計80回数,
					A_日別売上支払明細F2.計80金額 = A_日別売上支払明細F2.計80金額 + A_日別売上支払明細F2_合算元.計80金額,
					A_日別売上支払明細F2.計81回数 = A_日別売上支払明細F2.計81回数 + A_日別売上支払明細F2_合算元.計81回数,
					A_日別売上支払明細F2.計81金額 = A_日別売上支払明細F2.計81金額 + A_日別売上支払明細F2_合算元.計81金額,
					A_日別売上支払明細F2.計82回数 = A_日別売上支払明細F2.計82回数 + A_日別売上支払明細F2_合算元.計82回数,
					A_日別売上支払明細F2.計82金額 = A_日別売上支払明細F2.計82金額 + A_日別売上支払明細F2_合算元.計82金額,
					A_日別売上支払明細F2.計83回数 = A_日別売上支払明細F2.計83回数 + A_日別売上支払明細F2_合算元.計83回数,
					A_日別売上支払明細F2.計83金額 = A_日別売上支払明細F2.計83金額 + A_日別売上支払明細F2_合算元.計83金額,
					A_日別売上支払明細F2.計84回数 = A_日別売上支払明細F2.計84回数 + A_日別売上支払明細F2_合算元.計84回数,
					A_日別売上支払明細F2.計84金額 = A_日別売上支払明細F2.計84金額 + A_日別売上支払明細F2_合算元.計84金額,
					A_日別売上支払明細F2.計85回数 = A_日別売上支払明細F2.計85回数 + A_日別売上支払明細F2_合算元.計85回数,
					A_日別売上支払明細F2.計85金額 = A_日別売上支払明細F2.計85金額 + A_日別売上支払明細F2_合算元.計85金額,
					A_日別売上支払明細F2.計86回数 = A_日別売上支払明細F2.計86回数 + A_日別売上支払明細F2_合算元.計86回数,
					A_日別売上支払明細F2.計86金額 = A_日別売上支払明細F2.計86金額 + A_日別売上支払明細F2_合算元.計86金額,
					A_日別売上支払明細F2.計87回数 = A_日別売上支払明細F2.計87回数 + A_日別売上支払明細F2_合算元.計87回数,
					A_日別売上支払明細F2.計87金額 = A_日別売上支払明細F2.計87金額 + A_日別売上支払明細F2_合算元.計87金額,
					A_日別売上支払明細F2.計88回数 = A_日別売上支払明細F2.計88回数 + A_日別売上支払明細F2_合算元.計88回数,
					A_日別売上支払明細F2.計88金額 = A_日別売上支払明細F2.計88金額 + A_日別売上支払明細F2_合算元.計88金額,
					A_日別売上支払明細F2.計89回数 = A_日別売上支払明細F2.計89回数 + A_日別売上支払明細F2_合算元.計89回数,
					A_日別売上支払明細F2.計89金額 = A_日別売上支払明細F2.計89金額 + A_日別売上支払明細F2_合算元.計89金額,
					A_日別売上支払明細F2.計90回数 = A_日別売上支払明細F2.計90回数 + A_日別売上支払明細F2_合算元.計90回数,
					A_日別売上支払明細F2.計90金額 = A_日別売上支払明細F2.計90金額 + A_日別売上支払明細F2_合算元.計90金額,
					A_日別売上支払明細F2.計91回数 = A_日別売上支払明細F2.計91回数 + A_日別売上支払明細F2_合算元.計91回数,
					A_日別売上支払明細F2.計91金額 = A_日別売上支払明細F2.計91金額 + A_日別売上支払明細F2_合算元.計91金額,
					A_日別売上支払明細F2.計92回数 = A_日別売上支払明細F2.計92回数 + A_日別売上支払明細F2_合算元.計92回数,
					A_日別売上支払明細F2.計92金額 = A_日別売上支払明細F2.計92金額 + A_日別売上支払明細F2_合算元.計92金額,
					A_日別売上支払明細F2.計93回数 = A_日別売上支払明細F2.計93回数 + A_日別売上支払明細F2_合算元.計93回数,
					A_日別売上支払明細F2.計93金額 = A_日別売上支払明細F2.計93金額 + A_日別売上支払明細F2_合算元.計93金額,
					A_日別売上支払明細F2.計94回数 = A_日別売上支払明細F2.計94回数 + A_日別売上支払明細F2_合算元.計94回数,
					A_日別売上支払明細F2.計94金額 = A_日別売上支払明細F2.計94金額 + A_日別売上支払明細F2_合算元.計94金額,
					A_日別売上支払明細F2.計95回数 = A_日別売上支払明細F2.計95回数 + A_日別売上支払明細F2_合算元.計95回数,
					A_日別売上支払明細F2.計95金額 = A_日別売上支払明細F2.計95金額 + A_日別売上支払明細F2_合算元.計95金額,
					A_日別売上支払明細F2.計96回数 = A_日別売上支払明細F2.計96回数 + A_日別売上支払明細F2_合算元.計96回数,
					A_日別売上支払明細F2.計96金額 = A_日別売上支払明細F2.計96金額 + A_日別売上支払明細F2_合算元.計96金額,
					A_日別売上支払明細F2.計97回数 = A_日別売上支払明細F2.計97回数 + A_日別売上支払明細F2_合算元.計97回数,
					A_日別売上支払明細F2.計97金額 = A_日別売上支払明細F2.計97金額 + A_日別売上支払明細F2_合算元.計97金額,
					A_日別売上支払明細F2.計98回数 = A_日別売上支払明細F2.計98回数 + A_日別売上支払明細F2_合算元.計98回数,
					A_日別売上支払明細F2.計98金額 = A_日別売上支払明細F2.計98金額 + A_日別売上支払明細F2_合算元.計98金額,
					A_日別売上支払明細F2.計99回数 = A_日別売上支払明細F2.計99回数 + A_日別売上支払明細F2_合算元.計99回数,
					A_日別売上支払明細F2.計99金額 = A_日別売上支払明細F2.計99金額 + A_日別売上支払明細F2_合算元.計99金額,
					A_日別売上支払明細F2.ﾕｰｻﾞID = @UserID,
					A_日別売上支払明細F2.更新日付 = @varSysDate
				FROM A_日別売上支払明細F2
				INNER JOIN (
							SELECT	A_日別売上支払明細F2.企業CD, A_日別売上支払明細F2.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別売上支払明細F2.計22回数) 計22回数, SUM(A_日別売上支払明細F2.計22金額) 計22金額, SUM(A_日別売上支払明細F2.計23回数) 計23回数, SUM(A_日別売上支払明細F2.計23金額) 計23金額, 
									SUM(A_日別売上支払明細F2.計24回数) 計24回数, SUM(A_日別売上支払明細F2.計24金額) 計24金額, SUM(A_日別売上支払明細F2.計25回数) 計25回数, SUM(A_日別売上支払明細F2.計25金額) 計25金額, 
									SUM(A_日別売上支払明細F2.計26回数) 計26回数, SUM(A_日別売上支払明細F2.計26金額) 計26金額, SUM(A_日別売上支払明細F2.計27回数) 計27回数, SUM(A_日別売上支払明細F2.計27金額) 計27金額, 
									SUM(A_日別売上支払明細F2.計28回数) 計28回数, SUM(A_日別売上支払明細F2.計28金額) 計28金額, SUM(A_日別売上支払明細F2.計29回数) 計29回数, SUM(A_日別売上支払明細F2.計29金額) 計29金額, 
									SUM(A_日別売上支払明細F2.計30回数) 計30回数, SUM(A_日別売上支払明細F2.計30金額) 計30金額, SUM(A_日別売上支払明細F2.計31回数) 計31回数, SUM(A_日別売上支払明細F2.計31金額) 計31金額, 
									SUM(A_日別売上支払明細F2.計32回数) 計32回数, SUM(A_日別売上支払明細F2.計32金額) 計32金額, SUM(A_日別売上支払明細F2.計33回数) 計33回数, SUM(A_日別売上支払明細F2.計33金額) 計33金額, 
									SUM(A_日別売上支払明細F2.計34回数) 計34回数, SUM(A_日別売上支払明細F2.計34金額) 計34金額, SUM(A_日別売上支払明細F2.計35回数) 計35回数, SUM(A_日別売上支払明細F2.計35金額) 計35金額, 
									SUM(A_日別売上支払明細F2.計36回数) 計36回数, SUM(A_日別売上支払明細F2.計36金額) 計36金額, SUM(A_日別売上支払明細F2.計37回数) 計37回数, SUM(A_日別売上支払明細F2.計37金額) 計37金額, 
									SUM(A_日別売上支払明細F2.計38回数) 計38回数, SUM(A_日別売上支払明細F2.計38金額) 計38金額, SUM(A_日別売上支払明細F2.計39回数) 計39回数, SUM(A_日別売上支払明細F2.計39金額) 計39金額, 
									SUM(A_日別売上支払明細F2.計40回数) 計40回数, SUM(A_日別売上支払明細F2.計40金額) 計40金額, SUM(A_日別売上支払明細F2.計41回数) 計41回数, SUM(A_日別売上支払明細F2.計41金額) 計41金額, 
									SUM(A_日別売上支払明細F2.計42回数) 計42回数, SUM(A_日別売上支払明細F2.計42金額) 計42金額, SUM(A_日別売上支払明細F2.計43回数) 計43回数, SUM(A_日別売上支払明細F2.計43金額) 計43金額, 
									SUM(A_日別売上支払明細F2.計44回数) 計44回数, SUM(A_日別売上支払明細F2.計44金額) 計44金額, SUM(A_日別売上支払明細F2.計45回数) 計45回数, SUM(A_日別売上支払明細F2.計45金額) 計45金額, 
									SUM(A_日別売上支払明細F2.計46回数) 計46回数, SUM(A_日別売上支払明細F2.計46金額) 計46金額, SUM(A_日別売上支払明細F2.計47回数) 計47回数, SUM(A_日別売上支払明細F2.計47金額) 計47金額, 
									SUM(A_日別売上支払明細F2.計48回数) 計48回数, SUM(A_日別売上支払明細F2.計48金額) 計48金額, SUM(A_日別売上支払明細F2.計49回数) 計49回数, SUM(A_日別売上支払明細F2.計49金額) 計49金額, 
									SUM(A_日別売上支払明細F2.計50回数) 計50回数, SUM(A_日別売上支払明細F2.計50金額) 計50金額, SUM(A_日別売上支払明細F2.計51回数) 計51回数, SUM(A_日別売上支払明細F2.計51金額) 計51金額, 
									SUM(A_日別売上支払明細F2.計52回数) 計52回数, SUM(A_日別売上支払明細F2.計52金額) 計52金額, SUM(A_日別売上支払明細F2.計53回数) 計53回数, SUM(A_日別売上支払明細F2.計53金額) 計53金額, 
									SUM(A_日別売上支払明細F2.計54回数) 計54回数, SUM(A_日別売上支払明細F2.計54金額) 計54金額, SUM(A_日別売上支払明細F2.計55回数) 計55回数, SUM(A_日別売上支払明細F2.計55金額) 計55金額, 
									SUM(A_日別売上支払明細F2.計56回数) 計56回数, SUM(A_日別売上支払明細F2.計56金額) 計56金額, SUM(A_日別売上支払明細F2.計57回数) 計57回数, SUM(A_日別売上支払明細F2.計57金額) 計57金額, 
									SUM(A_日別売上支払明細F2.計58回数) 計58回数, SUM(A_日別売上支払明細F2.計58金額) 計58金額, SUM(A_日別売上支払明細F2.計59回数) 計59回数, SUM(A_日別売上支払明細F2.計59金額) 計59金額, 
									SUM(A_日別売上支払明細F2.計60回数) 計60回数, SUM(A_日別売上支払明細F2.計60金額) 計60金額, SUM(A_日別売上支払明細F2.計61回数) 計61回数, SUM(A_日別売上支払明細F2.計61金額) 計61金額, 
									SUM(A_日別売上支払明細F2.計62回数) 計62回数, SUM(A_日別売上支払明細F2.計62金額) 計62金額, SUM(A_日別売上支払明細F2.計63回数) 計63回数, SUM(A_日別売上支払明細F2.計63金額) 計63金額, 
									SUM(A_日別売上支払明細F2.計64回数) 計64回数, SUM(A_日別売上支払明細F2.計64金額) 計64金額, SUM(A_日別売上支払明細F2.計65回数) 計65回数, SUM(A_日別売上支払明細F2.計65金額) 計65金額, 
									SUM(A_日別売上支払明細F2.計66回数) 計66回数, SUM(A_日別売上支払明細F2.計66金額) 計66金額, SUM(A_日別売上支払明細F2.計67回数) 計67回数, SUM(A_日別売上支払明細F2.計67金額) 計67金額, 
									SUM(A_日別売上支払明細F2.計68回数) 計68回数, SUM(A_日別売上支払明細F2.計68金額) 計68金額, SUM(A_日別売上支払明細F2.計69回数) 計69回数, SUM(A_日別売上支払明細F2.計69金額) 計69金額, 
									SUM(A_日別売上支払明細F2.計70回数) 計70回数, SUM(A_日別売上支払明細F2.計70金額) 計70金額, SUM(A_日別売上支払明細F2.計71回数) 計71回数, SUM(A_日別売上支払明細F2.計71金額) 計71金額, 
									SUM(A_日別売上支払明細F2.計72回数) 計72回数, SUM(A_日別売上支払明細F2.計72金額) 計72金額, SUM(A_日別売上支払明細F2.計73回数) 計73回数, SUM(A_日別売上支払明細F2.計73金額) 計73金額, 
									SUM(A_日別売上支払明細F2.計74回数) 計74回数, SUM(A_日別売上支払明細F2.計74金額) 計74金額, SUM(A_日別売上支払明細F2.計75回数) 計75回数, SUM(A_日別売上支払明細F2.計75金額) 計75金額, 
									SUM(A_日別売上支払明細F2.計76回数) 計76回数, SUM(A_日別売上支払明細F2.計76金額) 計76金額, SUM(A_日別売上支払明細F2.計77回数) 計77回数, SUM(A_日別売上支払明細F2.計77金額) 計77金額, 
									SUM(A_日別売上支払明細F2.計78回数) 計78回数, SUM(A_日別売上支払明細F2.計78金額) 計78金額, SUM(A_日別売上支払明細F2.計79回数) 計79回数, SUM(A_日別売上支払明細F2.計79金額) 計79金額, 
									SUM(A_日別売上支払明細F2.計80回数) 計80回数, SUM(A_日別売上支払明細F2.計80金額) 計80金額, SUM(A_日別売上支払明細F2.計81回数) 計81回数, SUM(A_日別売上支払明細F2.計81金額) 計81金額, 
									SUM(A_日別売上支払明細F2.計82回数) 計82回数, SUM(A_日別売上支払明細F2.計82金額) 計82金額, SUM(A_日別売上支払明細F2.計83回数) 計83回数, SUM(A_日別売上支払明細F2.計83金額) 計83金額, 
									SUM(A_日別売上支払明細F2.計84回数) 計84回数, SUM(A_日別売上支払明細F2.計84金額) 計84金額, SUM(A_日別売上支払明細F2.計85回数) 計85回数, SUM(A_日別売上支払明細F2.計85金額) 計85金額, 
									SUM(A_日別売上支払明細F2.計86回数) 計86回数, SUM(A_日別売上支払明細F2.計86金額) 計86金額, SUM(A_日別売上支払明細F2.計87回数) 計87回数, SUM(A_日別売上支払明細F2.計87金額) 計87金額, 
									SUM(A_日別売上支払明細F2.計88回数) 計88回数, SUM(A_日別売上支払明細F2.計88金額) 計88金額, SUM(A_日別売上支払明細F2.計89回数) 計89回数, SUM(A_日別売上支払明細F2.計89金額) 計89金額, 
									SUM(A_日別売上支払明細F2.計90回数) 計90回数, SUM(A_日別売上支払明細F2.計90金額) 計90金額, SUM(A_日別売上支払明細F2.計91回数) 計91回数, SUM(A_日別売上支払明細F2.計91金額) 計91金額, 
									SUM(A_日別売上支払明細F2.計92回数) 計92回数, SUM(A_日別売上支払明細F2.計92金額) 計92金額, SUM(A_日別売上支払明細F2.計93回数) 計93回数, SUM(A_日別売上支払明細F2.計93金額) 計93金額, 
									SUM(A_日別売上支払明細F2.計94回数) 計94回数, SUM(A_日別売上支払明細F2.計94金額) 計94金額, SUM(A_日別売上支払明細F2.計95回数) 計95回数, SUM(A_日別売上支払明細F2.計95金額) 計95金額, 
									SUM(A_日別売上支払明細F2.計96回数) 計96回数, SUM(A_日別売上支払明細F2.計96金額) 計96金額, SUM(A_日別売上支払明細F2.計97回数) 計97回数, SUM(A_日別売上支払明細F2.計97金額) 計97金額, 
									SUM(A_日別売上支払明細F2.計98回数) 計98回数, SUM(A_日別売上支払明細F2.計98金額) 計98金額, SUM(A_日別売上支払明細F2.計99回数) 計99回数, SUM(A_日別売上支払明細F2.計99金額) 計99金額 
							FROM A_日別売上支払明細F2
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上支払明細F2.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上支払明細F2.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上支払明細F2.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別売上支払明細F2.企業CD = @numcKigyoCd and A_日別売上支払明細F2.店舗CD = @numcTenpoCd
							GROUP BY A_日別売上支払明細F2.企業CD, A_日別売上支払明細F2.店舗CD, WAK_履歴F.新売上日
						) A_日別売上支払明細F2_合算元
					ON A_日別売上支払明細F2.企業CD = A_日別売上支払明細F2_合算元.企業CD 
					AND A_日別売上支払明細F2.店舗CD = A_日別売上支払明細F2_合算元.店舗CD
					AND A_日別売上支払明細F2.売上日 = A_日別売上支払明細F2_合算元.売上日
				WHERE A_日別売上支払明細F2.企業CD = @numcKigyoCd AND A_日別売上支払明細F2.店舗CD = @numcTenpoCd

			END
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
		-- 【A_日別値引明細F2】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別値引明細F2
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別値引明細F2
					SELECT	A_日別値引明細F2.企業CD, A_日別値引明細F2.店舗CD, A_日別値引明細F2.売上日, 
							A_日別値引明細F2.値引16回数, A_日別値引明細F2.値引16金額, A_日別値引明細F2.値引17回数, A_日別値引明細F2.値引17金額, 
							A_日別値引明細F2.値引18回数, A_日別値引明細F2.値引18金額, A_日別値引明細F2.値引19回数, A_日別値引明細F2.値引19金額, 
							A_日別値引明細F2.値引20回数, A_日別値引明細F2.値引20金額, A_日別値引明細F2.値引21回数, A_日別値引明細F2.値引21金額, 
							A_日別値引明細F2.値引22回数, A_日別値引明細F2.値引22金額, A_日別値引明細F2.値引23回数, A_日別値引明細F2.値引23金額, 
							A_日別値引明細F2.値引24回数, A_日別値引明細F2.値引24金額, A_日別値引明細F2.値引25回数, A_日別値引明細F2.値引25金額, 
							A_日別値引明細F2.値引26回数, A_日別値引明細F2.値引26金額, A_日別値引明細F2.値引27回数, A_日別値引明細F2.値引27金額, 
							A_日別値引明細F2.値引28回数, A_日別値引明細F2.値引28金額, A_日別値引明細F2.値引29回数, A_日別値引明細F2.値引29金額, 
							A_日別値引明細F2.値引30回数, A_日別値引明細F2.値引30金額, A_日別値引明細F2.値引31回数, A_日別値引明細F2.値引31金額, 
							A_日別値引明細F2.値引32回数, A_日別値引明細F2.値引32金額, A_日別値引明細F2.値引33回数, A_日別値引明細F2.値引33金額, 
							A_日別値引明細F2.値引34回数, A_日別値引明細F2.値引34金額, A_日別値引明細F2.値引35回数, A_日別値引明細F2.値引35金額, 
							A_日別値引明細F2.値引36回数, A_日別値引明細F2.値引36金額, A_日別値引明細F2.値引37回数, A_日別値引明細F2.値引37金額, 
							A_日別値引明細F2.値引38回数, A_日別値引明細F2.値引38金額, A_日別値引明細F2.値引39回数, A_日別値引明細F2.値引39金額, 
							A_日別値引明細F2.値引40回数, A_日別値引明細F2.値引40金額, A_日別値引明細F2.値引41回数, A_日別値引明細F2.値引41金額, 
							A_日別値引明細F2.値引42回数, A_日別値引明細F2.値引42金額, A_日別値引明細F2.値引43回数, A_日別値引明細F2.値引43金額, 
							A_日別値引明細F2.値引44回数, A_日別値引明細F2.値引44金額, A_日別値引明細F2.値引45回数, A_日別値引明細F2.値引45金額, 
							A_日別値引明細F2.値引46回数, A_日別値引明細F2.値引46金額, A_日別値引明細F2.値引47回数, A_日別値引明細F2.値引47金額, 
							A_日別値引明細F2.値引48回数, A_日別値引明細F2.値引48金額, A_日別値引明細F2.値引49回数, A_日別値引明細F2.値引49金額, 
							A_日別値引明細F2.値引50回数, A_日別値引明細F2.値引50金額, A_日別値引明細F2.値引51回数, A_日別値引明細F2.値引51金額, 
							A_日別値引明細F2.値引52回数, A_日別値引明細F2.値引52金額, A_日別値引明細F2.値引53回数, A_日別値引明細F2.値引53金額, 
							A_日別値引明細F2.値引54回数, A_日別値引明細F2.値引54金額, A_日別値引明細F2.値引55回数, A_日別値引明細F2.値引55金額, 
							A_日別値引明細F2.値引56回数, A_日別値引明細F2.値引56金額, A_日別値引明細F2.値引57回数, A_日別値引明細F2.値引57金額, 
							A_日別値引明細F2.値引58回数, A_日別値引明細F2.値引58金額, A_日別値引明細F2.値引59回数, A_日別値引明細F2.値引59金額, 
							A_日別値引明細F2.値引60回数, A_日別値引明細F2.値引60金額, A_日別値引明細F2.値引61回数, A_日別値引明細F2.値引61金額, 
							A_日別値引明細F2.値引62回数, A_日別値引明細F2.値引62金額, A_日別値引明細F2.値引63回数, A_日別値引明細F2.値引63金額, 
							A_日別値引明細F2.値引64回数, A_日別値引明細F2.値引64金額, A_日別値引明細F2.値引65回数, A_日別値引明細F2.値引65金額, 
							A_日別値引明細F2.値引66回数, A_日別値引明細F2.値引66金額, A_日別値引明細F2.値引67回数, A_日別値引明細F2.値引67金額, 
							A_日別値引明細F2.値引68回数, A_日別値引明細F2.値引68金額, A_日別値引明細F2.値引69回数, A_日別値引明細F2.値引69金額, 
							A_日別値引明細F2.値引70回数, A_日別値引明細F2.値引70金額, A_日別値引明細F2.値引71回数, A_日別値引明細F2.値引71金額, 
							A_日別値引明細F2.値引72回数, A_日別値引明細F2.値引72金額, A_日別値引明細F2.値引73回数, A_日別値引明細F2.値引73金額, 
							A_日別値引明細F2.値引74回数, A_日別値引明細F2.値引74金額, A_日別値引明細F2.値引75回数, A_日別値引明細F2.値引75金額, 
							A_日別値引明細F2.値引76回数, A_日別値引明細F2.値引76金額, A_日別値引明細F2.値引77回数, A_日別値引明細F2.値引77金額, 
							A_日別値引明細F2.値引78回数, A_日別値引明細F2.値引78金額, A_日別値引明細F2.値引79回数, A_日別値引明細F2.値引79金額, 
							A_日別値引明細F2.値引80回数, A_日別値引明細F2.値引80金額, A_日別値引明細F2.値引81回数, A_日別値引明細F2.値引81金額, 
							A_日別値引明細F2.値引82回数, A_日別値引明細F2.値引82金額, A_日別値引明細F2.値引83回数, A_日別値引明細F2.値引83金額, 
							A_日別値引明細F2.値引84回数, A_日別値引明細F2.値引84金額, A_日別値引明細F2.値引85回数, A_日別値引明細F2.値引85金額, 
							A_日別値引明細F2.値引86回数, A_日別値引明細F2.値引86金額, A_日別値引明細F2.値引87回数, A_日別値引明細F2.値引87金額, 
							A_日別値引明細F2.値引88回数, A_日別値引明細F2.値引88金額, A_日別値引明細F2.値引89回数, A_日別値引明細F2.値引89金額, 
							A_日別値引明細F2.値引90回数, A_日別値引明細F2.値引90金額, A_日別値引明細F2.値引91回数, A_日別値引明細F2.値引91金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別値引明細F2.企業CD, A_日別値引明細F2.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別値引明細F2.値引16回数) 値引16回数, SUM(A_日別値引明細F2.値引16金額) 値引16金額, SUM(A_日別値引明細F2.値引17回数) 値引17回数, SUM(A_日別値引明細F2.値引17金額) 値引17金額, 
									SUM(A_日別値引明細F2.値引18回数) 値引18回数, SUM(A_日別値引明細F2.値引18金額) 値引18金額, SUM(A_日別値引明細F2.値引19回数) 値引19回数, SUM(A_日別値引明細F2.値引19金額) 値引19金額, 
									SUM(A_日別値引明細F2.値引20回数) 値引20回数, SUM(A_日別値引明細F2.値引20金額) 値引20金額, SUM(A_日別値引明細F2.値引21回数) 値引21回数, SUM(A_日別値引明細F2.値引21金額) 値引21金額, 
									SUM(A_日別値引明細F2.値引22回数) 値引22回数, SUM(A_日別値引明細F2.値引22金額) 値引22金額, SUM(A_日別値引明細F2.値引23回数) 値引23回数, SUM(A_日別値引明細F2.値引23金額) 値引23金額, 
									SUM(A_日別値引明細F2.値引24回数) 値引24回数, SUM(A_日別値引明細F2.値引24金額) 値引24金額, SUM(A_日別値引明細F2.値引25回数) 値引25回数, SUM(A_日別値引明細F2.値引25金額) 値引25金額, 
									SUM(A_日別値引明細F2.値引26回数) 値引26回数, SUM(A_日別値引明細F2.値引26金額) 値引26金額, SUM(A_日別値引明細F2.値引27回数) 値引27回数, SUM(A_日別値引明細F2.値引27金額) 値引27金額, 
									SUM(A_日別値引明細F2.値引28回数) 値引28回数, SUM(A_日別値引明細F2.値引28金額) 値引28金額, SUM(A_日別値引明細F2.値引29回数) 値引29回数, SUM(A_日別値引明細F2.値引29金額) 値引29金額, 
									SUM(A_日別値引明細F2.値引30回数) 値引30回数, SUM(A_日別値引明細F2.値引30金額) 値引30金額, SUM(A_日別値引明細F2.値引31回数) 値引31回数, SUM(A_日別値引明細F2.値引31金額) 値引31金額, 
									SUM(A_日別値引明細F2.値引32回数) 値引32回数, SUM(A_日別値引明細F2.値引32金額) 値引32金額, SUM(A_日別値引明細F2.値引33回数) 値引33回数, SUM(A_日別値引明細F2.値引33金額) 値引33金額, 
									SUM(A_日別値引明細F2.値引34回数) 値引34回数, SUM(A_日別値引明細F2.値引34金額) 値引34金額, SUM(A_日別値引明細F2.値引35回数) 値引35回数, SUM(A_日別値引明細F2.値引35金額) 値引35金額, 
									SUM(A_日別値引明細F2.値引36回数) 値引36回数, SUM(A_日別値引明細F2.値引36金額) 値引36金額, SUM(A_日別値引明細F2.値引37回数) 値引37回数, SUM(A_日別値引明細F2.値引37金額) 値引37金額, 
									SUM(A_日別値引明細F2.値引38回数) 値引38回数, SUM(A_日別値引明細F2.値引38金額) 値引38金額, SUM(A_日別値引明細F2.値引39回数) 値引39回数, SUM(A_日別値引明細F2.値引39金額) 値引39金額, 
									SUM(A_日別値引明細F2.値引40回数) 値引40回数, SUM(A_日別値引明細F2.値引40金額) 値引40金額, SUM(A_日別値引明細F2.値引41回数) 値引41回数, SUM(A_日別値引明細F2.値引41金額) 値引41金額, 
									SUM(A_日別値引明細F2.値引42回数) 値引42回数, SUM(A_日別値引明細F2.値引42金額) 値引42金額, SUM(A_日別値引明細F2.値引43回数) 値引43回数, SUM(A_日別値引明細F2.値引43金額) 値引43金額, 
									SUM(A_日別値引明細F2.値引44回数) 値引44回数, SUM(A_日別値引明細F2.値引44金額) 値引44金額, SUM(A_日別値引明細F2.値引45回数) 値引45回数, SUM(A_日別値引明細F2.値引45金額) 値引45金額, 
									SUM(A_日別値引明細F2.値引46回数) 値引46回数, SUM(A_日別値引明細F2.値引46金額) 値引46金額, SUM(A_日別値引明細F2.値引47回数) 値引47回数, SUM(A_日別値引明細F2.値引47金額) 値引47金額, 
									SUM(A_日別値引明細F2.値引48回数) 値引48回数, SUM(A_日別値引明細F2.値引48金額) 値引48金額, SUM(A_日別値引明細F2.値引49回数) 値引49回数, SUM(A_日別値引明細F2.値引49金額) 値引49金額, 
									SUM(A_日別値引明細F2.値引50回数) 値引50回数, SUM(A_日別値引明細F2.値引50金額) 値引50金額, SUM(A_日別値引明細F2.値引51回数) 値引51回数, SUM(A_日別値引明細F2.値引51金額) 値引51金額, 
									SUM(A_日別値引明細F2.値引52回数) 値引52回数, SUM(A_日別値引明細F2.値引52金額) 値引52金額, SUM(A_日別値引明細F2.値引53回数) 値引53回数, SUM(A_日別値引明細F2.値引53金額) 値引53金額, 
									SUM(A_日別値引明細F2.値引54回数) 値引54回数, SUM(A_日別値引明細F2.値引54金額) 値引54金額, SUM(A_日別値引明細F2.値引55回数) 値引55回数, SUM(A_日別値引明細F2.値引55金額) 値引55金額, 
									SUM(A_日別値引明細F2.値引56回数) 値引56回数, SUM(A_日別値引明細F2.値引56金額) 値引56金額, SUM(A_日別値引明細F2.値引57回数) 値引57回数, SUM(A_日別値引明細F2.値引57金額) 値引57金額, 
									SUM(A_日別値引明細F2.値引58回数) 値引58回数, SUM(A_日別値引明細F2.値引58金額) 値引58金額, SUM(A_日別値引明細F2.値引59回数) 値引59回数, SUM(A_日別値引明細F2.値引59金額) 値引59金額, 
									SUM(A_日別値引明細F2.値引60回数) 値引60回数, SUM(A_日別値引明細F2.値引60金額) 値引60金額, SUM(A_日別値引明細F2.値引61回数) 値引61回数, SUM(A_日別値引明細F2.値引61金額) 値引61金額, 
									SUM(A_日別値引明細F2.値引62回数) 値引62回数, SUM(A_日別値引明細F2.値引62金額) 値引62金額, SUM(A_日別値引明細F2.値引63回数) 値引63回数, SUM(A_日別値引明細F2.値引63金額) 値引63金額, 
									SUM(A_日別値引明細F2.値引64回数) 値引64回数, SUM(A_日別値引明細F2.値引64金額) 値引64金額, SUM(A_日別値引明細F2.値引65回数) 値引65回数, SUM(A_日別値引明細F2.値引65金額) 値引65金額, 
									SUM(A_日別値引明細F2.値引66回数) 値引66回数, SUM(A_日別値引明細F2.値引66金額) 値引66金額, SUM(A_日別値引明細F2.値引67回数) 値引67回数, SUM(A_日別値引明細F2.値引67金額) 値引67金額, 
									SUM(A_日別値引明細F2.値引68回数) 値引68回数, SUM(A_日別値引明細F2.値引68金額) 値引68金額, SUM(A_日別値引明細F2.値引69回数) 値引69回数, SUM(A_日別値引明細F2.値引69金額) 値引69金額, 
									SUM(A_日別値引明細F2.値引70回数) 値引70回数, SUM(A_日別値引明細F2.値引70金額) 値引70金額, SUM(A_日別値引明細F2.値引71回数) 値引71回数, SUM(A_日別値引明細F2.値引71金額) 値引71金額, 
									SUM(A_日別値引明細F2.値引72回数) 値引72回数, SUM(A_日別値引明細F2.値引72金額) 値引72金額, SUM(A_日別値引明細F2.値引73回数) 値引73回数, SUM(A_日別値引明細F2.値引73金額) 値引73金額, 
									SUM(A_日別値引明細F2.値引74回数) 値引74回数, SUM(A_日別値引明細F2.値引74金額) 値引74金額, SUM(A_日別値引明細F2.値引75回数) 値引75回数, SUM(A_日別値引明細F2.値引75金額) 値引75金額, 
									SUM(A_日別値引明細F2.値引76回数) 値引76回数, SUM(A_日別値引明細F2.値引76金額) 値引76金額, SUM(A_日別値引明細F2.値引77回数) 値引77回数, SUM(A_日別値引明細F2.値引77金額) 値引77金額, 
									SUM(A_日別値引明細F2.値引78回数) 値引78回数, SUM(A_日別値引明細F2.値引78金額) 値引78金額, SUM(A_日別値引明細F2.値引79回数) 値引79回数, SUM(A_日別値引明細F2.値引79金額) 値引79金額, 
									SUM(A_日別値引明細F2.値引80回数) 値引80回数, SUM(A_日別値引明細F2.値引80金額) 値引80金額, SUM(A_日別値引明細F2.値引81回数) 値引81回数, SUM(A_日別値引明細F2.値引81金額) 値引81金額, 
									SUM(A_日別値引明細F2.値引82回数) 値引82回数, SUM(A_日別値引明細F2.値引82金額) 値引82金額, SUM(A_日別値引明細F2.値引83回数) 値引83回数, SUM(A_日別値引明細F2.値引83金額) 値引83金額, 
									SUM(A_日別値引明細F2.値引84回数) 値引84回数, SUM(A_日別値引明細F2.値引84金額) 値引84金額, SUM(A_日別値引明細F2.値引85回数) 値引85回数, SUM(A_日別値引明細F2.値引85金額) 値引85金額, 
									SUM(A_日別値引明細F2.値引86回数) 値引86回数, SUM(A_日別値引明細F2.値引86金額) 値引86金額, SUM(A_日別値引明細F2.値引87回数) 値引87回数, SUM(A_日別値引明細F2.値引87金額) 値引87金額, 
									SUM(A_日別値引明細F2.値引88回数) 値引88回数, SUM(A_日別値引明細F2.値引88金額) 値引88金額, SUM(A_日別値引明細F2.値引89回数) 値引89回数, SUM(A_日別値引明細F2.値引89金額) 値引89金額, 
									SUM(A_日別値引明細F2.値引90回数) 値引90回数, SUM(A_日別値引明細F2.値引90金額) 値引90金額, SUM(A_日別値引明細F2.値引91回数) 値引91回数, SUM(A_日別値引明細F2.値引91金額) 値引91金額
							FROM A_日別値引明細F2
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別値引明細F2.企業CD
								AND WAK_履歴F.店舗CD = A_日別値引明細F2.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別値引明細F2.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別値引明細F2.企業CD = @numcKigyoCd and A_日別値引明細F2.店舗CD = @numcTenpoCd
							GROUP BY A_日別値引明細F2.企業CD, A_日別値引明細F2.店舗CD, WAK_履歴F.新売上日
						) A_日別値引明細F2
					WHERE A_日別値引明細F2.企業CD = @numcKigyoCd AND A_日別値引明細F2.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別値引明細F2 SET 
					A_日別値引明細F2.値引16回数 = A_日別値引明細F2.値引16回数 + A_日別値引明細F2_合算元.値引16回数,
					A_日別値引明細F2.値引16金額 = A_日別値引明細F2.値引16金額 + A_日別値引明細F2_合算元.値引16金額,
					A_日別値引明細F2.値引17回数 = A_日別値引明細F2.値引17回数 + A_日別値引明細F2_合算元.値引17回数,
					A_日別値引明細F2.値引17金額 = A_日別値引明細F2.値引17金額 + A_日別値引明細F2_合算元.値引17金額,
					A_日別値引明細F2.値引18回数 = A_日別値引明細F2.値引18回数 + A_日別値引明細F2_合算元.値引18回数,
					A_日別値引明細F2.値引18金額 = A_日別値引明細F2.値引18金額 + A_日別値引明細F2_合算元.値引18金額,
					A_日別値引明細F2.値引19回数 = A_日別値引明細F2.値引19回数 + A_日別値引明細F2_合算元.値引19回数,
					A_日別値引明細F2.値引19金額 = A_日別値引明細F2.値引19金額 + A_日別値引明細F2_合算元.値引19金額,
					A_日別値引明細F2.値引20回数 = A_日別値引明細F2.値引20回数 + A_日別値引明細F2_合算元.値引20回数,
					A_日別値引明細F2.値引20金額 = A_日別値引明細F2.値引20金額 + A_日別値引明細F2_合算元.値引20金額,
					A_日別値引明細F2.値引21回数 = A_日別値引明細F2.値引21回数 + A_日別値引明細F2_合算元.値引21回数,
					A_日別値引明細F2.値引21金額 = A_日別値引明細F2.値引21金額 + A_日別値引明細F2_合算元.値引21金額,
					A_日別値引明細F2.値引22回数 = A_日別値引明細F2.値引22回数 + A_日別値引明細F2_合算元.値引22回数,
					A_日別値引明細F2.値引22金額 = A_日別値引明細F2.値引22金額 + A_日別値引明細F2_合算元.値引22金額,
					A_日別値引明細F2.値引23回数 = A_日別値引明細F2.値引23回数 + A_日別値引明細F2_合算元.値引23回数,
					A_日別値引明細F2.値引23金額 = A_日別値引明細F2.値引23金額 + A_日別値引明細F2_合算元.値引23金額,
					A_日別値引明細F2.値引24回数 = A_日別値引明細F2.値引24回数 + A_日別値引明細F2_合算元.値引24回数,
					A_日別値引明細F2.値引24金額 = A_日別値引明細F2.値引24金額 + A_日別値引明細F2_合算元.値引24金額,
					A_日別値引明細F2.値引25回数 = A_日別値引明細F2.値引25回数 + A_日別値引明細F2_合算元.値引25回数,
					A_日別値引明細F2.値引25金額 = A_日別値引明細F2.値引25金額 + A_日別値引明細F2_合算元.値引25金額,
					A_日別値引明細F2.値引26回数 = A_日別値引明細F2.値引26回数 + A_日別値引明細F2_合算元.値引26回数,
					A_日別値引明細F2.値引26金額 = A_日別値引明細F2.値引26金額 + A_日別値引明細F2_合算元.値引26金額,
					A_日別値引明細F2.値引27回数 = A_日別値引明細F2.値引27回数 + A_日別値引明細F2_合算元.値引27回数,
					A_日別値引明細F2.値引27金額 = A_日別値引明細F2.値引27金額 + A_日別値引明細F2_合算元.値引27金額,
					A_日別値引明細F2.値引28回数 = A_日別値引明細F2.値引28回数 + A_日別値引明細F2_合算元.値引28回数,
					A_日別値引明細F2.値引28金額 = A_日別値引明細F2.値引28金額 + A_日別値引明細F2_合算元.値引28金額,
					A_日別値引明細F2.値引29回数 = A_日別値引明細F2.値引29回数 + A_日別値引明細F2_合算元.値引29回数,
					A_日別値引明細F2.値引29金額 = A_日別値引明細F2.値引29金額 + A_日別値引明細F2_合算元.値引29金額,
					A_日別値引明細F2.値引30回数 = A_日別値引明細F2.値引30回数 + A_日別値引明細F2_合算元.値引30回数,
					A_日別値引明細F2.値引30金額 = A_日別値引明細F2.値引30金額 + A_日別値引明細F2_合算元.値引30金額,
					A_日別値引明細F2.値引31回数 = A_日別値引明細F2.値引31回数 + A_日別値引明細F2_合算元.値引31回数,
					A_日別値引明細F2.値引31金額 = A_日別値引明細F2.値引31金額 + A_日別値引明細F2_合算元.値引31金額,
					A_日別値引明細F2.値引32回数 = A_日別値引明細F2.値引32回数 + A_日別値引明細F2_合算元.値引32回数,
					A_日別値引明細F2.値引32金額 = A_日別値引明細F2.値引32金額 + A_日別値引明細F2_合算元.値引32金額,
					A_日別値引明細F2.値引33回数 = A_日別値引明細F2.値引33回数 + A_日別値引明細F2_合算元.値引33回数,
					A_日別値引明細F2.値引33金額 = A_日別値引明細F2.値引33金額 + A_日別値引明細F2_合算元.値引33金額,
					A_日別値引明細F2.値引34回数 = A_日別値引明細F2.値引34回数 + A_日別値引明細F2_合算元.値引34回数,
					A_日別値引明細F2.値引34金額 = A_日別値引明細F2.値引34金額 + A_日別値引明細F2_合算元.値引34金額,
					A_日別値引明細F2.値引35回数 = A_日別値引明細F2.値引35回数 + A_日別値引明細F2_合算元.値引35回数,
					A_日別値引明細F2.値引35金額 = A_日別値引明細F2.値引35金額 + A_日別値引明細F2_合算元.値引35金額,
					A_日別値引明細F2.値引36回数 = A_日別値引明細F2.値引36回数 + A_日別値引明細F2_合算元.値引36回数,
					A_日別値引明細F2.値引36金額 = A_日別値引明細F2.値引36金額 + A_日別値引明細F2_合算元.値引36金額,
					A_日別値引明細F2.値引37回数 = A_日別値引明細F2.値引37回数 + A_日別値引明細F2_合算元.値引37回数,
					A_日別値引明細F2.値引37金額 = A_日別値引明細F2.値引37金額 + A_日別値引明細F2_合算元.値引37金額,
					A_日別値引明細F2.値引38回数 = A_日別値引明細F2.値引38回数 + A_日別値引明細F2_合算元.値引38回数,
					A_日別値引明細F2.値引38金額 = A_日別値引明細F2.値引38金額 + A_日別値引明細F2_合算元.値引38金額,
					A_日別値引明細F2.値引39回数 = A_日別値引明細F2.値引39回数 + A_日別値引明細F2_合算元.値引39回数,
					A_日別値引明細F2.値引39金額 = A_日別値引明細F2.値引39金額 + A_日別値引明細F2_合算元.値引39金額,
					A_日別値引明細F2.値引40回数 = A_日別値引明細F2.値引40回数 + A_日別値引明細F2_合算元.値引40回数,
					A_日別値引明細F2.値引40金額 = A_日別値引明細F2.値引40金額 + A_日別値引明細F2_合算元.値引40金額,
					A_日別値引明細F2.値引41回数 = A_日別値引明細F2.値引41回数 + A_日別値引明細F2_合算元.値引41回数,
					A_日別値引明細F2.値引41金額 = A_日別値引明細F2.値引41金額 + A_日別値引明細F2_合算元.値引41金額,
					A_日別値引明細F2.値引42回数 = A_日別値引明細F2.値引42回数 + A_日別値引明細F2_合算元.値引42回数,
					A_日別値引明細F2.値引42金額 = A_日別値引明細F2.値引42金額 + A_日別値引明細F2_合算元.値引42金額,
					A_日別値引明細F2.値引43回数 = A_日別値引明細F2.値引43回数 + A_日別値引明細F2_合算元.値引43回数,
					A_日別値引明細F2.値引43金額 = A_日別値引明細F2.値引43金額 + A_日別値引明細F2_合算元.値引43金額,
					A_日別値引明細F2.値引44回数 = A_日別値引明細F2.値引44回数 + A_日別値引明細F2_合算元.値引44回数,
					A_日別値引明細F2.値引44金額 = A_日別値引明細F2.値引44金額 + A_日別値引明細F2_合算元.値引44金額,
					A_日別値引明細F2.値引45回数 = A_日別値引明細F2.値引45回数 + A_日別値引明細F2_合算元.値引45回数,
					A_日別値引明細F2.値引45金額 = A_日別値引明細F2.値引45金額 + A_日別値引明細F2_合算元.値引45金額,
					A_日別値引明細F2.値引46回数 = A_日別値引明細F2.値引46回数 + A_日別値引明細F2_合算元.値引46回数,
					A_日別値引明細F2.値引46金額 = A_日別値引明細F2.値引46金額 + A_日別値引明細F2_合算元.値引46金額,
					A_日別値引明細F2.値引47回数 = A_日別値引明細F2.値引47回数 + A_日別値引明細F2_合算元.値引47回数,
					A_日別値引明細F2.値引47金額 = A_日別値引明細F2.値引47金額 + A_日別値引明細F2_合算元.値引47金額,
					A_日別値引明細F2.値引48回数 = A_日別値引明細F2.値引48回数 + A_日別値引明細F2_合算元.値引48回数,
					A_日別値引明細F2.値引48金額 = A_日別値引明細F2.値引48金額 + A_日別値引明細F2_合算元.値引48金額,
					A_日別値引明細F2.値引49回数 = A_日別値引明細F2.値引49回数 + A_日別値引明細F2_合算元.値引49回数,
					A_日別値引明細F2.値引49金額 = A_日別値引明細F2.値引49金額 + A_日別値引明細F2_合算元.値引49金額,
					A_日別値引明細F2.値引50回数 = A_日別値引明細F2.値引50回数 + A_日別値引明細F2_合算元.値引50回数,
					A_日別値引明細F2.値引50金額 = A_日別値引明細F2.値引50金額 + A_日別値引明細F2_合算元.値引50金額,
					A_日別値引明細F2.値引51回数 = A_日別値引明細F2.値引51回数 + A_日別値引明細F2_合算元.値引51回数,
					A_日別値引明細F2.値引51金額 = A_日別値引明細F2.値引51金額 + A_日別値引明細F2_合算元.値引51金額,
					A_日別値引明細F2.値引52回数 = A_日別値引明細F2.値引52回数 + A_日別値引明細F2_合算元.値引52回数,
					A_日別値引明細F2.値引52金額 = A_日別値引明細F2.値引52金額 + A_日別値引明細F2_合算元.値引52金額,
					A_日別値引明細F2.値引53回数 = A_日別値引明細F2.値引53回数 + A_日別値引明細F2_合算元.値引53回数,
					A_日別値引明細F2.値引53金額 = A_日別値引明細F2.値引53金額 + A_日別値引明細F2_合算元.値引53金額,
					A_日別値引明細F2.値引54回数 = A_日別値引明細F2.値引54回数 + A_日別値引明細F2_合算元.値引54回数,
					A_日別値引明細F2.値引54金額 = A_日別値引明細F2.値引54金額 + A_日別値引明細F2_合算元.値引54金額,
					A_日別値引明細F2.値引55回数 = A_日別値引明細F2.値引55回数 + A_日別値引明細F2_合算元.値引55回数,
					A_日別値引明細F2.値引55金額 = A_日別値引明細F2.値引55金額 + A_日別値引明細F2_合算元.値引55金額,
					A_日別値引明細F2.値引56回数 = A_日別値引明細F2.値引56回数 + A_日別値引明細F2_合算元.値引56回数,
					A_日別値引明細F2.値引56金額 = A_日別値引明細F2.値引56金額 + A_日別値引明細F2_合算元.値引56金額,
					A_日別値引明細F2.値引57回数 = A_日別値引明細F2.値引57回数 + A_日別値引明細F2_合算元.値引57回数,
					A_日別値引明細F2.値引57金額 = A_日別値引明細F2.値引57金額 + A_日別値引明細F2_合算元.値引57金額,
					A_日別値引明細F2.値引58回数 = A_日別値引明細F2.値引58回数 + A_日別値引明細F2_合算元.値引58回数,
					A_日別値引明細F2.値引58金額 = A_日別値引明細F2.値引58金額 + A_日別値引明細F2_合算元.値引58金額,
					A_日別値引明細F2.値引59回数 = A_日別値引明細F2.値引59回数 + A_日別値引明細F2_合算元.値引59回数,
					A_日別値引明細F2.値引59金額 = A_日別値引明細F2.値引59金額 + A_日別値引明細F2_合算元.値引59金額,
					A_日別値引明細F2.値引60回数 = A_日別値引明細F2.値引60回数 + A_日別値引明細F2_合算元.値引60回数,
					A_日別値引明細F2.値引60金額 = A_日別値引明細F2.値引60金額 + A_日別値引明細F2_合算元.値引60金額,
					A_日別値引明細F2.値引61回数 = A_日別値引明細F2.値引61回数 + A_日別値引明細F2_合算元.値引61回数,
					A_日別値引明細F2.値引61金額 = A_日別値引明細F2.値引61金額 + A_日別値引明細F2_合算元.値引61金額,
					A_日別値引明細F2.値引62回数 = A_日別値引明細F2.値引62回数 + A_日別値引明細F2_合算元.値引62回数,
					A_日別値引明細F2.値引62金額 = A_日別値引明細F2.値引62金額 + A_日別値引明細F2_合算元.値引62金額,
					A_日別値引明細F2.値引63回数 = A_日別値引明細F2.値引63回数 + A_日別値引明細F2_合算元.値引63回数,
					A_日別値引明細F2.値引63金額 = A_日別値引明細F2.値引63金額 + A_日別値引明細F2_合算元.値引63金額,
					A_日別値引明細F2.値引64回数 = A_日別値引明細F2.値引64回数 + A_日別値引明細F2_合算元.値引64回数,
					A_日別値引明細F2.値引64金額 = A_日別値引明細F2.値引64金額 + A_日別値引明細F2_合算元.値引64金額,
					A_日別値引明細F2.値引65回数 = A_日別値引明細F2.値引65回数 + A_日別値引明細F2_合算元.値引65回数,
					A_日別値引明細F2.値引65金額 = A_日別値引明細F2.値引65金額 + A_日別値引明細F2_合算元.値引65金額,
					A_日別値引明細F2.値引66回数 = A_日別値引明細F2.値引66回数 + A_日別値引明細F2_合算元.値引66回数,
					A_日別値引明細F2.値引66金額 = A_日別値引明細F2.値引66金額 + A_日別値引明細F2_合算元.値引66金額,
					A_日別値引明細F2.値引67回数 = A_日別値引明細F2.値引67回数 + A_日別値引明細F2_合算元.値引67回数,
					A_日別値引明細F2.値引67金額 = A_日別値引明細F2.値引67金額 + A_日別値引明細F2_合算元.値引67金額,
					A_日別値引明細F2.値引68回数 = A_日別値引明細F2.値引68回数 + A_日別値引明細F2_合算元.値引68回数,
					A_日別値引明細F2.値引68金額 = A_日別値引明細F2.値引68金額 + A_日別値引明細F2_合算元.値引68金額,
					A_日別値引明細F2.値引69回数 = A_日別値引明細F2.値引69回数 + A_日別値引明細F2_合算元.値引69回数,
					A_日別値引明細F2.値引69金額 = A_日別値引明細F2.値引69金額 + A_日別値引明細F2_合算元.値引69金額,
					A_日別値引明細F2.値引70回数 = A_日別値引明細F2.値引70回数 + A_日別値引明細F2_合算元.値引70回数,
					A_日別値引明細F2.値引70金額 = A_日別値引明細F2.値引70金額 + A_日別値引明細F2_合算元.値引70金額,
					A_日別値引明細F2.値引71回数 = A_日別値引明細F2.値引71回数 + A_日別値引明細F2_合算元.値引71回数,
					A_日別値引明細F2.値引71金額 = A_日別値引明細F2.値引71金額 + A_日別値引明細F2_合算元.値引71金額,
					A_日別値引明細F2.値引72回数 = A_日別値引明細F2.値引72回数 + A_日別値引明細F2_合算元.値引72回数,
					A_日別値引明細F2.値引72金額 = A_日別値引明細F2.値引72金額 + A_日別値引明細F2_合算元.値引72金額,
					A_日別値引明細F2.値引73回数 = A_日別値引明細F2.値引73回数 + A_日別値引明細F2_合算元.値引73回数,
					A_日別値引明細F2.値引73金額 = A_日別値引明細F2.値引73金額 + A_日別値引明細F2_合算元.値引73金額,
					A_日別値引明細F2.値引74回数 = A_日別値引明細F2.値引74回数 + A_日別値引明細F2_合算元.値引74回数,
					A_日別値引明細F2.値引74金額 = A_日別値引明細F2.値引74金額 + A_日別値引明細F2_合算元.値引74金額,
					A_日別値引明細F2.値引75回数 = A_日別値引明細F2.値引75回数 + A_日別値引明細F2_合算元.値引75回数,
					A_日別値引明細F2.値引75金額 = A_日別値引明細F2.値引75金額 + A_日別値引明細F2_合算元.値引75金額,
					A_日別値引明細F2.値引76回数 = A_日別値引明細F2.値引76回数 + A_日別値引明細F2_合算元.値引76回数,
					A_日別値引明細F2.値引76金額 = A_日別値引明細F2.値引76金額 + A_日別値引明細F2_合算元.値引76金額,
					A_日別値引明細F2.値引77回数 = A_日別値引明細F2.値引77回数 + A_日別値引明細F2_合算元.値引77回数,
					A_日別値引明細F2.値引77金額 = A_日別値引明細F2.値引77金額 + A_日別値引明細F2_合算元.値引77金額,
					A_日別値引明細F2.値引78回数 = A_日別値引明細F2.値引78回数 + A_日別値引明細F2_合算元.値引78回数,
					A_日別値引明細F2.値引78金額 = A_日別値引明細F2.値引78金額 + A_日別値引明細F2_合算元.値引78金額,
					A_日別値引明細F2.値引79回数 = A_日別値引明細F2.値引79回数 + A_日別値引明細F2_合算元.値引79回数,
					A_日別値引明細F2.値引79金額 = A_日別値引明細F2.値引79金額 + A_日別値引明細F2_合算元.値引79金額,
					A_日別値引明細F2.値引80回数 = A_日別値引明細F2.値引80回数 + A_日別値引明細F2_合算元.値引80回数,
					A_日別値引明細F2.値引80金額 = A_日別値引明細F2.値引80金額 + A_日別値引明細F2_合算元.値引80金額,
					A_日別値引明細F2.値引81回数 = A_日別値引明細F2.値引81回数 + A_日別値引明細F2_合算元.値引81回数,
					A_日別値引明細F2.値引81金額 = A_日別値引明細F2.値引81金額 + A_日別値引明細F2_合算元.値引81金額,
					A_日別値引明細F2.値引82回数 = A_日別値引明細F2.値引82回数 + A_日別値引明細F2_合算元.値引82回数,
					A_日別値引明細F2.値引82金額 = A_日別値引明細F2.値引82金額 + A_日別値引明細F2_合算元.値引82金額,
					A_日別値引明細F2.値引83回数 = A_日別値引明細F2.値引83回数 + A_日別値引明細F2_合算元.値引83回数,
					A_日別値引明細F2.値引83金額 = A_日別値引明細F2.値引83金額 + A_日別値引明細F2_合算元.値引83金額,
					A_日別値引明細F2.値引84回数 = A_日別値引明細F2.値引84回数 + A_日別値引明細F2_合算元.値引84回数,
					A_日別値引明細F2.値引84金額 = A_日別値引明細F2.値引84金額 + A_日別値引明細F2_合算元.値引84金額,
					A_日別値引明細F2.値引85回数 = A_日別値引明細F2.値引85回数 + A_日別値引明細F2_合算元.値引85回数,
					A_日別値引明細F2.値引85金額 = A_日別値引明細F2.値引85金額 + A_日別値引明細F2_合算元.値引85金額,
					A_日別値引明細F2.値引86回数 = A_日別値引明細F2.値引86回数 + A_日別値引明細F2_合算元.値引86回数,
					A_日別値引明細F2.値引86金額 = A_日別値引明細F2.値引86金額 + A_日別値引明細F2_合算元.値引86金額,
					A_日別値引明細F2.値引87回数 = A_日別値引明細F2.値引87回数 + A_日別値引明細F2_合算元.値引87回数,
					A_日別値引明細F2.値引87金額 = A_日別値引明細F2.値引87金額 + A_日別値引明細F2_合算元.値引87金額,
					A_日別値引明細F2.値引88回数 = A_日別値引明細F2.値引88回数 + A_日別値引明細F2_合算元.値引88回数,
					A_日別値引明細F2.値引88金額 = A_日別値引明細F2.値引88金額 + A_日別値引明細F2_合算元.値引88金額,
					A_日別値引明細F2.値引89回数 = A_日別値引明細F2.値引89回数 + A_日別値引明細F2_合算元.値引89回数,
					A_日別値引明細F2.値引89金額 = A_日別値引明細F2.値引89金額 + A_日別値引明細F2_合算元.値引89金額,
					A_日別値引明細F2.値引90回数 = A_日別値引明細F2.値引90回数 + A_日別値引明細F2_合算元.値引90回数,
					A_日別値引明細F2.値引90金額 = A_日別値引明細F2.値引90金額 + A_日別値引明細F2_合算元.値引90金額,
					A_日別値引明細F2.値引91回数 = A_日別値引明細F2.値引91回数 + A_日別値引明細F2_合算元.値引91回数,
					A_日別値引明細F2.値引91金額 = A_日別値引明細F2.値引91金額 + A_日別値引明細F2_合算元.値引91金額,
					A_日別値引明細F2.ﾕｰｻﾞID = @UserID,
					A_日別値引明細F2.更新日付 = @varSysDate
				FROM A_日別値引明細F2
				INNER JOIN (
							SELECT	A_日別値引明細F2.企業CD, A_日別値引明細F2.店舗CD, WAK_履歴F.新売上日 売上日, 
									SUM(A_日別値引明細F2.値引16回数) 値引16回数, SUM(A_日別値引明細F2.値引16金額) 値引16金額, SUM(A_日別値引明細F2.値引17回数) 値引17回数, SUM(A_日別値引明細F2.値引17金額) 値引17金額, 
									SUM(A_日別値引明細F2.値引18回数) 値引18回数, SUM(A_日別値引明細F2.値引18金額) 値引18金額, SUM(A_日別値引明細F2.値引19回数) 値引19回数, SUM(A_日別値引明細F2.値引19金額) 値引19金額, 
									SUM(A_日別値引明細F2.値引20回数) 値引20回数, SUM(A_日別値引明細F2.値引20金額) 値引20金額, SUM(A_日別値引明細F2.値引21回数) 値引21回数, SUM(A_日別値引明細F2.値引21金額) 値引21金額, 
									SUM(A_日別値引明細F2.値引22回数) 値引22回数, SUM(A_日別値引明細F2.値引22金額) 値引22金額, SUM(A_日別値引明細F2.値引23回数) 値引23回数, SUM(A_日別値引明細F2.値引23金額) 値引23金額, 
									SUM(A_日別値引明細F2.値引24回数) 値引24回数, SUM(A_日別値引明細F2.値引24金額) 値引24金額, SUM(A_日別値引明細F2.値引25回数) 値引25回数, SUM(A_日別値引明細F2.値引25金額) 値引25金額, 
									SUM(A_日別値引明細F2.値引26回数) 値引26回数, SUM(A_日別値引明細F2.値引26金額) 値引26金額, SUM(A_日別値引明細F2.値引27回数) 値引27回数, SUM(A_日別値引明細F2.値引27金額) 値引27金額, 
									SUM(A_日別値引明細F2.値引28回数) 値引28回数, SUM(A_日別値引明細F2.値引28金額) 値引28金額, SUM(A_日別値引明細F2.値引29回数) 値引29回数, SUM(A_日別値引明細F2.値引29金額) 値引29金額, 
									SUM(A_日別値引明細F2.値引30回数) 値引30回数, SUM(A_日別値引明細F2.値引30金額) 値引30金額, SUM(A_日別値引明細F2.値引31回数) 値引31回数, SUM(A_日別値引明細F2.値引31金額) 値引31金額, 
									SUM(A_日別値引明細F2.値引32回数) 値引32回数, SUM(A_日別値引明細F2.値引32金額) 値引32金額, SUM(A_日別値引明細F2.値引33回数) 値引33回数, SUM(A_日別値引明細F2.値引33金額) 値引33金額, 
									SUM(A_日別値引明細F2.値引34回数) 値引34回数, SUM(A_日別値引明細F2.値引34金額) 値引34金額, SUM(A_日別値引明細F2.値引35回数) 値引35回数, SUM(A_日別値引明細F2.値引35金額) 値引35金額, 
									SUM(A_日別値引明細F2.値引36回数) 値引36回数, SUM(A_日別値引明細F2.値引36金額) 値引36金額, SUM(A_日別値引明細F2.値引37回数) 値引37回数, SUM(A_日別値引明細F2.値引37金額) 値引37金額, 
									SUM(A_日別値引明細F2.値引38回数) 値引38回数, SUM(A_日別値引明細F2.値引38金額) 値引38金額, SUM(A_日別値引明細F2.値引39回数) 値引39回数, SUM(A_日別値引明細F2.値引39金額) 値引39金額, 
									SUM(A_日別値引明細F2.値引40回数) 値引40回数, SUM(A_日別値引明細F2.値引40金額) 値引40金額, SUM(A_日別値引明細F2.値引41回数) 値引41回数, SUM(A_日別値引明細F2.値引41金額) 値引41金額, 
									SUM(A_日別値引明細F2.値引42回数) 値引42回数, SUM(A_日別値引明細F2.値引42金額) 値引42金額, SUM(A_日別値引明細F2.値引43回数) 値引43回数, SUM(A_日別値引明細F2.値引43金額) 値引43金額, 
									SUM(A_日別値引明細F2.値引44回数) 値引44回数, SUM(A_日別値引明細F2.値引44金額) 値引44金額, SUM(A_日別値引明細F2.値引45回数) 値引45回数, SUM(A_日別値引明細F2.値引45金額) 値引45金額, 
									SUM(A_日別値引明細F2.値引46回数) 値引46回数, SUM(A_日別値引明細F2.値引46金額) 値引46金額, SUM(A_日別値引明細F2.値引47回数) 値引47回数, SUM(A_日別値引明細F2.値引47金額) 値引47金額, 
									SUM(A_日別値引明細F2.値引48回数) 値引48回数, SUM(A_日別値引明細F2.値引48金額) 値引48金額, SUM(A_日別値引明細F2.値引49回数) 値引49回数, SUM(A_日別値引明細F2.値引49金額) 値引49金額, 
									SUM(A_日別値引明細F2.値引50回数) 値引50回数, SUM(A_日別値引明細F2.値引50金額) 値引50金額, SUM(A_日別値引明細F2.値引51回数) 値引51回数, SUM(A_日別値引明細F2.値引51金額) 値引51金額, 
									SUM(A_日別値引明細F2.値引52回数) 値引52回数, SUM(A_日別値引明細F2.値引52金額) 値引52金額, SUM(A_日別値引明細F2.値引53回数) 値引53回数, SUM(A_日別値引明細F2.値引53金額) 値引53金額, 
									SUM(A_日別値引明細F2.値引54回数) 値引54回数, SUM(A_日別値引明細F2.値引54金額) 値引54金額, SUM(A_日別値引明細F2.値引55回数) 値引55回数, SUM(A_日別値引明細F2.値引55金額) 値引55金額, 
									SUM(A_日別値引明細F2.値引56回数) 値引56回数, SUM(A_日別値引明細F2.値引56金額) 値引56金額, SUM(A_日別値引明細F2.値引57回数) 値引57回数, SUM(A_日別値引明細F2.値引57金額) 値引57金額, 
									SUM(A_日別値引明細F2.値引58回数) 値引58回数, SUM(A_日別値引明細F2.値引58金額) 値引58金額, SUM(A_日別値引明細F2.値引59回数) 値引59回数, SUM(A_日別値引明細F2.値引59金額) 値引59金額, 
									SUM(A_日別値引明細F2.値引60回数) 値引60回数, SUM(A_日別値引明細F2.値引60金額) 値引60金額, SUM(A_日別値引明細F2.値引61回数) 値引61回数, SUM(A_日別値引明細F2.値引61金額) 値引61金額, 
									SUM(A_日別値引明細F2.値引62回数) 値引62回数, SUM(A_日別値引明細F2.値引62金額) 値引62金額, SUM(A_日別値引明細F2.値引63回数) 値引63回数, SUM(A_日別値引明細F2.値引63金額) 値引63金額, 
									SUM(A_日別値引明細F2.値引64回数) 値引64回数, SUM(A_日別値引明細F2.値引64金額) 値引64金額, SUM(A_日別値引明細F2.値引65回数) 値引65回数, SUM(A_日別値引明細F2.値引65金額) 値引65金額, 
									SUM(A_日別値引明細F2.値引66回数) 値引66回数, SUM(A_日別値引明細F2.値引66金額) 値引66金額, SUM(A_日別値引明細F2.値引67回数) 値引67回数, SUM(A_日別値引明細F2.値引67金額) 値引67金額, 
									SUM(A_日別値引明細F2.値引68回数) 値引68回数, SUM(A_日別値引明細F2.値引68金額) 値引68金額, SUM(A_日別値引明細F2.値引69回数) 値引69回数, SUM(A_日別値引明細F2.値引69金額) 値引69金額, 
									SUM(A_日別値引明細F2.値引70回数) 値引70回数, SUM(A_日別値引明細F2.値引70金額) 値引70金額, SUM(A_日別値引明細F2.値引71回数) 値引71回数, SUM(A_日別値引明細F2.値引71金額) 値引71金額, 
									SUM(A_日別値引明細F2.値引72回数) 値引72回数, SUM(A_日別値引明細F2.値引72金額) 値引72金額, SUM(A_日別値引明細F2.値引73回数) 値引73回数, SUM(A_日別値引明細F2.値引73金額) 値引73金額, 
									SUM(A_日別値引明細F2.値引74回数) 値引74回数, SUM(A_日別値引明細F2.値引74金額) 値引74金額, SUM(A_日別値引明細F2.値引75回数) 値引75回数, SUM(A_日別値引明細F2.値引75金額) 値引75金額, 
									SUM(A_日別値引明細F2.値引76回数) 値引76回数, SUM(A_日別値引明細F2.値引76金額) 値引76金額, SUM(A_日別値引明細F2.値引77回数) 値引77回数, SUM(A_日別値引明細F2.値引77金額) 値引77金額, 
									SUM(A_日別値引明細F2.値引78回数) 値引78回数, SUM(A_日別値引明細F2.値引78金額) 値引78金額, SUM(A_日別値引明細F2.値引79回数) 値引79回数, SUM(A_日別値引明細F2.値引79金額) 値引79金額, 
									SUM(A_日別値引明細F2.値引80回数) 値引80回数, SUM(A_日別値引明細F2.値引80金額) 値引80金額, SUM(A_日別値引明細F2.値引81回数) 値引81回数, SUM(A_日別値引明細F2.値引81金額) 値引81金額, 
									SUM(A_日別値引明細F2.値引82回数) 値引82回数, SUM(A_日別値引明細F2.値引82金額) 値引82金額, SUM(A_日別値引明細F2.値引83回数) 値引83回数, SUM(A_日別値引明細F2.値引83金額) 値引83金額, 
									SUM(A_日別値引明細F2.値引84回数) 値引84回数, SUM(A_日別値引明細F2.値引84金額) 値引84金額, SUM(A_日別値引明細F2.値引85回数) 値引85回数, SUM(A_日別値引明細F2.値引85金額) 値引85金額, 
									SUM(A_日別値引明細F2.値引86回数) 値引86回数, SUM(A_日別値引明細F2.値引86金額) 値引86金額, SUM(A_日別値引明細F2.値引87回数) 値引87回数, SUM(A_日別値引明細F2.値引87金額) 値引87金額, 
									SUM(A_日別値引明細F2.値引88回数) 値引88回数, SUM(A_日別値引明細F2.値引88金額) 値引88金額, SUM(A_日別値引明細F2.値引89回数) 値引89回数, SUM(A_日別値引明細F2.値引89金額) 値引89金額, 
									SUM(A_日別値引明細F2.値引90回数) 値引90回数, SUM(A_日別値引明細F2.値引90金額) 値引90金額, SUM(A_日別値引明細F2.値引91回数) 値引91回数, SUM(A_日別値引明細F2.値引91金額) 値引91金額
							FROM A_日別値引明細F2
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別値引明細F2.企業CD
								AND WAK_履歴F.店舗CD = A_日別値引明細F2.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別値引明細F2.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別値引明細F2.企業CD = @numcKigyoCd and A_日別値引明細F2.店舗CD = @numcTenpoCd
							GROUP BY A_日別値引明細F2.企業CD, A_日別値引明細F2.店舗CD, WAK_履歴F.新売上日
						) A_日別値引明細F2_合算元
					ON A_日別値引明細F2.企業CD = A_日別値引明細F2_合算元.企業CD 
					AND A_日別値引明細F2.店舗CD = A_日別値引明細F2_合算元.店舗CD
					AND A_日別値引明細F2.売上日 = A_日別値引明細F2_合算元.売上日
				WHERE A_日別値引明細F2.企業CD = @numcKigyoCd AND A_日別値引明細F2.店舗CD = @numcTenpoCd

			END
		IF @@error <> 0 GOTO Error_Back

		-- ２０）
		-- 【A_日別ｸﾚｼﾞｯﾄ売上F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別ｸﾚｼﾞｯﾄ売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F
					SELECT	A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, A_日別ｸﾚｼﾞｯﾄ売上F.売上日, 
							A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称, 
							A_日別ｸﾚｼﾞｯﾄ売上F.件数, A_日別ｸﾚｼﾞｯﾄ売上F.金額, A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数, A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日 売上日, 
									A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称, 
									SUM(A_日別ｸﾚｼﾞｯﾄ売上F.件数) 件数, SUM(A_日別ｸﾚｼﾞｯﾄ売上F.金額) 金額, 
									SUM(A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数) ｷｬﾝｾﾙ件数, SUM(A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額) ｷｬﾝｾﾙ金額
							FROM A_日別ｸﾚｼﾞｯﾄ売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別ｸﾚｼﾞｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ｸﾚｼﾞｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd and A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日, 
									A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称
						) A_日別ｸﾚｼﾞｯﾄ売上F
					WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別ｸﾚｼﾞｯﾄ売上F SET 
					A_日別ｸﾚｼﾞｯﾄ売上F.件数 = A_日別ｸﾚｼﾞｯﾄ売上F.件数 + A_日別ｸﾚｼﾞｯﾄ売上F_合算元.件数,
					A_日別ｸﾚｼﾞｯﾄ売上F.金額 = A_日別ｸﾚｼﾞｯﾄ売上F.金額 + A_日別ｸﾚｼﾞｯﾄ売上F_合算元.金額,
					A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数 = A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数 + A_日別ｸﾚｼﾞｯﾄ売上F_合算元.ｷｬﾝｾﾙ件数,
					A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額 = A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額 + A_日別ｸﾚｼﾞｯﾄ売上F_合算元.ｷｬﾝｾﾙ金額,
					A_日別ｸﾚｼﾞｯﾄ売上F.ﾕｰｻﾞID = @UserID,
					A_日別ｸﾚｼﾞｯﾄ売上F.更新日付 = @varSysDate
				FROM A_日別ｸﾚｼﾞｯﾄ売上F
				INNER JOIN (
							SELECT	A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日 売上日, 
									A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称, 
									SUM(A_日別ｸﾚｼﾞｯﾄ売上F.件数) 件数, SUM(A_日別ｸﾚｼﾞｯﾄ売上F.金額) 金額, 
									SUM(A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数) ｷｬﾝｾﾙ件数, SUM(A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額) ｷｬﾝｾﾙ金額 
							FROM A_日別ｸﾚｼﾞｯﾄ売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別ｸﾚｼﾞｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ｸﾚｼﾞｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd and A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日, 
									A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称
						) A_日別ｸﾚｼﾞｯﾄ売上F_合算元
					ON A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = A_日別ｸﾚｼﾞｯﾄ売上F_合算元.企業CD 
					AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = A_日別ｸﾚｼﾞｯﾄ売上F_合算元.店舗CD
					AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = A_日別ｸﾚｼﾞｯﾄ売上F_合算元.売上日
					AND A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD = A_日別ｸﾚｼﾞｯﾄ売上F_合算元.ｸﾚｼﾞｯﾄ会社CD
					AND A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称 = A_日別ｸﾚｼﾞｯﾄ売上F_合算元.ｸﾚｼﾞｯﾄ会社名称
				WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F
					SELECT	A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, A_日別ｸﾚｼﾞｯﾄ売上F.売上日, 
							A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称, 
							A_日別ｸﾚｼﾞｯﾄ売上F.件数, A_日別ｸﾚｼﾞｯﾄ売上F.金額, A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数, A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額, 
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日 売上日, 
									A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称, 
									SUM(A_日別ｸﾚｼﾞｯﾄ売上F.件数) 件数, SUM(A_日別ｸﾚｼﾞｯﾄ売上F.金額) 金額, 
									SUM(A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数) ｷｬﾝｾﾙ件数, SUM(A_日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額) ｷｬﾝｾﾙ金額 
							FROM A_日別ｸﾚｼﾞｯﾄ売上F
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別ｸﾚｼﾞｯﾄ売上F.企業CD
								AND WAK_履歴F.店舗CD = A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別ｸﾚｼﾞｯﾄ売上F.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd and A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別ｸﾚｼﾞｯﾄ売上F.企業CD, A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD, WAK_履歴F.新売上日, 
									A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD, A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称
						) A_日別ｸﾚｼﾞｯﾄ売上F
					WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_日別ｸﾚｼﾞｯﾄ売上F A_日別ｸﾚｼﾞｯﾄ売上F_合算先 
							WHERE A_日別ｸﾚｼﾞｯﾄ売上F_合算先.企業CD = A_日別ｸﾚｼﾞｯﾄ売上F.企業CD 
							AND A_日別ｸﾚｼﾞｯﾄ売上F_合算先.店舗CD = A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD 
							AND A_日別ｸﾚｼﾞｯﾄ売上F_合算先.売上日 = A_日別ｸﾚｼﾞｯﾄ売上F.売上日
							AND A_日別ｸﾚｼﾞｯﾄ売上F_合算先.ｸﾚｼﾞｯﾄ会社CD = A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD
							AND A_日別ｸﾚｼﾞｯﾄ売上F_合算先.ｸﾚｼﾞｯﾄ会社名称 = A_日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社名称
						)
			END
		IF @@error <> 0 GOTO Error_Back

		-- ２１）
		-- 【A_日別売上F2】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別売上F2
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別売上F2
					SELECT	A_日別売上F2.企業CD, A_日別売上F2.店舗CD, A_日別売上F2.売上日,  
							A_日別売上F2.販促対象売上, A_日別売上F2.立替金, A_日別売上F2.領収証発行金額, 
							A_日別売上F2.報告除外数, A_日別売上F2.報告除外金額, A_日別売上F2.店内飲食合計内税抜, 
							A_日別売上F2.店内飲食合計内税込, A_日別売上F2.店内飲食外税対象, A_日別売上F2.店内飲食内税対象内税抜, 
							A_日別売上F2.店内飲食内税対象内税込, A_日別売上F2.店内飲食非課税対象, A_日別売上F2.ﾃｲｸｱｳﾄ合計内税抜, 
							A_日別売上F2.ﾃｲｸｱｳﾄ合計内税込, A_日別売上F2.ﾃｲｸｱｳﾄ外税対象, A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税抜, 
							A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税込, A_日別売上F2.ﾃｲｸｱｳﾄ非課税対象, A_日別売上F2.店頭売上合計内税抜, 
							A_日別売上F2.店頭売上合計内税込, A_日別売上F2.店頭売上外税対象, A_日別売上F2.店頭売上内税対象内税抜, 
							A_日別売上F2.店頭売上内税対象内税込, A_日別売上F2.店頭売上非課税対象, A_日別売上F2.店内飲食客数, 
							A_日別売上F2.ﾃｲｸｱｳﾄ客数, A_日別売上F2.店内飲食のみ取引客数, A_日別売上F2.ﾃｲｸｱｳﾄのみ取引客数,
							A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数, A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額, A_日別売上F2.会計前一括取消件数, A_日別売上F2.会計前一括取消金額,
					        A_日別売上F2.売上種別１セパレート前客数,A_日別売上F2.売上種別１セパレート後客数,A_日別売上F2.売上種別１商品売上計,
					        A_日別売上F2.売上種別２セパレート前客数,A_日別売上F2.売上種別２セパレート後客数,A_日別売上F2.売上種別２商品売上計,
					        A_日別売上F2.売上種別３セパレート前客数,A_日別売上F2.売上種別３セパレート後客数,A_日別売上F2.売上種別３商品売上計,
					        A_日別売上F2.売上種別４セパレート前客数,A_日別売上F2.売上種別４セパレート後客数,A_日別売上F2.売上種別４商品売上計,
					        A_日別売上F2.売上種別５セパレート前客数,A_日別売上F2.売上種別５セパレート後客数,A_日別売上F2.売上種別５商品売上計,
					        A_日別売上F2.売上種別６セパレート前客数,A_日別売上F2.売上種別６セパレート後客数,A_日別売上F2.売上種別６商品売上計,
							@UserID, @varSysDate
					FROM (
							SELECT	A_日別売上F2.企業CD, A_日別売上F2.店舗CD, WAK_履歴F.新売上日 売上日, 
								SUM(A_日別売上F2.販促対象売上) 販促対象売上,SUM(A_日別売上F2.立替金) 立替金,SUM(A_日別売上F2.領収証発行金額) 領収証発行金額, 
								SUM(A_日別売上F2.報告除外数) 報告除外数,SUM(A_日別売上F2.報告除外金額) 報告除外金額,SUM(A_日別売上F2.店内飲食合計内税抜) 店内飲食合計内税抜,
								SUM(A_日別売上F2.店内飲食合計内税込) 店内飲食合計内税込,SUM(A_日別売上F2.店内飲食外税対象) 店内飲食外税対象, SUM(A_日別売上F2.店内飲食内税対象内税抜) 店内飲食内税対象内税抜,
								SUM(A_日別売上F2.店内飲食内税対象内税込) 店内飲食内税対象内税込,SUM(A_日別売上F2.店内飲食非課税対象) 店内飲食非課税対象,SUM(A_日別売上F2.ﾃｲｸｱｳﾄ合計内税抜) ﾃｲｸｱｳﾄ合計内税抜,
								SUM(A_日別売上F2.ﾃｲｸｱｳﾄ合計内税込) ﾃｲｸｱｳﾄ合計内税込,SUM(A_日別売上F2.ﾃｲｸｱｳﾄ外税対象) ﾃｲｸｱｳﾄ外税対象,SUM(A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税抜) ﾃｲｸｱｳﾄ内税対象内税抜,
								SUM(A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税込) ﾃｲｸｱｳﾄ内税対象内税込, SUM(A_日別売上F2.ﾃｲｸｱｳﾄ非課税対象) ﾃｲｸｱｳﾄ非課税対象, SUM(A_日別売上F2.店頭売上合計内税抜) 店頭売上合計内税抜,
								SUM(A_日別売上F2.店頭売上合計内税込) 店頭売上合計内税込, SUM(A_日別売上F2.店頭売上外税対象) 店頭売上外税対象, SUM(A_日別売上F2.店頭売上内税対象内税抜) 店頭売上内税対象内税抜,
								SUM(A_日別売上F2.店頭売上内税対象内税込) 店頭売上内税対象内税込, SUM(A_日別売上F2.店頭売上非課税対象) 店頭売上非課税対象,SUM(A_日別売上F2.店内飲食客数) 店内飲食客数,
								SUM(A_日別売上F2.ﾃｲｸｱｳﾄ客数) ﾃｲｸｱｳﾄ客数, SUM(A_日別売上F2.店内飲食のみ取引客数) 店内飲食のみ取引客数, SUM(A_日別売上F2.ﾃｲｸｱｳﾄのみ取引客数) ﾃｲｸｱｳﾄのみ取引客数,
								SUM(A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数) ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数, SUM(A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額) ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額, SUM(A_日別売上F2.会計前一括取消件数) 会計前一括取消件数, SUM(A_日別売上F2.会計前一括取消金額) 会計前一括取消金額,
					            SUM(A_日別売上F2.売上種別１セパレート前客数) 売上種別１セパレート前客数,SUM(A_日別売上F2.売上種別１セパレート後客数) 売上種別１セパレート後客数,SUM(A_日別売上F2.売上種別１商品売上計) 売上種別１商品売上計,
					            SUM(A_日別売上F2.売上種別２セパレート前客数) 売上種別２セパレート前客数,SUM(A_日別売上F2.売上種別２セパレート後客数) 売上種別２セパレート後客数,SUM(A_日別売上F2.売上種別２商品売上計) 売上種別２商品売上計,
					            SUM(A_日別売上F2.売上種別３セパレート前客数) 売上種別３セパレート前客数,SUM(A_日別売上F2.売上種別３セパレート後客数) 売上種別３セパレート後客数,SUM(A_日別売上F2.売上種別３商品売上計) 売上種別３商品売上計,
					            SUM(A_日別売上F2.売上種別４セパレート前客数) 売上種別４セパレート前客数,SUM(A_日別売上F2.売上種別４セパレート後客数) 売上種別４セパレート後客数,SUM(A_日別売上F2.売上種別４商品売上計) 売上種別４商品売上計,
					            SUM(A_日別売上F2.売上種別５セパレート前客数) 売上種別５セパレート前客数,SUM(A_日別売上F2.売上種別５セパレート後客数) 売上種別５セパレート後客数,SUM(A_日別売上F2.売上種別５商品売上計) 売上種別５商品売上計,
					            SUM(A_日別売上F2.売上種別６セパレート前客数) 売上種別６セパレート前客数,SUM(A_日別売上F2.売上種別６セパレート後客数) 売上種別６セパレート後客数,SUM(A_日別売上F2.売上種別６商品売上計) 売上種別６商品売上計
							FROM A_日別売上F2
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上F2.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上F2.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上F2.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別売上F2.企業CD = @numcKigyoCd and A_日別売上F2.店舗CD = @numcTenpoCd
							GROUP BY A_日別売上F2.企業CD, A_日別売上F2.店舗CD, WAK_履歴F.新売上日
						) A_日別売上F2
					WHERE A_日別売上F2.企業CD = @numcKigyoCd AND A_日別売上F2.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別売上F2 SET 
					A_日別売上F2.販促対象売上 = A_日別売上F2.販促対象売上 + A_日別売上F2_合算元.販促対象売上,
					A_日別売上F2.立替金 = A_日別売上F2.立替金 + A_日別売上F2_合算元.立替金,
					A_日別売上F2.領収証発行金額 = A_日別売上F2.領収証発行金額 + A_日別売上F2_合算元.領収証発行金額,
					A_日別売上F2.報告除外数 = A_日別売上F2.報告除外数 + A_日別売上F2_合算元.報告除外数,
					A_日別売上F2.報告除外金額 = A_日別売上F2.報告除外金額 + A_日別売上F2_合算元.報告除外金額,
					A_日別売上F2.店内飲食合計内税抜 = A_日別売上F2.店内飲食合計内税抜 + A_日別売上F2_合算元.店内飲食合計内税抜,
					A_日別売上F2.店内飲食合計内税込 = A_日別売上F2.店内飲食合計内税込 + A_日別売上F2_合算元.店内飲食合計内税込,
					A_日別売上F2.店内飲食外税対象 = A_日別売上F2.店内飲食外税対象 + A_日別売上F2_合算元.店内飲食外税対象,
					A_日別売上F2.店内飲食内税対象内税抜 = A_日別売上F2.店内飲食内税対象内税抜 + A_日別売上F2_合算元.店内飲食内税対象内税抜,
					A_日別売上F2.店内飲食内税対象内税込 = A_日別売上F2.店内飲食内税対象内税込 + A_日別売上F2_合算元.店内飲食内税対象内税込,
					A_日別売上F2.店内飲食非課税対象 = A_日別売上F2.店内飲食非課税対象 + A_日別売上F2_合算元.店内飲食非課税対象,
					A_日別売上F2.ﾃｲｸｱｳﾄ合計内税抜 = A_日別売上F2.ﾃｲｸｱｳﾄ合計内税抜 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ合計内税抜,
					A_日別売上F2.ﾃｲｸｱｳﾄ合計内税込 = A_日別売上F2.ﾃｲｸｱｳﾄ合計内税込 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ合計内税込,
					A_日別売上F2.ﾃｲｸｱｳﾄ外税対象 = A_日別売上F2.ﾃｲｸｱｳﾄ外税対象 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ外税対象,
					A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税抜 = A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税抜 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ内税対象内税抜,
					A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税込 = A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税込 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ内税対象内税込,
					A_日別売上F2.ﾃｲｸｱｳﾄ非課税対象 = A_日別売上F2.ﾃｲｸｱｳﾄ非課税対象 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ非課税対象,
					A_日別売上F2.店頭売上合計内税抜 = A_日別売上F2.店頭売上合計内税抜 + A_日別売上F2_合算元.店頭売上合計内税抜,
					A_日別売上F2.店頭売上合計内税込 = A_日別売上F2.店頭売上合計内税込 + A_日別売上F2_合算元.店頭売上合計内税込,
					A_日別売上F2.店頭売上外税対象 = A_日別売上F2.店頭売上外税対象 + A_日別売上F2_合算元.店頭売上外税対象,
					A_日別売上F2.店頭売上内税対象内税抜 = A_日別売上F2.店頭売上内税対象内税抜 + A_日別売上F2_合算元.店頭売上内税対象内税抜,
					A_日別売上F2.店頭売上内税対象内税込 = A_日別売上F2.店頭売上内税対象内税込 + A_日別売上F2_合算元.店頭売上内税対象内税込,
					A_日別売上F2.店頭売上非課税対象 = A_日別売上F2.店頭売上非課税対象 + A_日別売上F2_合算元.店頭売上非課税対象,
					A_日別売上F2.店内飲食客数 = A_日別売上F2.店内飲食客数 + A_日別売上F2_合算元.店内飲食客数,
					A_日別売上F2.ﾃｲｸｱｳﾄ客数 = A_日別売上F2.ﾃｲｸｱｳﾄ客数 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄ客数,
					A_日別売上F2.店内飲食のみ取引客数 = A_日別売上F2.店内飲食のみ取引客数 + A_日別売上F2_合算元.店内飲食のみ取引客数,
					A_日別売上F2.ﾃｲｸｱｳﾄのみ取引客数 = A_日別売上F2.ﾃｲｸｱｳﾄのみ取引客数 + A_日別売上F2_合算元.ﾃｲｸｱｳﾄのみ取引客数,
					A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 = A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 + A_日別売上F2_合算元.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数,
					A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 = A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 + A_日別売上F2_合算元.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額,
					A_日別売上F2.会計前一括取消件数 = A_日別売上F2.会計前一括取消件数 + A_日別売上F2_合算元.会計前一括取消件数,
					A_日別売上F2.会計前一括取消金額 = A_日別売上F2.会計前一括取消金額 + A_日別売上F2_合算元.会計前一括取消金額,
					A_日別売上F2.売上種別１セパレート前客数 = A_日別売上F2.売上種別１セパレート前客数 + A_日別売上F2_合算元.売上種別１セパレート前客数, 
					A_日別売上F2.売上種別１セパレート後客数 = A_日別売上F2.売上種別１セパレート後客数 + A_日別売上F2_合算元.売上種別１セパレート後客数, 
					A_日別売上F2.売上種別１商品売上計       = A_日別売上F2.売上種別１商品売上計		  + A_日別売上F2_合算元.売上種別１商品売上計	  , 
					A_日別売上F2.売上種別２セパレート前客数 = A_日別売上F2.売上種別２セパレート前客数 + A_日別売上F2_合算元.売上種別２セパレート前客数, 
					A_日別売上F2.売上種別２セパレート後客数 = A_日別売上F2.売上種別２セパレート後客数 + A_日別売上F2_合算元.売上種別２セパレート後客数, 
					A_日別売上F2.売上種別２商品売上計       = A_日別売上F2.売上種別２商品売上計		  + A_日別売上F2_合算元.売上種別２商品売上計	  , 
					A_日別売上F2.売上種別３セパレート前客数 = A_日別売上F2.売上種別３セパレート前客数 + A_日別売上F2_合算元.売上種別３セパレート前客数, 
					A_日別売上F2.売上種別３セパレート後客数 = A_日別売上F2.売上種別３セパレート後客数 + A_日別売上F2_合算元.売上種別３セパレート後客数, 
					A_日別売上F2.売上種別３商品売上計       = A_日別売上F2.売上種別３商品売上計		  + A_日別売上F2_合算元.売上種別３商品売上計	  , 
					A_日別売上F2.売上種別４セパレート前客数 = A_日別売上F2.売上種別４セパレート前客数 + A_日別売上F2_合算元.売上種別４セパレート前客数, 
					A_日別売上F2.売上種別４セパレート後客数 = A_日別売上F2.売上種別４セパレート後客数 + A_日別売上F2_合算元.売上種別４セパレート後客数, 
					A_日別売上F2.売上種別４商品売上計       = A_日別売上F2.売上種別４商品売上計		  + A_日別売上F2_合算元.売上種別４商品売上計	  , 
					A_日別売上F2.売上種別５セパレート前客数 = A_日別売上F2.売上種別５セパレート前客数 + A_日別売上F2_合算元.売上種別５セパレート前客数, 
					A_日別売上F2.売上種別５セパレート後客数 = A_日別売上F2.売上種別５セパレート後客数 + A_日別売上F2_合算元.売上種別５セパレート後客数, 
					A_日別売上F2.売上種別５商品売上計       = A_日別売上F2.売上種別５商品売上計		  + A_日別売上F2_合算元.売上種別５商品売上計	  , 
					A_日別売上F2.売上種別６セパレート前客数 = A_日別売上F2.売上種別６セパレート前客数 + A_日別売上F2_合算元.売上種別６セパレート前客数, 
					A_日別売上F2.売上種別６セパレート後客数 = A_日別売上F2.売上種別６セパレート後客数 + A_日別売上F2_合算元.売上種別６セパレート後客数, 
					A_日別売上F2.売上種別６商品売上計       = A_日別売上F2.売上種別６商品売上計		  + A_日別売上F2_合算元.売上種別６商品売上計	  , 
					A_日別売上F2.ﾕｰｻﾞID = @UserID,
					A_日別売上F2.更新日付 = @varSysDate
				FROM A_日別売上F2
				INNER JOIN (
							SELECT	A_日別売上F2.企業CD, A_日別売上F2.店舗CD, WAK_履歴F.新売上日 売上日, 
								SUM(A_日別売上F2.販促対象売上) 販促対象売上,SUM(A_日別売上F2.立替金) 立替金,SUM(A_日別売上F2.領収証発行金額) 領収証発行金額, 
								SUM(A_日別売上F2.報告除外数) 報告除外数,SUM(A_日別売上F2.報告除外金額) 報告除外金額,SUM(A_日別売上F2.店内飲食合計内税抜) 店内飲食合計内税抜,
								SUM(A_日別売上F2.店内飲食合計内税込) 店内飲食合計内税込,SUM(A_日別売上F2.店内飲食外税対象) 店内飲食外税対象, SUM(A_日別売上F2.店内飲食内税対象内税抜) 店内飲食内税対象内税抜,
								SUM(A_日別売上F2.店内飲食内税対象内税込) 店内飲食内税対象内税込,SUM(A_日別売上F2.店内飲食非課税対象) 店内飲食非課税対象,SUM(A_日別売上F2.ﾃｲｸｱｳﾄ合計内税抜) ﾃｲｸｱｳﾄ合計内税抜,
								SUM(A_日別売上F2.ﾃｲｸｱｳﾄ合計内税込) ﾃｲｸｱｳﾄ合計内税込,SUM(A_日別売上F2.ﾃｲｸｱｳﾄ外税対象) ﾃｲｸｱｳﾄ外税対象,SUM(A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税抜) ﾃｲｸｱｳﾄ内税対象内税抜,
								SUM(A_日別売上F2.ﾃｲｸｱｳﾄ内税対象内税込) ﾃｲｸｱｳﾄ内税対象内税込, SUM(A_日別売上F2.ﾃｲｸｱｳﾄ非課税対象) ﾃｲｸｱｳﾄ非課税対象, SUM(A_日別売上F2.店頭売上合計内税抜) 店頭売上合計内税抜,
								SUM(A_日別売上F2.店頭売上合計内税込) 店頭売上合計内税込, SUM(A_日別売上F2.店頭売上外税対象) 店頭売上外税対象, SUM(A_日別売上F2.店頭売上内税対象内税抜) 店頭売上内税対象内税抜,
								SUM(A_日別売上F2.店頭売上内税対象内税込) 店頭売上内税対象内税込, SUM(A_日別売上F2.店頭売上非課税対象) 店頭売上非課税対象,SUM(A_日別売上F2.店内飲食客数) 店内飲食客数,
								SUM(A_日別売上F2.ﾃｲｸｱｳﾄ客数) ﾃｲｸｱｳﾄ客数, SUM(A_日別売上F2.店内飲食のみ取引客数) 店内飲食のみ取引客数, SUM(A_日別売上F2.ﾃｲｸｱｳﾄのみ取引客数) ﾃｲｸｱｳﾄのみ取引客数,
								SUM(A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数) ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数, SUM(A_日別売上F2.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額) ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額, SUM(A_日別売上F2.会計前一括取消件数) 会計前一括取消件数, SUM(A_日別売上F2.会計前一括取消金額) 会計前一括取消金額,
					            SUM(A_日別売上F2.売上種別１セパレート前客数) 売上種別１セパレート前客数,SUM(A_日別売上F2.売上種別１セパレート後客数) 売上種別１セパレート後客数,SUM(A_日別売上F2.売上種別１商品売上計) 売上種別１商品売上計,
					            SUM(A_日別売上F2.売上種別２セパレート前客数) 売上種別２セパレート前客数,SUM(A_日別売上F2.売上種別２セパレート後客数) 売上種別２セパレート後客数,SUM(A_日別売上F2.売上種別２商品売上計) 売上種別２商品売上計,
					            SUM(A_日別売上F2.売上種別３セパレート前客数) 売上種別３セパレート前客数,SUM(A_日別売上F2.売上種別３セパレート後客数) 売上種別３セパレート後客数,SUM(A_日別売上F2.売上種別３商品売上計) 売上種別３商品売上計,
					            SUM(A_日別売上F2.売上種別４セパレート前客数) 売上種別４セパレート前客数,SUM(A_日別売上F2.売上種別４セパレート後客数) 売上種別４セパレート後客数,SUM(A_日別売上F2.売上種別４商品売上計) 売上種別４商品売上計,
					            SUM(A_日別売上F2.売上種別５セパレート前客数) 売上種別５セパレート前客数,SUM(A_日別売上F2.売上種別５セパレート後客数) 売上種別５セパレート後客数,SUM(A_日別売上F2.売上種別５商品売上計) 売上種別５商品売上計,
					            SUM(A_日別売上F2.売上種別６セパレート前客数) 売上種別６セパレート前客数,SUM(A_日別売上F2.売上種別６セパレート後客数) 売上種別６セパレート後客数,SUM(A_日別売上F2.売上種別６商品売上計) 売上種別６商品売上計
							FROM A_日別売上F2
							INNER JOIN WAK_履歴F
								ON WAK_履歴F.企業CD = A_日別売上F2.企業CD
								AND WAK_履歴F.店舗CD = A_日別売上F2.店舗CD
								AND WAK_履歴F.旧売上日 = A_日別売上F2.売上日
								AND WAK_履歴F.新売上日 = @strcNewYmd
								AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別売上F2.企業CD = @numcKigyoCd and A_日別売上F2.店舗CD = @numcTenpoCd
							GROUP BY A_日別売上F2.企業CD, A_日別売上F2.店舗CD, WAK_履歴F.新売上日
						) A_日別売上F2_合算元
					ON A_日別売上F2.企業CD = A_日別売上F2_合算元.企業CD 
					AND A_日別売上F2.店舗CD = A_日別売上F2_合算元.店舗CD
					AND A_日別売上F2.売上日 = A_日別売上F2_合算元.売上日
				WHERE A_日別売上F2.企業CD = @numcKigyoCd AND A_日別売上F2.店舗CD = @numcTenpoCd

			END
		IF @@error <> 0 GOTO Error_Back

		-- ２２）
		-- 【A_日別INOUT時間売上F】 合算
		--	①存在チェック
	    SELECT @intwCnt = COUNT(*)
	    FROM A_日別INOUT時間売上F
	    WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcNewYmd 
	    IF @@error <> 0 GOTO Error_Back

		--	②データ更新処理
		IF @intwCnt = 0
			BEGIN
				-- 登録処理(合算先データなし)
				INSERT INTO A_日別INOUT時間売上F
					SELECT	A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, A_日別INOUT時間売上F.売上日, 
							A_日別INOUT時間売上F.INOUT区分, A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, 
							A_日別INOUT時間売上F.O組数, A_日別INOUT時間売上F.O客数, A_日別INOUT時間売上F.O金額, 
							A_日別INOUT時間売上F.S組数, A_日別INOUT時間売上F.S客数, A_日別INOUT時間売上F.S金額, 
							@UserID, @varSysDate
					FROM (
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
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd and A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, A_日別INOUT時間売上F.INOUT区分, 
									A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, WAK_履歴F.新売上日
						) A_日別INOUT時間売上F
					WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd AND A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
			END
		ELSE
			BEGIN
				-- 更新処理(合算先データあり)
				--		合算先データを更新(UPDATE)
				UPDATE A_日別INOUT時間売上F SET 
					A_日別INOUT時間売上F.O組数 = A_日別INOUT時間売上F.O組数 + A_日別INOUT時間売上F_合算元.O組数,
					A_日別INOUT時間売上F.O客数 = A_日別INOUT時間売上F.O客数 + A_日別INOUT時間売上F_合算元.O客数,
					A_日別INOUT時間売上F.O金額 = A_日別INOUT時間売上F.O金額 + A_日別INOUT時間売上F_合算元.O金額,
					A_日別INOUT時間売上F.S組数 = A_日別INOUT時間売上F.S組数 + A_日別INOUT時間売上F_合算元.S組数,
					A_日別INOUT時間売上F.S客数 = A_日別INOUT時間売上F.S客数 + A_日別INOUT時間売上F_合算元.S客数,
					A_日別INOUT時間売上F.S金額 = A_日別INOUT時間売上F.S金額 + A_日別INOUT時間売上F_合算元.S金額,
					A_日別INOUT時間売上F.ﾕｰｻﾞID = @UserID,
					A_日別INOUT時間売上F.更新日付 = @varSysDate
				FROM A_日別INOUT時間売上F
				INNER JOIN (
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
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
								AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日		-- 合算データと合算先データが同じ日は除く
							WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd and A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, A_日別INOUT時間売上F.INOUT区分, 
									A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, WAK_履歴F.新売上日
						) A_日別INOUT時間売上F_合算元
					ON A_日別INOUT時間売上F.企業CD = A_日別INOUT時間売上F_合算元.企業CD 
					AND A_日別INOUT時間売上F.店舗CD = A_日別INOUT時間売上F_合算元.店舗CD
					AND A_日別INOUT時間売上F.売上日 = A_日別INOUT時間売上F_合算元.売上日
					AND A_日別INOUT時間売上F.INOUT区分 = A_日別INOUT時間売上F_合算元.INOUT区分
					AND A_日別INOUT時間売上F.時間 = A_日別INOUT時間売上F_合算元.時間
					AND A_日別INOUT時間売上F.分 = A_日別INOUT時間売上F_合算元.分
				WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd AND A_日別INOUT時間売上F.店舗CD = @numcTenpoCd

				--		合算先データにない合算データを登録(INSERT)
				INSERT INTO A_日別INOUT時間売上F
					SELECT	A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, A_日別INOUT時間売上F.売上日, 
							A_日別INOUT時間売上F.INOUT区分, A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, 
							A_日別INOUT時間売上F.O組数, A_日別INOUT時間売上F.O客数, A_日別INOUT時間売上F.O金額, 
							A_日別INOUT時間売上F.S組数, A_日別INOUT時間売上F.S客数, A_日別INOUT時間売上F.S金額, 
							@UserID, @varSysDate
					FROM (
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
								AND WAK_履歴F.SESSIONID = @WkSessionId
								AND WAK_履歴F.作成日時 = @strcUpdCheckTime
							WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd and A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
							GROUP BY A_日別INOUT時間売上F.企業CD, A_日別INOUT時間売上F.店舗CD, A_日別INOUT時間売上F.INOUT区分, 
									A_日別INOUT時間売上F.時間, A_日別INOUT時間売上F.分, WAK_履歴F.新売上日
						) A_日別INOUT時間売上F
					WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd AND A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
					AND NOT EXISTS (
							SELECT * FROM A_日別INOUT時間売上F A_日別INOUT時間売上F_合算先 
							WHERE A_日別INOUT時間売上F_合算先.企業CD = A_日別INOUT時間売上F.企業CD 
							AND A_日別INOUT時間売上F_合算先.店舗CD = A_日別INOUT時間売上F.店舗CD 
							AND A_日別INOUT時間売上F_合算先.売上日 = A_日別INOUT時間売上F.売上日
							AND A_日別INOUT時間売上F_合算先.時間 = A_日別INOUT時間売上F.時間
							AND A_日別INOUT時間売上F_合算先.分 = A_日別INOUT時間売上F.分
						)
			END
		IF @@error <> 0 GOTO Error_Back
		
		-- ２３）
		-- 【A_取消ﾚｼｰﾄHF】 合算
		--	①登録処理 ※キー重複データを除いて全て登録（キー重複は基本的にありえない）
		INSERT INTO A_取消ﾚｼｰﾄHF
		SELECT A_取消ﾚｼｰﾄHF.企業CD, A_取消ﾚｼｰﾄHF.店舗CD, WAK_履歴F.新売上日 AS 売上日
			 , ﾚｼﾞNo, 会計日時, ﾚｼｰﾄNo, 取消区分, 取消元ﾚｼｰﾄNo, ﾚｼﾞ担当者CD, ﾚｼﾞ担当者名, 伝票No, ﾃｰﾌﾞﾙNo, 客数
			 , 席料, ｻｰﾋﾞｽ料, 外税消費税, 内税消費税, 端数値引金額, 単品値引金額, 小計値引金額, 合計後値引金額, 取消金額
			 , 取消後合計金額, ｵｰﾀﾞｰ金額, 商品計, 商品計内税分, 単品値引内税分, 席料内税分, ｻｰﾋﾞｽ料内税分, 小計値引内税分計
			 , 外税対象金額, 内税対象金額, 非課税対象金額, 取消元ﾚｼｰﾄ会計日時, 理由, @UserID, @varSysDate
		  FROM A_取消ﾚｼｰﾄHF
		 INNER JOIN WAK_履歴F
		    ON WAK_履歴F.企業CD = A_取消ﾚｼｰﾄHF.企業CD
		   AND WAK_履歴F.店舗CD = A_取消ﾚｼｰﾄHF.店舗CD
		   AND WAK_履歴F.旧売上日 = A_取消ﾚｼｰﾄHF.売上日
		   AND WAK_履歴F.新売上日 = @strcNewYmd
		   AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
		   AND WAK_履歴F.SESSIONID = @WkSessionId
		   AND WAK_履歴F.作成日時 = @strcUpdCheckTime
		 WHERE A_取消ﾚｼｰﾄHF.企業CD = @numcKigyoCd
		   AND A_取消ﾚｼｰﾄHF.店舗CD = @numcTenpoCd
		   AND NOT EXISTS
			   (SELECT *
				FROM A_取消ﾚｼｰﾄHF WK_ﾁｪｯｸ
				WHERE WK_ﾁｪｯｸ.企業CD = A_取消ﾚｼｰﾄHF.企業CD 
				AND WK_ﾁｪｯｸ.店舗CD   = A_取消ﾚｼｰﾄHF.店舗CD 
				AND WK_ﾁｪｯｸ.売上日   = WAK_履歴F.新売上日
				AND WK_ﾁｪｯｸ.ﾚｼﾞNo    = A_取消ﾚｼｰﾄHF.ﾚｼﾞNo
				AND WK_ﾁｪｯｸ.会計日時 = A_取消ﾚｼｰﾄHF.会計日時
				AND WK_ﾁｪｯｸ.ﾚｼｰﾄNo   = A_取消ﾚｼｰﾄHF.ﾚｼｰﾄNo
			   )

		-- ２４）
		-- 【A_取消ﾚｼｰﾄMF】 合算
		--	①登録処理 ※キー重複データを除いて全て登録（キー重複は基本的にありえない）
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
		     A_取消ﾚｼｰﾄMF.企業CD
		     , A_取消ﾚｼｰﾄMF.店舗CD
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
		  FROM A_取消ﾚｼｰﾄMF
		 INNER JOIN WAK_履歴F
		    ON WAK_履歴F.企業CD = A_取消ﾚｼｰﾄMF.企業CD
		   AND WAK_履歴F.店舗CD = A_取消ﾚｼｰﾄMF.店舗CD
		   AND WAK_履歴F.旧売上日 = A_取消ﾚｼｰﾄMF.売上日
		   AND WAK_履歴F.新売上日 = @strcNewYmd
		   AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
		   AND WAK_履歴F.SESSIONID = @WkSessionId
		   AND WAK_履歴F.作成日時 = @strcUpdCheckTime
		 WHERE A_取消ﾚｼｰﾄMF.企業CD = @numcKigyoCd
		   AND A_取消ﾚｼｰﾄMF.店舗CD = @numcTenpoCd
		   AND NOT EXISTS
			   (SELECT *
				FROM A_取消ﾚｼｰﾄMF WK_ﾁｪｯｸ
				WHERE WK_ﾁｪｯｸ.企業CD = A_取消ﾚｼｰﾄMF.企業CD 
				AND WK_ﾁｪｯｸ.店舗CD   = A_取消ﾚｼｰﾄMF.店舗CD 
				AND WK_ﾁｪｯｸ.売上日   = WAK_履歴F.新売上日
				AND WK_ﾁｪｯｸ.ﾚｼﾞNo    = A_取消ﾚｼｰﾄMF.ﾚｼﾞNo
				AND WK_ﾁｪｯｸ.会計日時 = A_取消ﾚｼｰﾄMF.会計日時
				AND WK_ﾁｪｯｸ.ﾚｼｰﾄNo   = A_取消ﾚｼｰﾄMF.ﾚｼｰﾄNo
				AND WK_ﾁｪｯｸ.行番号   = A_取消ﾚｼｰﾄMF.行番号
			   )


		-- 各売上テーブル削除・WAK_履歴F更新
		IF @strcNewYmd <> ''
		BEGIN

			-- A_日別ﾁｹｯﾄ売上F 削除
			DELETE FROM A_日別ﾁｹｯﾄ売上F
			FROM A_日別ﾁｹｯﾄ売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別ﾁｹｯﾄ売上F.企業CD
				AND WAK_履歴F.店舗CD = A_日別ﾁｹｯﾄ売上F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別ﾁｹｯﾄ売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @numcKigyoCd and A_日別ﾁｹｯﾄ売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別ﾒﾆｭｰF 削除
			DELETE FROM A_日別ﾒﾆｭｰF
			FROM A_日別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別時間別ﾒﾆｭｰF 削除
			DELETE FROM A_日別時間別ﾒﾆｭｰF
			FROM A_日別時間別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別時間別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = A_日別時間別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別時間別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_日別時間別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別ﾒﾆｭｰﾌﾘｰ集計F 削除
			DELETE FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
			FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
				AND WAK_履歴F.店舗CD = A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @numcKigyoCd and A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別INOUTﾒﾆｭｰF 削除
			DELETE FROM A_日別INOUTﾒﾆｭｰF
			FROM A_日別INOUTﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別INOUTﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = A_日別INOUTﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別INOUTﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @numcKigyoCd and A_日別INOUTﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別INOUT時間別ﾒﾆｭｰF 削除
			DELETE FROM A_日別INOUT時間別ﾒﾆｭｰF
			FROM A_日別INOUT時間別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別INOUT時間別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = A_日別INOUT時間別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別INOUT時間別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別時間売上F 削除
			DELETE FROM A_日別時間売上F
			FROM A_日別時間売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別時間売上F.企業CD
				AND WAK_履歴F.店舗CD = A_日別時間売上F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別時間売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別時間売上F.企業CD = @numcKigyoCd and A_日別時間売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back
			
			-- A_日別売上F 削除
			DELETE FROM A_日別売上F
			FROM A_日別売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別売上F.企業CD
				AND WAK_履歴F.店舗CD = A_日別売上F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別売上F.企業CD = @numcKigyoCd and A_日別売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別売上支払明細F 削除
			DELETE FROM A_日別売上支払明細F
			FROM A_日別売上支払明細F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別売上支払明細F.企業CD
				AND WAK_履歴F.店舗CD = A_日別売上支払明細F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別売上支払明細F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別売上支払明細F.企業CD = @numcKigyoCd and A_日別売上支払明細F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別値引明細F 削除
			DELETE FROM A_日別値引明細F
			FROM A_日別値引明細F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別値引明細F.企業CD
				AND WAK_履歴F.店舗CD = A_日別値引明細F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別値引明細F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別値引明細F.企業CD = @numcKigyoCd and A_日別値引明細F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別AG売上F 削除
			DELETE FROM A_日別AG売上F
			FROM A_日別AG売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別AG売上F.企業CD
				AND WAK_履歴F.店舗CD = A_日別AG売上F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別AG売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別AG売上F.企業CD = @numcKigyoCd and A_日別AG売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別時間別客層F 削除
			DELETE FROM A_日別時間別客層F
			FROM A_日別時間別客層F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別時間別客層F.企業CD
				AND WAK_履歴F.店舗CD = A_日別時間別客層F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別時間別客層F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別時間別客層F.企業CD = @numcKigyoCd and A_日別時間別客層F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別時間別客層2017F 削除
			DELETE FROM A_日別時間別客層2017F
			FROM A_日別時間別客層2017F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別時間別客層2017F.企業CD
				AND WAK_履歴F.店舗CD = A_日別時間別客層2017F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別時間別客層2017F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別時間別客層2017F.企業CD = @numcKigyoCd and A_日別時間別客層2017F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別客層F 削除
			DELETE FROM A_日別客層F
			FROM A_日別客層F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別客層F.企業CD
				AND WAK_履歴F.店舗CD = A_日別客層F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別客層F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別客層F.企業CD = @numcKigyoCd and A_日別客層F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_ｻﾝｴﾊﾞｰ会計F 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ会計F
			FROM A_ｻﾝｴﾊﾞｰ会計F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ会計F.企業CD
				AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ会計F.店舗CD
				AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ会計F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_ｻﾝｴﾊﾞｰ会計F.企業CD = @numcKigyoCd and A_ｻﾝｴﾊﾞｰ会計F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_ｻﾝｴﾊﾞｰ日報報告F 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ日報報告F
			FROM A_ｻﾝｴﾊﾞｰ日報報告F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ日報報告F.企業CD
				AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD
				AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ日報報告F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_ｻﾝｴﾊﾞｰ日報報告F.企業CD = @numcKigyoCd and A_ｻﾝｴﾊﾞｰ日報報告F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_ｻﾝｴﾊﾞｰ売上伝票HF 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
			FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD
				AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD
				AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票HF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_ｻﾝｴﾊﾞｰ売上伝票HF.企業CD = @numcKigyoCd and A_ｻﾝｴﾊﾞｰ売上伝票HF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_ｻﾝｴﾊﾞｰ売上伝票MF 削除
			DELETE FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
			FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD
				AND WAK_履歴F.店舗CD = A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD
				AND WAK_履歴F.旧売上日 = A_ｻﾝｴﾊﾞｰ売上伝票MF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_ｻﾝｴﾊﾞｰ売上伝票MF.企業CD = @numcKigyoCd and A_ｻﾝｴﾊﾞｰ売上伝票MF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_ｴﾗｰ日別ﾒﾆｭｰF 削除
			DELETE FROM A_ｴﾗｰ日別ﾒﾆｭｰF
			FROM A_ｴﾗｰ日別ﾒﾆｭｰF
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD
				AND WAK_履歴F.店舗CD = A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD
				AND WAK_履歴F.旧売上日 = A_ｴﾗｰ日別ﾒﾆｭｰF.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @numcKigyoCd and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別売上支払明細F2 削除
			DELETE FROM A_日別売上支払明細F2
			FROM A_日別売上支払明細F2
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別売上支払明細F2.企業CD
				AND WAK_履歴F.店舗CD = A_日別売上支払明細F2.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別売上支払明細F2.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別売上支払明細F2.企業CD = @numcKigyoCd and A_日別売上支払明細F2.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別値引明細F2 削除
			DELETE FROM A_日別値引明細F2
			FROM A_日別値引明細F2
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別値引明細F2.企業CD
				AND WAK_履歴F.店舗CD = A_日別値引明細F2.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別値引明細F2.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別値引明細F2.企業CD = @numcKigyoCd and A_日別値引明細F2.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別ｸﾚｼﾞｯﾄ売上F 削除
			DELETE FROM A_日別ｸﾚｼﾞｯﾄ売上F
			FROM A_日別ｸﾚｼﾞｯﾄ売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別ｸﾚｼﾞｯﾄ売上F.企業CD
				AND WAK_履歴F.店舗CD = A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別ｸﾚｼﾞｯﾄ売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @numcKigyoCd and A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日別売上F2 削除
			DELETE FROM A_日別売上F2
			FROM A_日別売上F2
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別売上F2.企業CD
				AND WAK_履歴F.店舗CD = A_日別売上F2.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別売上F2.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別売上F2.企業CD = @numcKigyoCd and A_日別売上F2.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back
			
			-- A_日別INOUT時間売上F 削除
			DELETE FROM A_日別INOUT時間売上F
			FROM A_日別INOUT時間売上F
			INNER JOIN WAK_履歴F
				ON WAK_履歴F.企業CD = A_日別INOUT時間売上F.企業CD
				AND WAK_履歴F.店舗CD = A_日別INOUT時間売上F.店舗CD
				AND WAK_履歴F.旧売上日 = A_日別INOUT時間売上F.売上日
				AND WAK_履歴F.新売上日 = @strcNewYmd
				AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
				AND WAK_履歴F.SESSIONID = @WkSessionId
				AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日別INOUT時間売上F.企業CD = @numcKigyoCd and A_日別INOUT時間売上F.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back
			
			-- A_取消ﾚｼｰﾄHF 削除
			DELETE FROM A_取消ﾚｼｰﾄHF
			  FROM A_取消ﾚｼｰﾄHF
			 INNER JOIN WAK_履歴F
			    ON WAK_履歴F.企業CD    = A_取消ﾚｼｰﾄHF.企業CD
			   AND WAK_履歴F.店舗CD    = A_取消ﾚｼｰﾄHF.店舗CD
			   AND WAK_履歴F.旧売上日  = A_取消ﾚｼｰﾄHF.売上日
			   AND WAK_履歴F.新売上日  = @strcNewYmd
			   AND WAK_履歴F.処理ﾌﾗｸﾞ  = 1
			   AND WAK_履歴F.SESSIONID = @WkSessionId
			   AND WAK_履歴F.作成日時  = @strcUpdCheckTime
			   AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			 WHERE A_取消ﾚｼｰﾄHF.企業CD = @numcKigyoCd
			   AND A_取消ﾚｼｰﾄHF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_取消ﾚｼｰﾄMF 削除
			DELETE FROM A_取消ﾚｼｰﾄMF
			  FROM A_取消ﾚｼｰﾄMF
			 INNER JOIN WAK_履歴F
			    ON WAK_履歴F.企業CD    = A_取消ﾚｼｰﾄMF.企業CD
			   AND WAK_履歴F.店舗CD    = A_取消ﾚｼｰﾄMF.店舗CD
			   AND WAK_履歴F.旧売上日  = A_取消ﾚｼｰﾄMF.売上日
			   AND WAK_履歴F.新売上日  = @strcNewYmd
			   AND WAK_履歴F.処理ﾌﾗｸﾞ  = 1
			   AND WAK_履歴F.SESSIONID = @WkSessionId
			   AND WAK_履歴F.作成日時  = @strcUpdCheckTime
			   AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			 WHERE A_取消ﾚｼｰﾄMF.企業CD = @numcKigyoCd
			   AND A_取消ﾚｼｰﾄMF.店舗CD = @numcTenpoCd
			IF @@error <> 0 GOTO Error_Back

			-- A_日報事前入力Fの更新（削除した売上日の合算済み区分を0で更新）
			UPDATE A_日報事前入力F 
			SET 合算済み区分 = 0  --(未合算)
				, ﾕｰｻﾞID = @UserID
				, 更新日付 = @varSysDate
			FROM A_日報事前入力F
			INNER JOIN WAK_履歴F
			   ON WAK_履歴F.企業CD    = A_日報事前入力F.企業CD
			  AND WAK_履歴F.店舗CD    = A_日報事前入力F.店舗CD
			  AND WAK_履歴F.旧売上日  = A_日報事前入力F.売上日
			  AND WAK_履歴F.新売上日  = @strcNewYmd
			  AND WAK_履歴F.処理ﾌﾗｸﾞ  = 1
			  AND WAK_履歴F.SESSIONID = @WkSessionId
			  AND WAK_履歴F.作成日時  = @strcUpdCheckTime
			  AND WAK_履歴F.旧売上日 <> WAK_履歴F.新売上日
			WHERE A_日報事前入力F.企業CD = @numcKigyoCd
			  AND A_日報事前入力F.店舗CD = @numcTenpoCd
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
					  	AND WAK_履歴F.処理ﾌﾗｸﾞ = 1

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
					AND WAK_履歴F.新売上日 = @strcNewYmd
					AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
					AND WAK_履歴F.SESSIONID = @WkSessionId  AND WAK_履歴F.作成日時 = @strcUpdCheckTime
					WHERE AK_履歴F.企業CD = @numcKigyoCd AND AK_履歴F.店舗CD = @numcTenpoCd AND AK_履歴F.新売上日 = @strcNewYmd

					SELECT @numRowCount = @@rowcount + @numRowCount

					
					INSERT INTO AK_履歴F (企業CD,店舗CD,旧売上日,新売上日,売上額,ﾕｰｻﾞｰID,更新日付)
					 SELECT WAK_履歴F.企業CD,WAK_履歴F.店舗CD,WAK_履歴F.旧売上日,WAK_履歴F.新売上日,WAK_履歴F.売上額,@UserID,@varSysDate 
					  FROM WAK_履歴F
			 			WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.新売上日 = @strcNewYmd
					  	AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime					  	
						AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
					    AND NOT EXISTS
						(SELECT * FROM AK_履歴F
						WHERE AK_履歴F.企業CD = WAK_履歴F.企業CD 
						AND AK_履歴F.店舗CD = WAK_履歴F.店舗CD 
						AND AK_履歴F.旧売上日 = WAK_履歴F.旧売上日
						AND AK_履歴F.新売上日 = WAK_履歴F.新売上日
					    )

					SELECT @numRowCount = @@rowcount + @numRowCount

				END
			IF @@error <> 0 GOTO Error_Back

			-- 売上日をWAK_履歴Fより取得
			-- G_売上出庫対象F 登録(旧売上日)
			IF @numRowCount <> 0
				BEGIN
					DECLARE csrUriageSyukko CURSOR FOR
				
					/* 対象データ取得 */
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

