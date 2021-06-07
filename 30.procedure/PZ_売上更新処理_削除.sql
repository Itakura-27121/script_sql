if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PZ_売上更新処理_削除]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PZ_売上更新処理_削除]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PZ_売上更新処理_削除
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
	@WkSessionId						varchar(20)		/* WKｾｯｼｮﾝID */
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名    : PZ_売上更新処理_削除
//  機能概要  : 新売上日が'9999/99/99'設定されている(削除)場合、
//            : 各売上テーブル削除・AK_履歴F更新。
//  引数      : 上記参照
//  戻り値    : ｴﾗｰｺｰﾄﾞ(@intError)	0：正常終了、1：重複ｴﾗｰ、2：他ﾕｰｻﾞ更新ｴﾗｰ
//  備考      : 作業中データの更新日付（AK_履歴F：引数の更新日付）には '*' + ｾｯｼｮﾝIDが設定
//  更新履歴  : Rev 13.3.26  新規作成 by 高木
//            : Rev 13.6.6   by esaki  G_売上出庫対象Fの登録処理を追加
//            : Rev 16.2.26  テーブル追加対応（A_取消ﾚｼｰﾄHF、A_取消ﾚｼｰﾄMF）、項目追加対応（A_日別売上F2） by 鈴木
//            : Rev 17.3.24  No.16_083 TECPOS 客層別売上集信対応(s-7) 日別時間別客層2017Fに関する処理を追加 by 八太
//            : Rev 17.6.8   No.17_006 売上日更新機能の完全削除対応(s-686) by ishikawa
//            : Rev 18.1.19  No.17_084 売上日報、金種入力対応(s-812) by 吉村み
//            : Rev 18.4.12  No.18_019 売上データダウンロード項目追加の件(s-843) by 藤本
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

DECLARE @strCheckTableUpdTime			varchar(19)		/* 他ユーザ更新チェック用各テーブル更新日付 */
DECLARE @intwCnt						int				/* ﾚｺｰﾄﾞ件数 */

/* add-sta Rev 13.6.6 */
DECLARE @numRowCount					int		/* 更新件数 */
/* add-end Rev 13.6.6 */


/*----------------*/
/*  売上更新処理  */
/*----------------*/

	-- SYSTEM日付取得
	SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')

	-- ■新売上日が'9999/99/99'設定されている(削除)場合、各売上テーブル削除
	IF @strcNewYmd = '9999/99/99'
	BEGIN

		/*
			◆◆◆ 削除データ退避 ◆◆◆
		*/
		-- １）
		-- 【A_日別ﾁｹｯﾄ売上F】 退避
		INSERT INTO A_削除_日別ﾁｹｯﾄ売上F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					ﾁｹｯﾄCD, ﾁｹｯﾄ名称, 件数, 金額, ﾕｰｻﾞID, 更新日付
			FROM	A_日別ﾁｹｯﾄ売上F
			WHERE	企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２）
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
		-- 【A_日別ﾒﾆｭｰF】 退避
		INSERT INTO A_削除_日別ﾒﾆｭｰF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
			FROM	A_日別ﾒﾆｭｰF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ３）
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
		-- 【A_日別時間売上F】 退避
		INSERT INTO A_削除_日別時間売上F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					時間, 分, O組数, O客数, O金額, S組数, S客数, S金額, ﾕｰｻﾞID, 更新日付
			FROM	A_日別時間売上F
			WHERE	企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ４）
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
		-- 【A_日別売上F】 退避
		INSERT INTO A_削除_日別売上F (
                    削除日付
                    , 削除ID
                    , 企業CD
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
			        @varSysDate
			        , @UserID
			        , 企業CD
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
			FROM	A_日別売上F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ５）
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
		-- 【A_日別売上支払明細F】 退避
		INSERT INTO A_削除_日別売上支払明細F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					計0回数, 計0金額, 計1回数, 計1金額, 計2回数, 計2金額, 計3回数, 計3金額,
					計4回数, 計4金額, 計5回数, 計5金額, 計6回数, 計6金額, 計7回数, 計7金額,
					計8回数, 計8金額, 計9回数, 計9金額, 計10回数, 計10金額, 計11回数, 計11金額,
					計12回数, 計12金額, 計13回数, 計13金額, 計14回数, 計14金額, 計15回数, 計15金額,
					計16回数, 計16金額, 計17回数, 計17金額, 計18回数, 計18金額, 計19回数, 計19金額,
					計20回数, 計20金額, 計21回数, 計21金額, ﾕｰｻﾞID, 更新日付
			FROM	A_日別売上支払明細F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ６）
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
		-- 【A_日別値引明細F】 退避
		INSERT INTO A_削除_日別値引明細F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					単品値引回数, 単品値引金額, 値引1回数, 値引1金額, 値引2回数, 値引2金額,
					値引3回数, 値引3金額, 値引4回数, 値引4金額, 値引5回数, 値引5金額,
					値引6回数, 値引6金額, 値引7回数, 値引7金額, 値引8回数, 値引8金額,
					値引9回数, 値引9金額, 値引10回数, 値引10金額, 値引11回数, 値引11金額,
					値引12回数, 値引12金額, 値引13回数, 値引13金額, 値引14回数, 値引14金額,
					値引15回数, 値引15金額, ﾕｰｻﾞID, 更新日付
			FROM	A_日別値引明細F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ７）
		-- 【A_日別AG売上F】 退避
		INSERT INTO A_削除_日別AG売上F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					客数1, 金額1, 客数2, 金額2, 客数3, 金額3, 客数4, 金額4, 客数5, 金額5,
					客数6, 金額6, 客数7, 金額7, 客数8, 金額8, 客数9, 金額9, 客数10, 金額10,
					客数11, 金額11, 客数12, 金額12, 客数13, 金額13, 客数14, 金額14, 客数15, 金額15,
					客数16, 金額16, 客数17, 金額17, 客数18, 金額18, 客数19, 金額19, 客数20, 金額20,
					客数21, 金額21, 客数22, 金額22, 客数23, 金額23, 客数24, 金額24, 客数25, 金額25,
					客数26, 金額26, 客数27, 金額27, 客数28, 金額28, 客数29, 金額29, 客数30, 金額30,
					客数31, 金額31, 客数32, 金額32, 客数33, 金額33, 客数34, 金額34, 客数35, 金額35,
					客数36, 金額36, 客数37, 金額37, 客数38, 金額38, 客数39, 金額39, 客数40, 金額40,
					客数41, 金額41, 客数42, 金額42, 客数43, 金額43, 客数44, 金額44, 客数45, 金額45,
					客数46, 金額46, 客数47, 金額47, 客数48, 金額48, 客数49, 金額49, 客数50, 金額50,
					客数51, 金額51, 客数52, 金額52, 客数53, 金額53, 客数54, 金額54, 客数55, 金額55,
					客数56, 金額56, 客数57, 金額57, 客数58, 金額58, 客数59, 金額59, 客数60, 金額60,
					客数61, 金額61, 客数62, 金額62, 客数63, 金額63, 客数64, 金額64, 客数65, 金額65,
					客数66, 金額66, 客数67, 金額67, 客数68, 金額68, 客数69, 金額69, 客数70, 金額70,
					客数71, 金額71, 客数72, 金額72, 客数73, 金額73, 客数74, 金額74, 客数75, 金額75,
					客数76, 金額76, 客数77, 金額77, 客数78, 金額78, 客数79, 金額79, 客数80, 金額80,
					客数81, 金額81, 客数82, 金額82, 客数83, 金額83, 客数84, 金額84, 客数85, 金額85,
					客数86, 金額86, 客数87, 金額87, 客数88, 金額88, 客数89, 金額89, 客数90, 金額90,
					客数91, 金額91, 客数92, 金額92, 客数93, 金額93, 客数94, 金額94, 客数95, 金額95,
					客数96, 金額96, 客数97, 金額97, 客数98, 金額98, 客数99, 金額99, 客数999, 金額999,
					ﾕｰｻﾞID, 更新日付
			FROM	A_日別AG売上F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ８）
		-- 【A_日別時間別客層F】 退避
		INSERT INTO A_削除_日別時間別客層F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					時間帯区分, 客層CD, 組数, 客数, 金額, 男性人数, 女性人数, 子供人数, ﾕｰｻﾞID, 更新日付
			FROM A_日別時間別客層F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ８－２）
		-- 【A_日別時間別客層2017F】 退避
		INSERT INTO A_削除_日別時間別客層2017F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					時間, 分, 客層CD, 
					O組数, O客数, O金額, S組数, S客数, S金額,
					ﾕｰｻﾞID, 更新日付
			FROM A_日別時間別客層2017F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ９）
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
		-- 【A_日別客層F】 退避
		INSERT INTO A_削除_日別客層F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					客層CD, 組数, 客数, 金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別客層F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １０）
		-- 【A_日別時間別ﾒﾆｭｰF】 退避
		INSERT INTO A_削除_日別時間別ﾒﾆｭｰF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					売上時, 売上分, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					売価, 原価, O数量, O売価金額, O原価金額, S数量, S売価金額, S原価金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別時間別ﾒﾆｭｰF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １１）
		-- 【A_ｻﾝｴﾊﾞｰ会計F】 退避
		INSERT INTO A_削除_ｻﾝｴﾊﾞｰ会計F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					送料, 社員CD, ﾕｰｻﾞID, 更新日付
			FROM A_ｻﾝｴﾊﾞｰ会計F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １２）
		-- 【A_ｻﾝｴﾊﾞｰ日報報告F】 退避
		INSERT INTO A_削除_ｻﾝｴﾊﾞｰ日報報告F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					ｺｰﾋｰﾁｹｯﾄ販売枚数, ｺｰﾋｰﾁｹｯﾄ回収枚数, DMﾁｹｯﾄ回収枚数, 別注ｷﾞﾌﾄｾｯﾄ数, 別注ｷﾞﾌﾄ金額,
					無料試飲券回収枚数, その他販促券回収枚数, ﾕｰｻﾞID, 更新日付
			FROM A_ｻﾝｴﾊﾞｰ日報報告F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １３）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票HF】 退避
		INSERT INTO A_削除_ｻﾝｴﾊﾞｰ売上伝票HF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					伝票時間帯, 連番, 売上区分, 入力方法, 客数, 伝票ﾏｽﾀ合計金額, 伝票合計金額,
					ﾁｹｯﾄ枚数, ｾｯﾄ数, ﾕｰｻﾞID, 更新日付
			FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １４）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票MF】 退避
		INSERT INTO A_削除_ｻﾝｴﾊﾞｰ売上伝票MF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					伝票時間帯, 連番, 行番号, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門CD, ﾒﾆｭｰ部門名称,
					ﾒﾆｭｰCD, ﾒﾆｭｰ名称, 数量, 増量, 内容量, ﾏｽﾀ単価, 単価, 原価, 金額, ﾕｰｻﾞID, 更新日付
			FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １５）
		-- 【A_ｴﾗｰ日別ﾒﾆｭｰF】 退避
		INSERT INTO A_削除_ｴﾗｰ日別ﾒﾆｭｰF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					数量, 売価, 原価, 売価金額, 原価金額, 確認ﾌﾗｸﾞ, ﾕｰｻﾞID, 更新日付
			FROM A_ｴﾗｰ日別ﾒﾆｭｰF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back
			
		-- １６）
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
		-- 【A_日別売上支払明細F2】 退避
		INSERT INTO A_削除_日別売上支払明細F2
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					計22回数, 計22金額, 計23回数, 計23金額, 計24回数, 計24金額, 計25回数, 計25金額,
					計26回数, 計26金額, 計27回数, 計27金額, 計28回数, 計28金額, 計29回数, 計29金額,
					計30回数, 計30金額, 計31回数, 計31金額, 計32回数, 計32金額, 計33回数, 計33金額,
					計34回数, 計34金額, 計35回数, 計35金額, 計36回数, 計36金額, 計37回数, 計37金額,
					計38回数, 計38金額, 計39回数, 計39金額, 計40回数, 計40金額, 計41回数, 計41金額,
					計42回数, 計42金額, 計43回数, 計43金額, 計44回数, 計44金額, 計45回数, 計45金額,
					計46回数, 計46金額, 計47回数, 計47金額, 計48回数, 計48金額, 計49回数, 計49金額,
					計50回数, 計50金額, 計51回数, 計51金額, 計52回数, 計52金額, 計53回数, 計53金額,
					計54回数, 計54金額, 計55回数, 計55金額, 計56回数, 計56金額, 計57回数, 計57金額,
					計58回数, 計58金額, 計59回数, 計59金額, 計60回数, 計60金額, 計61回数, 計61金額,
					計62回数, 計62金額, 計63回数, 計63金額, 計64回数, 計64金額, 計65回数, 計65金額,
					計66回数, 計66金額, 計67回数, 計67金額, 計68回数, 計68金額, 計69回数, 計69金額,
					計70回数, 計70金額, 計71回数, 計71金額, 計72回数, 計72金額, 計73回数, 計73金額,
					計74回数, 計74金額, 計75回数, 計75金額, 計76回数, 計76金額, 計77回数, 計77金額,
					計78回数, 計78金額, 計79回数, 計79金額, 計80回数, 計80金額, 計81回数, 計81金額,
					計82回数, 計82金額, 計83回数, 計83金額, 計84回数, 計84金額, 計85回数, 計85金額,
					計86回数, 計86金額, 計87回数, 計87金額, 計88回数, 計88金額, 計89回数, 計89金額,
					計90回数, 計90金額, 計91回数, 計91金額, 計92回数, 計92金額, 計93回数, 計93金額,
					計94回数, 計94金額, 計95回数, 計95金額, 計96回数, 計96金額, 計97回数, 計97金額,
					計98回数, 計38金額, 計99回数, 計99金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別売上支払明細F2
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １７）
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
		-- 【A_日別値引明細F2】 退避
		INSERT INTO A_削除_日別値引明細F2
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					値引16回数, 値引16金額, 値引17回数, 値引17金額, 値引18回数, 値引18金額,
					値引19回数, 値引19金額, 値引20回数, 値引20金額, 値引21回数, 値引21金額,
					値引22回数, 値引22金額, 値引23回数, 値引23金額, 値引24回数, 値引24金額,
					値引25回数, 値引25金額, 値引26回数, 値引26金額, 値引27回数, 値引27金額,
					値引28回数, 値引28金額, 値引29回数, 値引29金額, 値引30回数, 値引30金額,
					値引31回数, 値引31金額, 値引32回数, 値引32金額, 値引33回数, 値引33金額,
					値引34回数, 値引34金額, 値引35回数, 値引35金額, 値引36回数, 値引36金額,
					値引37回数, 値引37金額, 値引38回数, 値引38金額, 値引39回数, 値引39金額,
					値引40回数, 値引40金額, 値引41回数, 値引41金額, 値引42回数, 値引42金額,
					値引43回数, 値引43金額, 値引44回数, 値引44金額, 値引45回数, 値引45金額,
					値引46回数, 値引46金額, 値引47回数, 値引47金額, 値引48回数, 値引48金額,
					値引49回数, 値引49金額, 値引50回数, 値引50金額, 値引51回数, 値引51金額,
					値引52回数, 値引52金額, 値引53回数, 値引53金額, 値引54回数, 値引54金額,
					値引55回数, 値引55金額, 値引56回数, 値引56金額, 値引57回数, 値引57金額,
					値引58回数, 値引58金額, 値引59回数, 値引59金額, 値引60回数, 値引60金額,
					値引61回数, 値引61金額, 値引62回数, 値引62金額, 値引63回数, 値引63金額,
					値引64回数, 値引64金額, 値引65回数, 値引65金額, 値引66回数, 値引66金額,
					値引67回数, 値引67金額, 値引68回数, 値引68金額, 値引69回数, 値引69金額,
					値引70回数, 値引70金額, 値引71回数, 値引71金額, 値引72回数, 値引72金額,
					値引73回数, 値引73金額, 値引74回数, 値引74金額, 値引75回数, 値引75金額,
					値引76回数, 値引76金額, 値引77回数, 値引77金額, 値引78回数, 値引78金額,
					値引79回数, 値引79金額, 値引80回数, 値引80金額, 値引81回数, 値引81金額,
					値引82回数, 値引82金額, 値引83回数, 値引83金額, 値引84回数, 値引84金額,
					値引85回数, 値引85金額, 値引86回数, 値引86金額, 値引87回数, 値引87金額,
					値引88回数, 値引88金額, 値引89回数, 値引89金額, 値引90回数, 値引90金額,
					値引91回数, 値引91金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別値引明細F2
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １８）
		-- 【A_日別ｸﾚｼﾞｯﾄ売上F】 退避
		INSERT INTO A_削除_日別ｸﾚｼﾞｯﾄ売上F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, 件数, 金額, ｷｬﾝｾﾙ件数, ｷｬﾝｾﾙ金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別ｸﾚｼﾞｯﾄ売上F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １９）
		-- 【A_日別売上F2】 退避
		INSERT INTO A_削除_日別売上F2
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					販促対象売上, 立替金, 領収証発行金額, 報告除外数, 報告除外金額,
					店内飲食合計内税抜, 店内飲食合計内税込, 店内飲食外税対象, 店内飲食内税対象内税抜,
					店内飲食内税対象内税込, 店内飲食非課税対象, ﾃｲｸｱｳﾄ合計内税抜, ﾃｲｸｱｳﾄ合計内税込,
					ﾃｲｸｱｳﾄ外税対象, ﾃｲｸｱｳﾄ内税対象内税抜, ﾃｲｸｱｳﾄ内税対象内税込, ﾃｲｸｱｳﾄ非課税対象,
					店頭売上合計内税抜, 店頭売上合計内税込, 店頭売上外税対象, 店頭売上内税対象内税抜,
					店頭売上内税対象内税込, 店頭売上非課税対象, 店内飲食客数, ﾃｲｸｱｳﾄ客数,
					店内飲食のみ取引客数, ﾃｲｸｱｳﾄのみ取引客数, ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数, ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額, 会計前一括取消件数, 会計前一括取消金額,
					売上種別１セパレート前客数,売上種別１セパレート後客数,売上種別１商品売上計,
					売上種別２セパレート前客数,売上種別２セパレート後客数,売上種別２商品売上計,
					売上種別３セパレート前客数,売上種別３セパレート後客数,売上種別３商品売上計,
					売上種別４セパレート前客数,売上種別４セパレート後客数,売上種別４商品売上計,
					売上種別５セパレート前客数,売上種別５セパレート後客数,売上種別５商品売上計,
					売上種別６セパレート前客数,売上種別６セパレート後客数,売上種別６商品売上計,
					ﾕｰｻﾞID, 更新日付
			FROM A_日別売上F2
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２０）
		-- 【A_日別INOUTﾒﾆｭｰF】 退避
		INSERT INTO A_削除_日別INOUTﾒﾆｭｰF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					INOUT区分, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称,
					数量, 売価, 原価, 売価金額, 原価金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別INOUTﾒﾆｭｰF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２１）
		-- 【A_日別INOUT時間売上F】 退避
		INSERT INTO A_削除_日別INOUT時間売上F
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					INOUT区分, 時間, 分, O組数, O客数, O金額, S組数, S客数, S金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別INOUT時間売上F
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２２）
		-- 【A_日別INOUT時間別ﾒﾆｭｰF】 退避
		INSERT INTO A_削除_日別INOUT時間別ﾒﾆｭｰF
			SELECT	@varSysDate, @UserID, 企業CD, 店舗CD, 売上日,
					INOUT区分, 売上時, 売上分, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD,
					ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称, 売価, 原価, O数量, O売価金額, O原価金額,
					S数量, S売価金額, S原価金額, ﾕｰｻﾞID, 更新日付
			FROM A_日別INOUT時間別ﾒﾆｭｰF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２３）
		-- 【A_取消ﾚｼｰﾄHF】 退避
		INSERT INTO A_削除_取消ﾚｼｰﾄHF
			SELECT @varSysDate, @UserID, 企業CD, 店舗CD, 売上日
				 , ﾚｼﾞNo, 会計日時, ﾚｼｰﾄNo, 取消区分, 取消元ﾚｼｰﾄNo, ﾚｼﾞ担当者CD, ﾚｼﾞ担当者名, 伝票No, ﾃｰﾌﾞﾙNo
				 , 客数, 席料, ｻｰﾋﾞｽ料, 外税消費税, 内税消費税, 端数値引金額, 単品値引金額, 小計値引金額
				 , 合計後値引金額, 取消金額, 取消後合計金額, ｵｰﾀﾞｰ金額, 商品計, 商品計内税分, 単品値引内税分
				 , 席料内税分, ｻｰﾋﾞｽ料内税分, 小計値引内税分計, 外税対象金額, 内税対象金額, 非課税対象金額
				 , 取消元ﾚｼｰﾄ会計日時, 理由, ﾕｰｻﾞID, 更新日付
			FROM A_取消ﾚｼｰﾄHF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２４）
		-- 【A_取消ﾚｼｰﾄMF】 退避
		INSERT INTO A_削除_取消ﾚｼｰﾄMF (
                 削除日付
                 , 削除ID
                 , 企業CD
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
			     @varSysDate
			     , @UserID
			     , 企業CD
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
			FROM A_取消ﾚｼｰﾄMF
			WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２５）
		-- 【A_日別ﾒﾆｭｰﾌﾘｰ集計F】 退避
		INSERT INTO A_削除_日別ﾒﾆｭｰﾌﾘｰ集計F(
		  削除日付, 削除ID,
		  企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾌﾘｰ1集計CD,ﾌﾘｰ2集計CD,ﾌﾘｰ3集計CD,
		  ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,ﾌﾘｰ1集計名称,ﾌﾘｰ2集計名称,ﾌﾘｰ3集計名称,
		  数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付
		)
		SELECT @varSysDate, @UserID, 
		  企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾌﾘｰ1集計CD,ﾌﾘｰ2集計CD,ﾌﾘｰ3集計CD,
		  ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,ﾌﾘｰ1集計名称,ﾌﾘｰ2集計名称,ﾌﾘｰ3集計名称,
		  数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付
		FROM	A_日別ﾒﾆｭｰﾌﾘｰ集計F
		WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		/*
			◆◆◆ データ削除 ◆◆◆
		*/
		-- １）
		-- 【A_日別ﾁｹｯﾄ売上F】 削除
		DELETE FROM A_日別ﾁｹｯﾄ売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２）
		-- 【A_日別ﾒﾆｭｰF】 削除
		DELETE FROM A_日別ﾒﾆｭｰF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ３）
		-- 【A_日別時間売上F】 削除
		DELETE FROM A_日別時間売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ４）
		-- 【A_日別売上F】 削除
		DELETE FROM A_日別売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ５）
		-- 【A_日別売上支払明細F】 削除
		DELETE FROM A_日別売上支払明細F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ６）
		-- 【A_日別値引明細F】 削除
		DELETE FROM A_日別値引明細F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ７）
		-- 【A_日別AG売上F】 削除
		DELETE FROM A_日別AG売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ８）
		-- 【A_日別時間別客層F】 削除
		DELETE FROM A_日別時間別客層F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ８－２）
		-- 【A_日別時間別客層2017F】 削除
		DELETE FROM A_日別時間別客層2017F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ９）
		-- 【A_日別客層F】 削除
		DELETE FROM A_日別客層F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １０）
		-- 【A_日別時間別ﾒﾆｭｰF】 削除
		DELETE FROM A_日別時間別ﾒﾆｭｰF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １１）
		-- 【A_ｻﾝｴﾊﾞｰ会計F】 削除
		DELETE FROM A_ｻﾝｴﾊﾞｰ会計F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １２）
		-- 【A_ｻﾝｴﾊﾞｰ日報報告F】 削除
		DELETE FROM A_ｻﾝｴﾊﾞｰ日報報告F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １３）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票HF】 削除
		DELETE FROM A_ｻﾝｴﾊﾞｰ売上伝票HF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １４）
		-- 【A_ｻﾝｴﾊﾞｰ売上伝票MF】 削除
		DELETE FROM A_ｻﾝｴﾊﾞｰ売上伝票MF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １５）
		-- 【A_ｴﾗｰ日別ﾒﾆｭｰF】 削除
		DELETE FROM A_ｴﾗｰ日別ﾒﾆｭｰF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back
			
		-- １６）
		-- 【A_日別売上支払明細F2】 削除
		DELETE FROM A_日別売上支払明細F2
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １７）
		-- 【A_日別値引明細F2】 削除
		DELETE FROM A_日別値引明細F2
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １８）
		-- 【A_日別ｸﾚｼﾞｯﾄ売上F】 削除
		DELETE FROM A_日別ｸﾚｼﾞｯﾄ売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- １９）
		-- 【A_日別売上F2】 削除
		DELETE FROM A_日別売上F2
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２０）
		-- 【A_日別INOUTﾒﾆｭｰF】 削除
		DELETE FROM A_日別INOUTﾒﾆｭｰF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２１）
		-- 【A_日別INOUT時間売上F】 削除
		DELETE FROM A_日別INOUT時間売上F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２２）
		-- 【A_日別INOUT時間別ﾒﾆｭｰF】 削除
		DELETE FROM A_日別INOUT時間別ﾒﾆｭｰF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２３）
		-- 【A_取消ﾚｼｰﾄHF】 削除
		DELETE FROM A_取消ﾚｼｰﾄHF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２４）
		-- 【A_取消ﾚｼｰﾄMF】 削除
		DELETE FROM A_取消ﾚｼｰﾄMF
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		-- ２５）
		-- 【A_日別ﾒﾆｭｰﾌﾘｰ集計F】 削除
		DELETE FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 売上日 = @strcOldYmd
		IF @@error <> 0 GOTO Error_Back

		--A_日報事前入力Fの更新
		UPDATE A_日報事前入力F 
		SET 合算済み区分 = 0  --(未合算)
			, ﾕｰｻﾞID = @UserID
			, 更新日付 = @varSysDate
		WHERE 企業CD = @numcKigyoCd
		AND 店舗CD = @numcTenpoCd
		AND 売上日 = @strcOldYmd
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
		 WHERE 企業CD = @numcKigyoCd AND 店舗CD = @numcTenpoCd AND 旧売上日 = @strcOldYmd AND 新売上日 = @strcNewYmd
		IF @@error <> 0 GOTO Error_Back
		IF @intwCnt = 0
			BEGIN
				INSERT INTO AK_履歴F (企業CD,店舗CD,旧売上日,新売上日,売上額,ﾕｰｻﾞｰID,更新日付)
				 SELECT WAK_履歴F.企業CD,WAK_履歴F.店舗CD,WAK_履歴F.旧売上日,WAK_履歴F.新売上日,
				 CASE 
  					WHEN 処理ﾌﾗｸﾞ=3 THEN 0
  					ELSE WAK_履歴F.売上額 END 売上額
				 ,@UserID,@varSysDate 
				  FROM WAK_履歴F
		 			WHERE WAK_履歴F.企業CD = @numcKigyoCd AND WAK_履歴F.店舗CD = @numcTenpoCd AND WAK_履歴F.旧売上日 = @strcOldYmd
				  	AND WAK_履歴F.SESSIONID = @WkSessionId AND WAK_履歴F.作成日時 = @strcUpdCheckTime
				SELECT @numRowCount = @@rowcount + @numRowCount
			END 
		ELSE
			BEGIN
				UPDATE AK_履歴F SET 新売上日 = WAK_履歴F.新売上日,
				売上額 = 
    			(CASE 
    			WHEN WAK_履歴F.処理ﾌﾗｸﾞ=3 
    			THEN 0 
    			ELSE WAK_履歴F.売上額 
    			END )					
				,ﾕｰｻﾞｰID = @UserID, 更新日付 = @varSysDate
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
				BEGIN
					-- G_売上出庫対象F 登録(新売上日は9999/99/99で登録されるため、G_売上出庫対象Fへの登録はなし)
        				EXEC PG_売上出庫対象登録 @numcKigyoCd, @numcTenpoCd, @strcOldYmd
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

