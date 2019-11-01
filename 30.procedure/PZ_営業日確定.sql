if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_営業日確定]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_営業日確定]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_営業日確定
	@UserID 							varchar(8),		/* ﾕｰｻﾞID */
	@TimeStump 							varchar(19)		/* 更新日付 */
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_営業日確定
//  機能概要  : 新売上日に妥当な年月日が設定がされている場合、
//            : 各売上テーブル登録・各売上保留テーブル削除・AK_履歴F更新。
//            : 新売上日が'9999/99/99'設定されている(削除)場合、
//            : 各売上保留テーブル削除・AK_履歴F更新。
//            : 新売上日が''設定されている場合、処理なし。
//  引数      : ﾕｰｻﾞID(@UserID), 更新日付(@TimeStump)
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError)
//  備考      : 作業中のAK_履歴Fの更新日付には '*' + ｾｯｼｮﾝIDが設定
//  更新履歴  : 2003/02/27 Ver 001 by 不老
//            : 2003/06/10 Rev 3.6.10 by 山村 更新日付、ﾕｰｻﾞIDは更新しないように修正
//            : 2004/11/10 Rev 4.11.10 by 山村 ｻﾝｴﾊﾞｰ対応
//            : 2005/02/09 Rev 5.2.9 by 山村 値引明細対応
//            : 2006/05/16 Rev 6.5.16 by 山村 AG,時間別ﾒﾆｭｰ,客層,時間別客層 対応
//　        　: 2008/10/20 Rev 8.10.20 by 安倍 券売機(ICカード対応)よる日別支払明細Fの変更に対応
//　        　: 2008/10/30 Rec 8.10.30 by 大庭 NEC-i連携に伴うA_日別売上支払明細F2,A_日別値引明細F2,A_ｴﾗｰ日別ﾒﾆｭｰFの追加対応
//　        　: 2011/09/27 Rec 11.9.27 by 土井 A_日別売上Fの「値割引税」項目追加対応
//　        　: Rev 12.2.15 クレジット集計追加対応 by 土井 
//　        　: Rev 13.2.12 A_日別売上F2集計追加対応 by 土井 
//　        　: Rev 16.2.26 テーブル追加対応（A_取消ﾚｼｰﾄHF、A_取消ﾚｼｰﾄMF）、項目追加対応（A_日別売上F2） by 鈴木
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

/*------------*/
/* 営業日確定 */
/*------------*/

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

		-- 新売上日に妥当な年月日が設定がされている場合、各売上テーブル登録更新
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

			-- A_日別ﾁｹｯﾄ売上F 登録
			INSERT INTO A_日別ﾁｹｯﾄ売上F
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
			           ﾁｹｯﾄCD, ﾁｹｯﾄ名称, 件数, 金額, @UserID, @varSysDate
			      FROM AK_日別ﾁｹｯﾄ売上F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd 
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別ﾒﾆｭｰF,A_日別時間別ﾒﾆｭｰF 登録
			execute @ret=PZ_ﾒﾆｭｰ名称付替処理 @numcKigyoCd,@numcTenpoCd,@strcOldYmd,@strcNewYmd,0
			IF @ret <> 0 GOTO Error_RollBack
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間売上F 登録
			INSERT INTO A_日別時間売上F
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
			           時間, 分, O組数, O客数, O金額, S組数, S客数, S金額, ﾕｰｻﾞID, 更新日付
			      FROM AK_日別時間売上F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ会計F 登録
			INSERT INTO A_ｻﾝｴﾊﾞｰ会計F
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 送料, 社員CD, ﾕｰｻﾞID, 更新日付
			      FROM AK_ｻﾝｴﾊﾞｰ会計F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ日報報告F 登録
			INSERT INTO A_ｻﾝｴﾊﾞｰ日報報告F
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 
			           ｺｰﾋｰﾁｹｯﾄ販売枚数, ｺｰﾋｰﾁｹｯﾄ回収枚数, DMﾁｹｯﾄ回収枚数, 別注ｷﾞﾌﾄｾｯﾄ数, 別注ｷﾞﾌﾄ金額,
			           無料試飲券回収枚数, その他販促券回収枚数, ﾕｰｻﾞID, 更新日付
			      FROM AK_ｻﾝｴﾊﾞｰ日報報告F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ売上伝票HF 登録
			INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票HF
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 
			           伝票時間帯, 連番, 売上区分, 入力方法, 客数, 伝票ﾏｽﾀ合計金額, 伝票合計金額, ﾁｹｯﾄ枚数, ｾｯﾄ数, ﾕｰｻﾞID, 更新日付
			      FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｻﾝｴﾊﾞｰ売上伝票MF 登録
			INSERT INTO A_ｻﾝｴﾊﾞｰ売上伝票MF
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 
			           伝票時間帯, 連番, 行番号, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門CD, ﾒﾆｭｰ部門名称, ﾒﾆｭｰCD, ﾒﾆｭｰ名称, 
			           数量, 増量, 内容量, ﾏｽﾀ単価, 単価, 原価, 金額, ﾕｰｻﾞID, 更新日付
			      FROM AK_ｻﾝｴﾊﾞｰ売上伝票MF
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別AG売上F 登録
			INSERT INTO A_日別AG売上F
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 
			           客数1, 金額1, 客数2, 金額2, 客数3, 金額3, 客数4, 金額4, 客数5, 金額5, 客数6, 金額6, 客数7, 金額7, 客数8, 金額8, 客数9, 金額9, 客数10, 金額10,
			           客数11, 金額11, 客数12, 金額12, 客数13, 金額13, 客数14, 金額14, 客数15, 金額15, 客数16, 金額16, 客数17, 金額17, 客数18, 金額18, 客数19, 金額19, 客数20, 金額20,
			           客数21, 金額21, 客数22, 金額22, 客数23, 金額23, 客数24, 金額24, 客数25, 金額25, 客数26, 金額26, 客数27, 金額27, 客数28, 金額28, 客数29, 金額29, 客数30, 金額30,
			           客数31, 金額31, 客数32, 金額32, 客数33, 金額33, 客数34, 金額34, 客数35, 金額35, 客数36, 金額36, 客数37, 金額37, 客数38, 金額38, 客数39, 金額39, 客数40, 金額40,
			           客数41, 金額41, 客数42, 金額42, 客数43, 金額43, 客数44, 金額44, 客数45, 金額45, 客数46, 金額46, 客数47, 金額47, 客数48, 金額48, 客数49, 金額49, 客数50, 金額50,
			           客数51, 金額51, 客数52, 金額52, 客数53, 金額53, 客数54, 金額54, 客数55, 金額55, 客数56, 金額56, 客数57, 金額57, 客数58, 金額58, 客数59, 金額59, 客数60, 金額60,
			           客数61, 金額61, 客数62, 金額62, 客数63, 金額63, 客数64, 金額64, 客数65, 金額65, 客数66, 金額66, 客数67, 金額67, 客数68, 金額68, 客数69, 金額69, 客数70, 金額70,
			           客数71, 金額71, 客数72, 金額72, 客数73, 金額73, 客数74, 金額74, 客数75, 金額75, 客数76, 金額76, 客数77, 金額77, 客数78, 金額78, 客数79, 金額79, 客数80, 金額80,
			           客数81, 金額81, 客数82, 金額82, 客数83, 金額83, 客数84, 金額84, 客数85, 金額85, 客数86, 金額86, 客数87, 金額87, 客数88, 金額88, 客数89, 金額89, 客数90, 金額90,
			           客数91, 金額91, 客数92, 金額92, 客数93, 金額93, 客数94, 金額94, 客数95, 金額95, 客数96, 金額96, 客数97, 金額97, 客数98, 金額98, 客数99, 金額99, 客数999, 金額999,
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別AG売上F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別時間別客層F 登録
			INSERT INTO A_日別時間別客層F
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 
			           時間帯区分, 客層CD, 組数, 客数, 金額, 男性人数, 女性人数, 子供人数, 
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別時間別客層F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別客層F 登録
			INSERT INTO A_日別客層F
			    SELECT 企業CD, 店舗CD, @strcNewYmd, 
			           客層CD, 組数, 客数, 金額, 
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別客層F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack


			-- A_日別売上F 登録更新前処理(企業情報取得)
			SELECT @numKessanMm = 決算月,
			       @numKessanDd = 決算日,
			       @strSyuDd    = 週初日,
			       @numSyuWd    = 週初曜日,
			       @numNendoF   = 年度ﾌﾗｸﾞ,
			       @numGetudoF  = 月度ﾌﾗｸﾞ
			  FROM M_企業
			 WHERE 企業CD = @numcKigyoCd
			IF @@error <> 0 GOTO Error_RollBack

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
			IF @@error <> 0 GOTO Error_RollBack
			IF @intwCnt = 0
				SET @numKyujituKbn = CASE @numYoubiKbn
										WHEN 7 THEN 1
										WHEN 1 THEN 2
										ELSE 0
									END
			ELSE
				SET @numKyujituKbn = 2

			-- A_日別売上F 登録更新
			INSERT INTO A_日別売上F
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
			           @numUriNendo, @numSyuCd, @numYoubiKbn, @numKyujituKbn, 天候, 総売上, 割引件数, 割引金額,
			           値引件数, 値引金額, 販促券件数, 販促券金額, ｻｰﾋﾞｽ料, 純売上,
			           外税対象売上, 内税対象売上, 非課税対象売上, 消費税, 内税消費税, 組数, 客数,
			           現金売上件数, 現金売上金額, ｸﾚｼﾞｯﾄ売上件数, ｸﾚｼﾞｯﾄ売上金額, 金券売上件数, 金券売上金額,
			           ｸｰﾎﾟﾝ売上釣銭あり件数, ｸｰﾎﾟﾝ売上釣銭あり金額, ｸｰﾎﾟﾝ売上釣銭なし件数, ｸｰﾎﾟﾝ売上釣銭なし金額,
			           掛売売上件数, 掛売売上金額, 端数値引件数, 端数値引金額, 戻し件数, 戻し金額,
			           訂正件数, 訂正金額, 準備金, 入金件数, 入金金額, 出金件数, 出金金額, 返金件数, 返金金額, ﾚｼﾞ残高,
			           銀行入金額, 釣銭回収額, 過不足, 仕入準備金, 仕入金, 繰越準備金, 入金後過不足,
			           金種10000, 金種5000, 金種2000, 金種1000, 金種500, 金種100, 金種50, 金種10, 金種5, 金種1,値割引税,
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別売上F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上支払明細F 登録更新
			INSERT INTO A_日別売上支払明細F
			    SELECT 企業CD, 店舗CD, @strcNewYmd,計0回数, 計0金額,
			           計1回数, 計1金額, 計2回数, 計2金額, 計3回数, 計3金額, 計4回数, 計4金額, 計5回数, 計5金額,
			           計6回数, 計6金額, 計7回数, 計7金額, 計8回数, 計8金額, 計9回数, 計9金額, 計10回数, 計10金額,
			           計11回数, 計11金額, 計12回数, 計12金額, 計13回数, 計13金額, 計14回数, 計14金額, 計15回数, 計15金額,
			           計16回数, 計16金額, 計17回数, 計17金額, 計18回数, 計18金額, 計19回数, 計19金額, 計20回数, 計20金額,
			           計21回数, 計21金額,
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別売上支払明細F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別値引明細F 登録更新
			INSERT INTO A_日別値引明細F
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
			           単品値引回数, 単品値引金額, 値引1回数, 値引1金額, 値引2回数, 値引2金額, 値引3回数, 値引3金額,
			           値引4回数, 値引4金額, 値引5回数, 値引5金額, 値引6回数, 値引6金額, 値引7回数, 値引7金額, 
			           値引8回数, 値引8金額, 値引9回数, 値引9金額, 値引10回数, 値引10金額, 値引11回数, 値引11金額,
			           値引12回数, 値引12金額, 値引13回数, 値引13金額, 値引14回数, 値引14金額, 値引15回数, 値引15金額,
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別値引明細F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_ｴﾗｰ日別ﾒﾆｭｰF 登録
			INSERT INTO A_ｴﾗｰ日別ﾒﾆｭｰF
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
			           ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
			           数量, 売価, 原価, 売価金額, 原価金額, 確認ﾌﾗｸﾞ, ﾕｰｻﾞID, 更新日付
			      FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上支払明細F2 登録
			INSERT INTO A_日別売上支払明細F2
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
				       計22回数, 計22金額, 計23回数, 計23金額, 計24回数, 計24金額, 計25回数, 計25金額, 計26回数, 計26金額, 
					   計27回数, 計27金額, 計28回数, 計28金額, 計29回数, 計29金額, 計30回数, 計30金額, 計31回数, 計31金額, 
					   計32回数, 計32金額, 計33回数, 計33金額, 計34回数, 計34金額, 計35回数, 計35金額, 計36回数, 計36金額, 
					   計37回数, 計37金額, 計38回数, 計38金額, 計39回数, 計39金額, 計40回数, 計40金額, 計41回数, 計41金額, 
					   計42回数, 計42金額, 
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別売上支払明細F2
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別値引明細2F 登録
			INSERT INTO A_日別値引明細F2
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
					   値引16回数, 値引16金額, 値引17回数, 値引17金額, 値引18回数, 値引18金額, 値引19回数, 値引19金額, 
					   値引20回数, 値引20金額, 値引21回数, 値引21金額, 値引22回数, 値引22金額, 値引23回数, 値引23金額, 
					   値引24回数, 値引24金額, 値引25回数, 値引25金額, 値引26回数, 値引26金額, 値引27回数, 値引27金額, 
					   値引28回数, 値引28金額, 値引29回数, 値引29金額, 値引30回数, 値引30金額, 値引31回数, 値引31金額, 
					   値引32回数, 値引32金額, 値引33回数, 値引33金額, 値引34回数, 値引34金額, 値引35回数, 値引35金額, 
					   値引36回数, 値引36金額, 値引37回数, 値引37金額, 値引38回数, 値引38金額, 値引39回数, 値引39金額, 
					   値引40回数, 値引40金額, 値引41回数, 値引41金額, 値引42回数, 値引42金額, 値引43回数, 値引43金額, 
					   値引44回数, 値引44金額, 値引45回数, 値引45金額, 値引46回数, 値引46金額, 値引47回数, 値引47金額, 
					   値引48回数, 値引48金額, 値引49回数, 値引49金額, 値引50回数, 値引50金額, 値引51回数, 値引51金額, 
					   値引52回数, 値引52金額, 値引53回数, 値引53金額, 値引54回数, 値引54金額, 値引55回数, 値引55金額, 
					   値引56回数, 値引56金額, 値引57回数, 値引57金額, 値引58回数, 値引58金額, 値引59回数, 値引59金額, 
					   値引60回数, 値引60金額, 値引61回数, 値引61金額, 値引62回数, 値引62金額, 値引63回数, 値引63金額, 
					   値引64回数, 値引64金額, 値引65回数, 値引65金額, 値引66回数, 値引66金額, 値引67回数, 値引67金額, 
					   値引68回数, 値引68金額, 値引69回数, 値引69金額, 値引70回数, 値引70金額, 値引71回数, 値引71金額, 
					   値引72回数, 値引72金額, 値引73回数, 値引73金額, 値引74回数, 値引74金額, 値引75回数, 値引75金額, 
					   値引76回数, 値引76金額, 値引77回数, 値引77金額, 値引78回数, 値引78金額, 値引79回数, 値引79金額, 
					   値引80回数, 値引80金額, 値引81回数, 値引81金額, 値引82回数, 値引82金額, 値引83回数, 値引83金額, 
					   値引84回数, 値引84金額, 値引85回数, 値引85金額, 値引86回数, 値引86金額, 値引87回数, 値引87金額, 
					   値引88回数, 値引88金額, 値引89回数, 値引89金額, 値引90回数, 値引90金額, 値引91回数, 値引91金額,
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別値引明細F2
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack			
			
			-- A_日別ｸﾚｼﾞｯﾄ売上F 登録
			INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F
			    SELECT 企業CD, 店舗CD, @strcNewYmd,
				   ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, 件数, 金額, ｷｬﾝｾﾙ件数, ｷｬﾝｾﾙ金額, 
			           ﾕｰｻﾞID, 更新日付
			      FROM AK_日別ｸﾚｼﾞｯﾄ売上F
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_日別売上F2 登録
			INSERT INTO A_日別売上F2
			SELECT 企業CD, 店舗CD, @strcNewYmd
			     , 販促対象売上, 立替金, 領収証発行金額, 報告除外数, 報告除外金額, 店内飲食合計内税抜, 店内飲食合計内税込
			     , 店内飲食外税対象, 店内飲食内税対象内税抜, 店内飲食内税対象内税込, 店内飲食非課税対象, ﾃｲｸｱｳﾄ合計内税抜
			     , ﾃｲｸｱｳﾄ合計内税込, ﾃｲｸｱｳﾄ外税対象, ﾃｲｸｱｳﾄ内税対象内税抜, ﾃｲｸｱｳﾄ内税対象内税込, ﾃｲｸｱｳﾄ非課税対象, 店頭売上合計内税抜
			     , 店頭売上合計内税込, 店頭売上外税対象, 店頭売上内税対象内税抜, 店頭売上内税対象内税込, 店頭売上非課税対象
			     , 店内飲食客数, ﾃｲｸｱｳﾄ客数, 店内飲食のみ取引客数, ﾃｲｸｱｳﾄのみ取引客数, ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数, ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額
			     , 会計前一括取消件数, 会計前一括取消金額, ﾕｰｻﾞID, 更新日付
			  FROM AK_日別売上F2
			 WHERE 企業CD = @numcKigyoCd
			   AND 店舗CD = @numcTenpoCd
			   AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- A_取消ﾚｼｰﾄHF 登録
			INSERT INTO A_取消ﾚｼｰﾄHF
			    SELECT 企業CD,店舗CD,@strcNewYmd,ﾚｼﾞNo,会計日時,ﾚｼｰﾄNo,取消区分,取消元ﾚｼｰﾄNo,ﾚｼﾞ担当者CD,ﾚｼﾞ担当者名,伝票No,ﾃｰﾌﾞﾙNo,客数
				    ,席料,ｻｰﾋﾞｽ料,外税消費税,内税消費税,端数値引金額,単品値引金額,小計値引金額,合計後値引金額,取消金額
					,取消後合計金額,ｵｰﾀﾞｰ金額,商品計,商品計内税分,単品値引内税分,席料内税分,ｻｰﾋﾞｽ料内税分,小計値引内税分計
					,外税対象金額,内税対象金額,非課税対象金額,取消元ﾚｼｰﾄ会計日時,理由,ﾕｰｻﾞID,更新日付
			      FROM AK_取消ﾚｼｰﾄHF
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack
			
			-- A_取消ﾚｼｰﾄMF 登録
			INSERT INTO A_取消ﾚｼｰﾄMF
			    SELECT 企業CD,店舗CD,@strcNewYmd,ﾚｼﾞNo,会計日時,ﾚｼｰﾄNo,行番号,ﾒﾆｭｰ取消区分,ﾒﾆｭｰCD,ﾒﾆｭｰ名称,消費税区分,数量,金額,ﾕｰｻﾞID,更新日付
			      FROM AK_取消ﾚｼｰﾄMF
			     WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

		END

		-- 各売上保留テーブル削除・AK_履歴F更新
		IF @strcNewYmd <> ''
		BEGIN

			-- AK_日別ﾁｹｯﾄ売上F 削除
			DELETE FROM AK_日別ﾁｹｯﾄ売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別ﾒﾆｭｰF 削除
			DELETE FROM AK_日別ﾒﾆｭｰF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別時間売上F 削除
			DELETE FROM AK_日別時間売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別売上F 削除
			DELETE FROM AK_日別売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別売上支払明細F 削除
			DELETE FROM AK_日別売上支払明細F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別値引明細F 削除
			DELETE FROM AK_日別値引明細F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別AG売上F 削除
			DELETE FROM AK_日別AG売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別時間別客層F 削除
			DELETE FROM AK_日別時間別客層F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別客層F 削除
			DELETE FROM AK_日別客層F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別時間別ﾒﾆｭｰF 削除
			DELETE FROM AK_日別時間別ﾒﾆｭｰF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_ｻﾝｴﾊﾞｰ会計F 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ会計F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_ｻﾝｴﾊﾞｰ日報報告F 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ日報報告F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_ｻﾝｴﾊﾞｰ売上伝票HF 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ売上伝票HF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_ｻﾝｴﾊﾞｰ売上伝票MF 削除
			DELETE FROM AK_ｻﾝｴﾊﾞｰ売上伝票MF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_ｴﾗｰ日別ﾒﾆｭｰF 削除
			DELETE FROM AK_ｴﾗｰ日別ﾒﾆｭｰF
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別売上支払明細F2 削除
			DELETE FROM AK_日別売上支払明細F2
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別値引明細F2 削除
			DELETE FROM AK_日別値引明細F2
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別ｸﾚｼﾞｯﾄ売上F 削除
			DELETE FROM AK_日別ｸﾚｼﾞｯﾄ売上F
			 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
			IF @@error <> 0 GOTO Error_RollBack

			-- AK_日別売上F2 削除
			DELETE FROM AK_日別売上F2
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

