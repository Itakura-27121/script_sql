SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PA_POS集信ﾃﾞｰﾀ更新
GO

CREATE PROCEDURE PA_POS集信ﾃﾞｰﾀ更新
	 @KigyoCd		int				/* 企業CD */
	,@Tenpo			int				/* 店舗CD */
	,@UriDate		varchar(10)		/* 売上日 */
	,@MenuKbn		int				/* ﾒﾆｭｰ優先区分 0:ﾛｰｶﾙ優先, 1:ｻｰﾊﾞ優先(詳細項目設定無し), 2:ｻｰﾊﾞ優先(詳細項目設定有り) */
	,@intPosType	int = -1		/* POS種別 (※省略可。@MenuKbn = 2 の時は必須。) */
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	    : PA_POS集信ﾃﾞｰﾀ更新
//  機能概要	: POS集信ﾃﾞｰﾀ更新
//  引数	    : 
//  戻り値	    :
//  備考	    :
//  更新履歴　	: 2002/06/20 Rev 1.0.0 by 山村
//  更新履歴　	: 2002/12/03 Rev 1.1.0 by 山村 ﾒﾆｭｰ名称取得方法変更、ﾃﾞｰﾀは追加のみ許可
//  更新履歴　	: 2003/05/15            by 山村 AKファイルへの更新対応
//  更新履歴　	: 2003/05/27            by 藤田 日別時間別ﾒﾆｭｰファイルの更新対応
//  更新履歴　	: 2003/06/05 Rev 3.6.5 by 山村 ﾒﾆｭｰ名称の付与をｻｰﾊﾞｰ/ﾛｰｶﾙを引数で判断できるように変更
//  更新履歴　	: 2005/02/04 Rev 5.2.4 by 山村 値引明細対応
//  更新履歴　	: 2005/06/14 Rev 5.6.14 by toho大森 客層・AGENT追加対応
//  更新履歴　	: 2006/05/18 Rev 6.5.18 by 安倍 A(K)_日別ﾁｹｯﾄ売上Fの更新処理時にサーバ/ローカル優先判断をするように変更
//              :                               別プログラムにて更新されているデータを含む場合は更新処理を行わないように変更
//  更新履歴    : 2006/06/15 Rev 6.6.15 by 安倍 TEC ST-70系のPOSからの集信時にサーバ優先が設定されている場合の売価の不具合に対応
//  更新履歴    : 2006/12/04 Rev 6.12.4 by 山村 ｴﾗｰ処理方法修正
//  更新履歴    : 2008/10/30 Rev 8.10.30 by 安倍 NECインフロンティア連携対応 → 山村引継
//  更新履歴    : 2010/03/05 Rev 10.3.5 by M.Iiduka NECPOSF1連携フォーマット変更対応（税抜き対応）
//  更新履歴    : 2012/02/14 Rev 12.2.14 by 土井 クレジット売上更新対応
//  更新履歴    : 2012/05/16 Rev 12.5.16 by 田村 ﾒﾆｭｰCD型・桁数変更対応
//  更新履歴    : 2013/02/12 Rev 13.2.12 by 土井 A_日別売上F2追加対応（NEC StoreBaseACT連携）
//  更新履歴  　: 2013/03/21 Rev 13.3.21 by 福岡 A_日別INOUT時間売上F、A_日別INOUT時間別ﾒﾆｭｰF、A_日別INOUTﾒﾆｭｰF追加
//  更新履歴    : 2013/06/04 Rev 13.6.4  by 江崎 A_日別ﾒﾆｭｰ登録時、G_売上出庫対象Fへの登録処理を追加する（アイビー向け開発）
//  更新履歴    : 2016/03/08 Rev 16.3.8  by 藤本 No.15_060 取消項目追加及びレシート取消情報内訳機能(#182)対応
//  更新履歴    : 2016/12/21 Rev 16.12.21 by 江崎 No.16_063 TECPOSでメニュー設定区分正常化対応
//  更新履歴    : 2017/03/16 Rev 17.3.16  by 江崎 No.16_083 TECPOS 客層別売上集信対応(A(K)_日別時間別客層2017Fの登録処理を追加)
//  更新履歴    : Rev 17.12.4 No.17_067 TEC_POS サーバ優先時の仕様変更(s-721) by 吉村み
//  更新履歴    : Rev 18.1.16 No.17_084 売上日報、金種入力対応(s-812) by 吉村み
//  更新履歴    : Rev 18.4.12 No.18_019  売上データダウンロード項目追加の件(s-843) by 藤本
//  更新履歴    : Rev 18.8.21 No.18_034 売上データダウンロード項目追加の件②(s-853) by 松尾
//  更新履歴    : Rev 19.7.23 No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
//  更新履歴    : Rev 24.3.4  V2A9-964 売上日報データにTEC専用項目を追加する件（s-1276） by 白水
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
DECLARE @numChkData					numeric(8,0)	--ﾃﾞｰﾀ存在ﾁｪｯｸ用
DECLARE @R_value					int				--戻り値
DECLARE @intError					int				--ｴﾗｰｺｰﾄﾞ
DECLARE @strSQL						varchar(8000)	--SQL
DECLARE @intTaikeiFlg				int				--ﾒﾆｭｰｸﾞﾙｰﾌﾟCD、ﾒﾆｭｰ部門CD、ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称、ﾒﾆｭｰ部門名称がマスタ反映項目か判断する
DECLARE @intMeishoFlg				int				--ﾒﾆｭｰ名称がマスタ反映項目か判断する
DECLARE @intGenkaFlg				int				--原価がマスタ反映項目か判断する
DECLARE @intBaikaFlg				int				--売価がマスタ反映項目か判断する
DECLARE @intInputDataTourokuKubun	int				--事前入力データ登録区分（1：入力データで連携データを上書き　2：入力データと連携データを合算）
DECLARE @intGassanCheckNGFlg		int				--合算チェックNGﾌﾗｸﾞ（0：合算可　1：合算不可（データチェックNG））
DECLARE @strSystemDate				varchar(19)		--システム日時（[L_POS再取込指示F]、[A_日報事前入力F]の[更新日付]として利用）
DECLARE @strErrString				varchar(200)	--エラー内容文字列（[L_POS再取込指示F].[エラー内容]の編集用）
/* add-sta Rev 13.6.4 */
DECLARE @intUpdCount				int				--更新件数
/* add-end Rev 13.6.4 */


/*==========================================================
	マスタ反映項目か判断するためのフラグに値をセットする
==========================================================*/

	/* 初期値として全て1(ｻｰﾊﾞ優先)をセットする */
	SET @intTaikeiFlg = 1
	SET @intMeishoFlg = 1
	SET @intGenkaFlg = 1
	SET @intBaikaFlg = 1

	/* ｻｰﾊﾞ優先(詳細項目設定有り) */
	IF @MenuKbn = 2
		BEGIN
			SET @intBaikaFlg = 0	--※ﾛｰｶﾙ優先(固定)
            
            /* ｻｰﾊﾞ優先ﾌﾗｸﾞ詳細項目を取得 */
            SELECT TOP 1
              @intTaikeiFlg = ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ体系
              , @intMeishoFlg = ｻｰﾊﾞ優先ﾌﾗｸﾞ_ﾒﾆｭｰ名称
              , @intGenkaFlg = ｻｰﾊﾞ優先ﾌﾗｸﾞ_原価
            FROM
              M_売上ﾃﾞｰﾀ取込管理_付加情報 WITH (NOLOCK) 
            WHERE
              企業CD = @KigyoCd
              AND 店舗CD IN (0, @Tenpo)		--※店舗設定を優先する
              AND POS種別 = @intPosType
            ORDER BY
              店舗CD DESC
            
			SET @intError = @@error
            IF @@error <> 0 GOTO Error_Proc
		END


/*  日別メニューF更新 */
--	SET @intError = 100

	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別ﾒﾆｭｰF
	WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND A_日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND A_日別ﾒﾆｭｰF.売上日 = @UriDate
	  AND A_日別ﾒﾆｭｰF.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別ﾒﾆｭｰF
		WHERE WA_POS日別ﾒﾆｭｰF.企業CD = @KigyoCd
		AND WA_POS日別ﾒﾆｭｰF.店舗CD = @Tenpo
		AND WA_POS日別ﾒﾆｭｰF.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別ﾒﾆｭｰF FROM A_日別ﾒﾆｭｰF INNER JOIN WA_POS日別ﾒﾆｭｰF 
			ON A_日別ﾒﾆｭｰF.企業CD = WA_POS日別ﾒﾆｭｰF.企業CD
		   AND A_日別ﾒﾆｭｰF.店舗CD = WA_POS日別ﾒﾆｭｰF.店舗CD
		   AND A_日別ﾒﾆｭｰF.売上日 = WA_POS日別ﾒﾆｭｰF.売上日
		WHERE WA_POS日別ﾒﾆｭｰF.企業CD = @KigyoCd
		  AND WA_POS日別ﾒﾆｭｰF.店舗CD = @Tenpo
		  AND WA_POS日別ﾒﾆｭｰF.売上日 = @UriDate
		
		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別ﾒﾆｭｰF
		WHERE A_日別ﾒﾆｭｰF.企業CD = @KigyoCd
		  AND A_日別ﾒﾆｭｰF.店舗CD = @Tenpo
		  AND A_日別ﾒﾆｭｰF.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			
			/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
			IF @MenuKbn = 1 OR @MenuKbn = 2
			BEGIN
			/* ｻｰﾊﾞｰ優先 */
			/* エラーデータ(NEC-i連携用) */
				INSERT INTO A_日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,数量,0,0,売価金額,0,ﾕｰｻﾞID,更新日付 
				FROM WA_POS日別ﾒﾆｭｰF 
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
/* chg-sta 2012/05/16 Rev 12.5.16 */
				  /*AND ﾒﾆｭｰCD = 0*/
				  AND ﾒﾆｭｰCD = '0'
/* chg-end 2012/05/16 Rev 12.5.16 */


				SET @numChkData = NULL
				SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
				WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
				  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
				  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
				  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate
	
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				IF  @numChkData IS NULL 
				BEGIN
					INSERT INTO A_日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  				 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
										     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
					FROM 
						(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
				               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
								CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
								CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
								CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 WA_POS日別ﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 WA_POS日別ﾒﾆｭｰF.店舗CD,
									 WA_POS日別ﾒﾆｭｰF.売上日,
				                   	 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 WA_POS日別ﾒﾆｭｰF.数量,
									 WA_POS日別ﾒﾆｭｰF.売価金額,
									 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
									 WA_POS日別ﾒﾆｭｰF.売価 AS WA_売価,
									 WA_POS日別ﾒﾆｭｰF.原価 AS WA_原価,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
				                   	 WA_POS日別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     WA_POS日別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN WA_POS日別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = WA_POS日別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = WA_POS日別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				         LEFT JOIN M_ﾒﾆｭｰ部門 
				            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
				           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
				           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				         WHERE M_MENU.企業CD = @KigyoCd  
				           AND M_MENU.店舗CD = @Tenpo
						   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
/* chg-sta 2012/05/16 Rev 12.5.16 */
						  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
						  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
/* chg-end 2012/05/16 Rev 12.5.16 */
						   

						SET @intError=@@error
/* add-sta Rev 13.6.4 */
                                                SET @intUpdCount=@@ROWCOUNT
/* add-end Rev 13.6.4 */
						IF @intError <> 0 GOTO Error_Proc
--						IF @@error <> 0 GOTO Error_Proc
				END
				ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
				BEGIN
					INSERT INTO A_日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  				 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
										     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
					FROM 
						(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
				               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
								CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
								CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
								CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 WA_POS日別ﾒﾆｭｰF.企業CD,
									 WA_POS日別ﾒﾆｭｰF.店舗CD,
									 M_店舗.業態CD,
									 WA_POS日別ﾒﾆｭｰF.売上日,
				                   	 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
									 WA_POS日別ﾒﾆｭｰF.数量,
									 WA_POS日別ﾒﾆｭｰF.売価金額,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
									 WA_POS日別ﾒﾆｭｰF.売価 AS WA_売価,
									 WA_POS日別ﾒﾆｭｰF.原価 AS WA_原価,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									 WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
				                   	 WA_POS日別ﾒﾆｭｰF.ﾕｰｻﾞID,
								     WA_POS日別ﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN WA_POS日別ﾒﾆｭｰF 
								        ON M_店舗.企業CD = WA_POS日別ﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = WA_POS日別ﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_店舗ﾒﾆｭｰ
									    ON WA_POS日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
									   AND WA_POS日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  					   AND WA_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
				            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
				           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
				           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				         WHERE M_MENU.企業CD = @KigyoCd  
				           AND M_MENU.店舗CD = @Tenpo
						   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
/* chg-sta 2012/05/16 Rev 12.5.16 */
						  /* AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
						   AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
/* chg-end 2012/05/16 Rev 12.5.16 */
					      
	
					SET @intError=@@error
/* add-sta Rev 13.6.4 */
                                        SET @intUpdCount=@@ROWCOUNT
/* add-end Rev 13.6.4 */
					IF @intError <> 0 GOTO Error_Proc
--					IF @@error <> 0 GOTO Error_Proc
				END
			END
			ELSE
			BEGIN
			/* ﾛｰｶﾙ優先 */
				INSERT INTO A_日別ﾒﾆｭｰF SELECT * FROM WA_POS日別ﾒﾆｭｰF 
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
/* add-sta Rev 13.6.4 */
                                SET @intUpdCount=@@ROWCOUNT
/* add-end Rev 13.6.4 */
			END
		END
	END

/* add-sta Rev 13.6.4 */

        IF @intUpdCount <> 0
        	BEGIN
        		EXEC PG_売上出庫対象登録 @KigyoCd, @Tenpo, @UriDate
        		SET @intError = @@error
        		IF @intError <> 0 GOTO Error_Proc
        	END

/* add-end Rev 13.6.4 */

	DELETE FROM WA_POS日別ﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

-- Add -S- Rev 13.3.21
/*  A_日別INOUTﾒﾆｭｰF更新 */
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別INOUTﾒﾆｭｰF
	WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
	  AND A_日別INOUTﾒﾆｭｰF.店舗CD = @Tenpo
	  AND A_日別INOUTﾒﾆｭｰF.売上日 = @UriDate
	  AND A_日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別INOUTﾒﾆｭｰF
		WHERE WA_POS日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
		AND WA_POS日別INOUTﾒﾆｭｰF.店舗CD = @Tenpo
		AND WA_POS日別INOUTﾒﾆｭｰF.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別INOUTﾒﾆｭｰF FROM A_日別INOUTﾒﾆｭｰF INNER JOIN WA_POS日別INOUTﾒﾆｭｰF 
			ON A_日別INOUTﾒﾆｭｰF.企業CD = WA_POS日別INOUTﾒﾆｭｰF.企業CD
		   AND A_日別INOUTﾒﾆｭｰF.店舗CD = WA_POS日別INOUTﾒﾆｭｰF.店舗CD
		   AND A_日別INOUTﾒﾆｭｰF.売上日 = WA_POS日別INOUTﾒﾆｭｰF.売上日
		WHERE WA_POS日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
		  AND WA_POS日別INOUTﾒﾆｭｰF.店舗CD = @Tenpo
		  AND WA_POS日別INOUTﾒﾆｭｰF.売上日 = @UriDate
		
		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別INOUTﾒﾆｭｰF
		WHERE A_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
		  AND A_日別INOUTﾒﾆｭｰF.店舗CD = @Tenpo
		  AND A_日別INOUTﾒﾆｭｰF.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			
			/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
			IF @MenuKbn = 1 OR @MenuKbn = 2
			BEGIN
			/* ｻｰﾊﾞｰ優先 */
			/* エラーデータ(NEC-i連携用) */
				INSERT INTO A_日別INOUTﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,数量,0,0,売価金額,0,ﾕｰｻﾞID,更新日付 
				FROM WA_POS日別INOUTﾒﾆｭｰF 
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
				  AND ﾒﾆｭｰCD = '0'

				SET @numChkData = NULL
				SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
				WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
				  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
				  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
				  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate
	
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				IF  @numChkData IS NULL 
				BEGIN
					INSERT INTO A_日別INOUTﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  				 企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
										     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
					FROM 
						(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
				               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
								CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
								CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
								CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 WA_POS日別INOUTﾒﾆｭｰF.企業CD,
				                   	 M_店舗.業態CD,
									 WA_POS日別INOUTﾒﾆｭｰF.店舗CD,
									 WA_POS日別INOUTﾒﾆｭｰF.売上日,
									 WA_POS日別INOUTﾒﾆｭｰF.INOUT区分,
				                   	 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
									 WA_POS日別INOUTﾒﾆｭｰF.数量,
									 WA_POS日別INOUTﾒﾆｭｰF.売価金額,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
									 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
									 WA_POS日別INOUTﾒﾆｭｰF.売価 AS WA_売価,
									 WA_POS日別INOUTﾒﾆｭｰF.原価 AS WA_原価,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID,
								     WA_POS日別INOUTﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN WA_POS日別INOUTﾒﾆｭｰF 
								        ON M_店舗.企業CD = WA_POS日別INOUTﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = WA_POS日別INOUTﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_ﾒﾆｭｰ
									    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
									   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  					   AND WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				         LEFT JOIN M_ﾒﾆｭｰ部門 
				            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
				           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
				           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				         WHERE M_MENU.企業CD = @KigyoCd  
				           AND M_MENU.店舗CD = @Tenpo
						   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
						  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
						   

						SET @intError=@@error
						IF @intError <> 0 GOTO Error_Proc
				END
				ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
				BEGIN
					INSERT INTO A_日別INOUTﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
											 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
					SELECT  				 企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
										     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
					FROM 
						(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
				               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
								CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
								CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
								CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
								CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
								数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	 FROM 
				           	(SELECT 
				                  	 WA_POS日別INOUTﾒﾆｭｰF.企業CD,
									 WA_POS日別INOUTﾒﾆｭｰF.店舗CD,
									 M_店舗.業態CD,
									 WA_POS日別INOUTﾒﾆｭｰF.売上日,
									 WA_POS日別INOUTﾒﾆｭｰF.INOUT区分,
				                   	 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
									 WA_POS日別INOUTﾒﾆｭｰF.数量,
									 WA_POS日別INOUTﾒﾆｭｰF.売価金額,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
									 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
				                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
									 WA_POS日別INOUTﾒﾆｭｰF.売価 AS WA_売価,
									 WA_POS日別INOUTﾒﾆｭｰF.原価 AS WA_原価,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
									 WA_POS日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID,
								     WA_POS日別INOUTﾒﾆｭｰF.更新日付
									 FROM M_店舗 LEFT JOIN WA_POS日別INOUTﾒﾆｭｰF 
								        ON M_店舗.企業CD = WA_POS日別INOUTﾒﾆｭｰF.企業CD
									   AND M_店舗.店舗CD = WA_POS日別INOUTﾒﾆｭｰF.店舗CD
									 LEFT JOIN M_店舗ﾒﾆｭｰ
									    ON WA_POS日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
									   AND WA_POS日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  					   AND WA_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
				            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
				           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
				           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				         WHERE M_MENU.企業CD = @KigyoCd  
				           AND M_MENU.店舗CD = @Tenpo
						   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
						   AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
	
					SET @intError=@@error
					IF @intError <> 0 GOTO Error_Proc
				END
			END
			ELSE
			BEGIN
			/* ﾛｰｶﾙ優先 */
				INSERT INTO A_日別INOUTﾒﾆｭｰF SELECT * FROM WA_POS日別INOUTﾒﾆｭｰF 
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
			END
		END
	END
			
	DELETE FROM WA_POS日別INOUTﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
-- Add -E- Rev 13.3.21

/*  日別時間別メニューF更新 */

	SET @intError = 100

	DELETE A_日別時間別ﾒﾆｭｰF FROM A_日別時間別ﾒﾆｭｰF INNER JOIN WA_POS日別時間別ﾒﾆｭｰF 
		ON A_日別時間別ﾒﾆｭｰF.企業CD = WA_POS日別時間別ﾒﾆｭｰF.企業CD
	   AND A_日別時間別ﾒﾆｭｰF.店舗CD = WA_POS日別時間別ﾒﾆｭｰF.店舗CD
	   AND A_日別時間別ﾒﾆｭｰF.売上日 = WA_POS日別時間別ﾒﾆｭｰF.売上日
	WHERE WA_POS日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND WA_POS日別時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND WA_POS日別時間別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_日別時間別ﾒﾆｭｰF
	WHERE A_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND A_日別時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND A_日別時間別ﾒﾆｭｰF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* エラーデータ(NEC-i連携用) */
				INSERT INTO A_日別時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,売上時,売上分,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付
				FROM WA_POS日別時間別ﾒﾆｭｰF
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
/* chg-sta 2012/05/16 Rev 12.5.16 */
				  /*AND ﾒﾆｭｰCD = 0*/
				  AND ﾒﾆｭｰCD = '0'
/* chg-end 2012/05/16 Rev 12.5.16 */
				  
		/* ｻｰﾊﾞｰ優先 */
		SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate

			/*ﾒﾆｭｰﾏｽﾀより設定*/
			IF  @numChkData IS NULL 
			BEGIN
				INSERT INTO A_日別時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WA_POS日別時間別ﾒﾆｭｰF.企業CD,
			                   	 M_店舗.業態CD,
								 WA_POS日別時間別ﾒﾆｭｰF.店舗CD,
								 WA_POS日別時間別ﾒﾆｭｰF.売上日,
								 WA_POS日別時間別ﾒﾆｭｰF.売上時,
								 WA_POS日別時間別ﾒﾆｭｰF.売上分,
			                   	 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WA_POS日別時間別ﾒﾆｭｰF.O数量,
								 WA_POS日別時間別ﾒﾆｭｰF.O売価金額,
								 WA_POS日別時間別ﾒﾆｭｰF.S数量,
								 WA_POS日別時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
								 WA_POS日別時間別ﾒﾆｭｰF.売価 AS WA_売価,
								 WA_POS日別時間別ﾒﾆｭｰF.原価 AS WA_原価,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WA_POS日別時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WA_POS日別時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WA_POS日別時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WA_POS日別時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
			  					   AND WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
	/* chg-sta 2012/05/16 Rev 12.5.16 */
					  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
	/* chg-end 2012/05/16 Rev 12.5.16 */
					   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
--				IF @@error <> 0 GOTO Error_Proc
			END
			ELSE
			/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
			BEGIN
				INSERT INTO A_日別時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WA_POS日別時間別ﾒﾆｭｰF.企業CD,
								 WA_POS日別時間別ﾒﾆｭｰF.店舗CD,
								 M_店舗.業態CD,
								 WA_POS日別時間別ﾒﾆｭｰF.売上日,
								 WA_POS日別時間別ﾒﾆｭｰF.売上時,
								 WA_POS日別時間別ﾒﾆｭｰF.売上分,
			                   	 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WA_POS日別時間別ﾒﾆｭｰF.O数量,
								 WA_POS日別時間別ﾒﾆｭｰF.O売価金額,
								 WA_POS日別時間別ﾒﾆｭｰF.S数量,
								 WA_POS日別時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
								 WA_POS日別時間別ﾒﾆｭｰF.売価 AS WA_売価,
								 WA_POS日別時間別ﾒﾆｭｰF.原価 AS WA_原価,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WA_POS日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WA_POS日別時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WA_POS日別時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WA_POS日別時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WA_POS日別時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON WA_POS日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND WA_POS日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
			  					   AND WA_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
	/* chg-sta 2012/05/16 Rev 12.5.16 */
					  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
	/* chg-end 2012/05/16 Rev 12.5.16 */

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
--				IF @@error <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
		/* ﾛｰｶﾙ優先 */
			INSERT INTO A_日別時間別ﾒﾆｭｰF SELECT * FROM WA_POS日別時間別ﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
		END
	END
		
		
	DELETE FROM WA_POS日別時間別ﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

-- Add -S- Rev 13.3.21
/*  A_日別INOUT時間別ﾒﾆｭｰＦ更新 */
	DELETE A_日別INOUT時間別ﾒﾆｭｰF FROM A_日別INOUT時間別ﾒﾆｭｰF INNER JOIN WA_POS日別INOUT時間別ﾒﾆｭｰF 
		ON A_日別INOUT時間別ﾒﾆｭｰF.企業CD = WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD
	   AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD
	   AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = WA_POS日別INOUT時間別ﾒﾆｭｰF.売上日
	WHERE WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND WA_POS日別INOUT時間別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_日別INOUT時間別ﾒﾆｭｰF
	WHERE A_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND A_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND A_日別INOUT時間別ﾒﾆｭｰF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* エラーデータ(NEC-i連携用) */
				INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付
				FROM WA_POS日別INOUT時間別ﾒﾆｭｰF
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
				  AND ﾒﾆｭｰCD = '0'
				  
		/* ｻｰﾊﾞｰ優先 */
		SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate

			/*ﾒﾆｭｰﾏｽﾀより設定*/
			IF  @numChkData IS NULL 
			BEGIN
				INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD,
			                   	 M_店舗.業態CD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売上日,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売上時,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売上分,
			                   	 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.O数量,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.O売価金額,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.S数量,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売価 AS WA_売価,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.原価 AS WA_原価,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WA_POS日別INOUT時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WA_POS日別INOUT時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
			  					   AND WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
					   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
			ELSE
			/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
			BEGIN
				INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD,
								 M_店舗.業態CD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売上日,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売上時,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売上分,
			                   	 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.O数量,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.O売価金額,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.S数量,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.売価 AS WA_売価,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.原価 AS WA_原価,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WA_POS日別INOUT時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WA_POS日別INOUT時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON WA_POS日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND WA_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
			  					   AND WA_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
		/* ﾛｰｶﾙ優先 */
			INSERT INTO A_日別INOUT時間別ﾒﾆｭｰF SELECT * FROM WA_POS日別INOUT時間別ﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
		END
	END
		
		
	DELETE FROM WA_POS日別INOUT時間別ﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
-- Add -E- Rev 13.3.21

/* A_日別ﾒﾆｭｰﾌﾘｰ集計F 更新 */

	/* 既存データ削除 */
	DELETE A_日別ﾒﾆｭｰﾌﾘｰ集計F FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F INNER JOIN WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
		ON A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
		AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
		AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
	WHERE WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
		AND WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @Tenpo
		AND WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @UriDate
		
	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	/* データ削除確認 */
	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_日別ﾒﾆｭｰﾌﾘｰ集計F
	WHERE A_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
		AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @Tenpo
		AND A_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @UriDate
		
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* ｻｰﾊﾞｰ優先 */
			/* エラーデータ(NEC-i連携用) */
			INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F
				       (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
					    ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
						ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
						数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付)
			SELECT 企業CD,店舗CD,売上日,0,0,ﾒﾆｭｰCD,
				   ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
			       '','',ﾒﾆｭｰ名称,
				   ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
				   数量,0,0,売価金額,0,ﾕｰｻﾞID,更新日付 
			FROM WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
			WHERE 企業CD = @KigyoCd
				AND 店舗CD = @Tenpo
				AND 売上日 = @UriDate
				AND ﾒﾆｭｰCD = '0'

			/* 店舗ﾒﾆｭｰを登録している店舗か？ */
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
				AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
				AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
				AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate
	
			IF  @numChkData IS NULL 
			BEGIN
				/* ﾒﾆｭｰﾏｽﾀより設定 */
				INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F
						   (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
						    ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
					   ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
				       RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
					   ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
					   数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
				            CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	FROM 
				        (SELECT WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
				                M_店舗.業態CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日,
				                WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.数量,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額,
								CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価 AS WA_売価,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.原価 AS WA_原価,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
				                WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付
						FROM M_店舗 LEFT JOIN WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
						ON M_店舗.企業CD = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
						AND M_店舗.店舗CD = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
						LEFT JOIN M_ﾒﾆｭｰ
						ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
						AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  		AND WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				LEFT JOIN M_ﾒﾆｭｰ部門 
				ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
				AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
				AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				WHERE M_MENU.企業CD = @KigyoCd  
				AND M_MENU.店舗CD = @Tenpo
				AND M_MENU.売上日 = @UriDate
				AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU						   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
			ELSE
			BEGIN
				/* 店舗ﾒﾆｭｰﾏｽﾀより設定 */
				INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F
						   (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
						    ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
					   ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
					   RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
					   ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
					   数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
				            CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WA_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WA_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WA_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WA_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WA_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	FROM 
				        (SELECT WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								M_店舗.業態CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日,
				                WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.数量,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD AS WA_ﾒﾆｭｰ部門CD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 AS WA_ﾒﾆｭｰ名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価 AS WA_売価,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.原価 AS WA_原価,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 AS WA_ﾒﾆｭｰ部門名称,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WA_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
				                WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID,
								WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付
						FROM M_店舗 LEFT JOIN WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
						ON M_店舗.企業CD = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
						AND M_店舗.店舗CD = WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
						LEFT JOIN M_店舗ﾒﾆｭｰ
						ON WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
						AND WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  		AND WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU
				LEFT JOIN M_店舗ﾒﾆｭｰ部門 
				ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
				AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
				AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				WHERE M_MENU.企業CD = @KigyoCd  
				AND M_MENU.店舗CD = @Tenpo
				AND M_MENU.売上日 = @UriDate
				AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
					      
				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
			/* ﾛｰｶﾙ優先 */
			INSERT INTO A_日別ﾒﾆｭｰﾌﾘｰ集計F SELECT * FROM WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
			WHERE 企業CD = @KigyoCd
				AND 店舗CD = @Tenpo
				AND 売上日 = @UriDate
		END
	END

	/* ワークデータの削除 */
	DELETE FROM WA_POS日別ﾒﾆｭｰﾌﾘｰ集計F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

/*  日別時間F更新 */

	SET @intError = 200
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別時間売上F
	WHERE A_日別時間売上F.企業CD = @KigyoCd
	AND A_日別時間売上F.店舗CD = @Tenpo
	AND A_日別時間売上F.売上日 = @UriDate
	AND A_日別時間売上F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別時間売上F
		WHERE WA_POS日別時間売上F.企業CD = @KigyoCd
		AND WA_POS日別時間売上F.店舗CD = @Tenpo
		AND WA_POS日別時間売上F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別時間売上F FROM A_日別時間売上F INNER JOIN WA_POS日別時間売上F 
			ON A_日別時間売上F.企業CD = WA_POS日別時間売上F.企業CD
		   AND A_日別時間売上F.店舗CD = WA_POS日別時間売上F.店舗CD
		   AND A_日別時間売上F.売上日 = WA_POS日別時間売上F.売上日
		 WHERE WA_POS日別時間売上F.企業CD = @KigyoCd
		   AND WA_POS日別時間売上F.店舗CD = @Tenpo
		   AND WA_POS日別時間売上F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	
		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別時間売上F
		WHERE A_日別時間売上F.企業CD = @KigyoCd
		  AND A_日別時間売上F.店舗CD = @Tenpo
	  	  AND A_日別時間売上F.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別時間売上F (
				企業CD,店舗CD,売上日,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付)
			SELECT 
				企業CD,店舗CD,売上日,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付
			FROM WA_POS日別時間売上F
			WHERE WA_POS日別時間売上F.企業CD = @KigyoCd
			  AND WA_POS日別時間売上F.店舗CD = @Tenpo
			  AND WA_POS日別時間売上F.売上日 = @UriDate	
	
			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別時間売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

-- Add -S- Rev 13.3.21
/*  A_日別INOUT時間売上F更新 */
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別INOUT時間売上F
	WHERE A_日別INOUT時間売上F.企業CD = @KigyoCd
	AND A_日別INOUT時間売上F.店舗CD = @Tenpo
	AND A_日別INOUT時間売上F.売上日 = @UriDate
	AND A_日別INOUT時間売上F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別INOUT時間売上F
		WHERE WA_POS日別INOUT時間売上F.企業CD = @KigyoCd
		AND WA_POS日別INOUT時間売上F.店舗CD = @Tenpo
		AND WA_POS日別INOUT時間売上F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別INOUT時間売上F FROM A_日別INOUT時間売上F INNER JOIN WA_POS日別INOUT時間売上F 
			ON A_日別INOUT時間売上F.企業CD = WA_POS日別INOUT時間売上F.企業CD
		   AND A_日別INOUT時間売上F.店舗CD = WA_POS日別INOUT時間売上F.店舗CD
		   AND A_日別INOUT時間売上F.売上日 = WA_POS日別INOUT時間売上F.売上日
		 WHERE WA_POS日別INOUT時間売上F.企業CD = @KigyoCd
		   AND WA_POS日別INOUT時間売上F.店舗CD = @Tenpo
		   AND WA_POS日別INOUT時間売上F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
	
		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別INOUT時間売上F
		WHERE A_日別INOUT時間売上F.企業CD = @KigyoCd
		  AND A_日別INOUT時間売上F.店舗CD = @Tenpo
	  	  AND A_日別INOUT時間売上F.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別INOUT時間売上F (
				企業CD,店舗CD,売上日,INOUT区分,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付)
			SELECT 
				企業CD,店舗CD,売上日,INOUT区分,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付
			FROM WA_POS日別INOUT時間売上F
			WHERE WA_POS日別INOUT時間売上F.企業CD = @KigyoCd
			  AND WA_POS日別INOUT時間売上F.店舗CD = @Tenpo
			  AND WA_POS日別INOUT時間売上F.売上日 = @UriDate	
	
			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別INOUT時間売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
-- Add -E- Rev 13.3.21

/*  日別売上F更新 */

	SET @intError = 300

	/* システム日付を取得 */
	SET @strSystemDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			

	/* 事前入力データ登録区分を取得 */

	/* 初期値として1(上書き)をセットする */
	SET @intInputDataTourokuKubun = 1
	
	SELECT @intInputDataTourokuKubun = 日報事前入力データ登録区分
	FROM M_企業修正 WITH(NOLOCK) 
	WHERE 企業CD = @KigyoCd

	SET @intError = @@error
    IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別売上F
	WHERE A_日別売上F.企業CD = @KigyoCd
	AND A_日別売上F.店舗CD = @Tenpo
	AND A_日別売上F.売上日 = @UriDate
	AND A_日別売上F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別売上F
		WHERE WA_POS日別売上F.企業CD = @KigyoCd
		AND WA_POS日別売上F.店舗CD = @Tenpo
		AND WA_POS日別売上F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別売上F FROM A_日別売上F INNER JOIN WA_POS日別売上F 
			ON A_日別売上F.企業CD = WA_POS日別売上F.企業CD
		   AND A_日別売上F.店舗CD = WA_POS日別売上F.店舗CD
		   AND A_日別売上F.売上日 = WA_POS日別売上F.売上日
		WHERE WA_POS日別売上F.企業CD = @KigyoCd
		  AND WA_POS日別売上F.店舗CD = @Tenpo
		  AND WA_POS日別売上F.売上日 = @UriDate
	
		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	
		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別売上F
		WHERE A_日別売上F.企業CD = @KigyoCd
		  AND A_日別売上F.店舗CD = @Tenpo
		  AND A_日別売上F.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			/* 合算結果データチェック（※事前入力データ登録区分 = 2(合算)の場合のみ） */

			/* 初期値として0(合算可)をセットする */
			SET @intGassanCheckNGFlg = 0

			IF @intInputDataTourokuKubun = 2
				BEGIN	
					/* ①A_日別売上Fへの登録内容をﾁｪｯｸ */
					SET @numChkData = NULL
					SELECT @numChkData = VA_POS日別売上_事前入力考慮.企業CD
					FROM VA_POS日別売上_事前入力考慮
					WHERE VA_POS日別売上_事前入力考慮.企業CD = @KigyoCd
					AND VA_POS日別売上_事前入力考慮.店舗CD = @Tenpo
					AND VA_POS日別売上_事前入力考慮.売上日 = @UriDate
					AND (
						VA_POS日別売上_事前入力考慮.総売上 > 999999999
						OR VA_POS日別売上_事前入力考慮.割引件数 > 999999
						OR VA_POS日別売上_事前入力考慮.割引金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.値引件数 > 999999
						OR VA_POS日別売上_事前入力考慮.値引金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.販促券件数 > 999999
						OR VA_POS日別売上_事前入力考慮.販促券金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.ｻｰﾋﾞｽ料 > 999999999
						OR VA_POS日別売上_事前入力考慮.純売上 > 999999999
						OR VA_POS日別売上_事前入力考慮.外税対象売上 > 999999999
						OR VA_POS日別売上_事前入力考慮.内税対象売上 > 999999999
						OR VA_POS日別売上_事前入力考慮.非課税対象売上 > 999999999
						OR VA_POS日別売上_事前入力考慮.消費税 > 999999999
						OR VA_POS日別売上_事前入力考慮.内税消費税 > 999999999
						OR VA_POS日別売上_事前入力考慮.組数 > 999999
						OR VA_POS日別売上_事前入力考慮.客数 > 999999
						OR VA_POS日別売上_事前入力考慮.現金売上件数 > 999999
						OR VA_POS日別売上_事前入力考慮.現金売上金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.ｸﾚｼﾞｯﾄ売上件数 > 999999
						OR VA_POS日別売上_事前入力考慮.ｸﾚｼﾞｯﾄ売上金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.金券売上件数 > 999999
						OR VA_POS日別売上_事前入力考慮.金券売上金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭あり件数 > 999999
						OR VA_POS日別売上_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭あり金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭なし件数 > 999999
						OR VA_POS日別売上_事前入力考慮.ｸｰﾎﾟﾝ売上釣銭なし金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.掛売売上件数 > 999999
						OR VA_POS日別売上_事前入力考慮.掛売売上金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.端数値引件数 > 999999
						OR VA_POS日別売上_事前入力考慮.端数値引金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.戻し件数 > 999999
						OR VA_POS日別売上_事前入力考慮.戻し金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.訂正件数 > 999999
						OR VA_POS日別売上_事前入力考慮.訂正金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.準備金 > 999999999
						OR VA_POS日別売上_事前入力考慮.入金件数 > 999999
						OR VA_POS日別売上_事前入力考慮.入金金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.出金件数 > 999999
						OR VA_POS日別売上_事前入力考慮.出金金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.返金件数 > 999999
						OR VA_POS日別売上_事前入力考慮.返金金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.ﾚｼﾞ残高 > 999999999
						OR VA_POS日別売上_事前入力考慮.銀行入金額 > 999999999
						OR VA_POS日別売上_事前入力考慮.釣銭回収額 > 999999999
						OR VA_POS日別売上_事前入力考慮.過不足 > 999999999
						OR VA_POS日別売上_事前入力考慮.仕入準備金 > 999999999
						OR VA_POS日別売上_事前入力考慮.仕入金 > 999999999
						OR VA_POS日別売上_事前入力考慮.繰越準備金 > 999999999
						OR VA_POS日別売上_事前入力考慮.入金後過不足 > 999999999
						OR VA_POS日別売上_事前入力考慮.金種10000 > 9999
						OR VA_POS日別売上_事前入力考慮.金種5000 > 9999
						OR VA_POS日別売上_事前入力考慮.金種2000 > 9999
						OR VA_POS日別売上_事前入力考慮.金種1000 > 9999
						OR VA_POS日別売上_事前入力考慮.金種500 > 9999
						OR VA_POS日別売上_事前入力考慮.金種100 > 9999
						OR VA_POS日別売上_事前入力考慮.金種50 > 9999
						OR VA_POS日別売上_事前入力考慮.金種10 > 9999
						OR VA_POS日別売上_事前入力考慮.金種5 > 9999
						OR VA_POS日別売上_事前入力考慮.金種1 > 99999
						OR VA_POS日別売上_事前入力考慮.値割引税  > 999999999
						OR VA_POS日別売上_事前入力考慮.外税対象売上_標準税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.外税対象売上_軽減税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.内税対象売上_標準税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.内税対象売上_軽減税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.消費税_標準税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.消費税_軽減税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.内税消費税_標準税率分  > 999999999
						OR VA_POS日別売上_事前入力考慮.内税消費税_軽減税率分  > 999999999
					)

					SET @intError = @@error
					IF @@error <> 0 GOTO Error_Proc
					
					IF @numChkData IS NULL
						BEGIN
							/* ②A_日別売上F2への登録内容をﾁｪｯｸ */
							SELECT @numChkData = VA_POS日別売上2_事前入力考慮.企業CD
							FROM VA_POS日別売上2_事前入力考慮
							WHERE VA_POS日別売上2_事前入力考慮.企業CD = @KigyoCd
							AND VA_POS日別売上2_事前入力考慮.店舗CD = @Tenpo
							AND VA_POS日別売上2_事前入力考慮.売上日 = @UriDate
							AND (
								VA_POS日別売上2_事前入力考慮.販促対象売上 > 999999999
								OR VA_POS日別売上2_事前入力考慮.立替金 > 999999999
								OR VA_POS日別売上2_事前入力考慮.領収証発行金額 > 999999999
								OR VA_POS日別売上2_事前入力考慮.ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数 > 999999
								OR VA_POS日別売上2_事前入力考慮.ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額 > 999999999
								OR VA_POS日別売上2_事前入力考慮.会計前一括取消件数 > 999999
								OR VA_POS日別売上2_事前入力考慮.会計前一括取消金額 > 999999999
							)

							SET @intError = @@error
							IF @@error <> 0 GOTO Error_Proc
						END

					IF @numChkData IS NOT NULL
						BEGIN
							/* 1(合算不可)をセットする */
							SET @intGassanCheckNGFlg = 1

							/* エラー内容文字列を取得 */
							SET @strErrString = '（取込企業CD/店舗CD：' + CAST(@KigyoCd AS varchar) + '/' + CAST(@Tenpo AS varchar) + '）事前入力データとの合算処理でエラーとなりました。連携データで取込済です。売上日報の登録内容をご確認ください。【売上日：' + @UriDate + '】'

							/* ③[L_POS再取込指示F]を登録（合算でエラーとなるためPOSのデータのまま取り込むことを通知） */
							INSERT INTO L_POS再取込指示F (
								POS種別
								, 取込処理日時
								, 処理ｽﾃｰﾀｽ
								, 売上日
								, ﾌｧｲﾙ名
								, ﾌｧｲﾙﾊﾟｽ
								, ｴﾗｰ内容
								, 取込企業CD
								, 取込店舗CD
								, 画面指定企業CD
								, 画面指定店舗CD
								, 再取込方法区分
								, 再取込処理日時
								, 再取込処理ﾕｰｻﾞID
								, ﾒｰﾙ送信ﾌﾗｸﾞ
								, ﾌﾟﾛｸﾞﾗﾑID
							)
							VALUES (
								99  --(手入力)
								, @strSystemDate
								, 101  --(再取込不可)
								, @UriDate
								, ''
								, ''
								, @strErrString
								, @KigyoCd
								, @Tenpo
								, 0
								, 0
								, 0
								, ''
								, ''
								, 0
								, 'stored'
							)

							SET @intError = @@error
							IF @@error <> 0 GOTO Error_Proc
						END
				END

			/* 実データ登録 */
			IF @intInputDataTourokuKubun = 2 AND @intGassanCheckNGFlg = 1
				BEGIN
					/* 合算不可の場合：POSのデータをそのまま登録 */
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
					FROM WA_POS日別売上F
					WHERE WA_POS日別売上F.企業CD = @KigyoCd
					AND WA_POS日別売上F.店舗CD = @Tenpo
					AND WA_POS日別売上F.売上日 = @UriDate

					SET @intError = @@error
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					/* 上書き or 合算可の場合：事前入力データを加味して登録 */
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
					FROM VA_POS日別売上_事前入力考慮
					WHERE VA_POS日別売上_事前入力考慮.企業CD = @KigyoCd
					AND VA_POS日別売上_事前入力考慮.店舗CD = @Tenpo
					AND VA_POS日別売上_事前入力考慮.売上日 = @UriDate

					SET @intError = @@error
					IF @@error <> 0 GOTO Error_Proc
				END

			/* 合算済み区分をUPDATE（※合算可の場合のみ） */
			IF @intInputDataTourokuKubun = 2 AND @intGassanCheckNGFlg = 0
				BEGIN
					UPDATE A_日報事前入力F 
					SET 合算済み区分 = 1  --(合算済み)
						, ﾕｰｻﾞID = 'stored'
						, 更新日付 = @strSystemDate
					WHERE 企業CD = @KigyoCd
					AND 店舗CD = @Tenpo
					AND 売上日 = @UriDate
					AND EXISTS (
						SELECT *
						FROM WA_POS日別売上F
						WHERE WA_POS日別売上F.企業CD = A_日報事前入力F.企業CD
						AND WA_POS日別売上F.店舗CD = A_日報事前入力F.店舗CD
						AND WA_POS日別売上F.売上日 = A_日報事前入力F.売上日
					)

					SET @intError = @@error
					IF @@error <> 0 GOTO Error_Proc
				END
		END
	END

	/* ワークデータの削除 */

	--※A_日別売上F2の登録判断でWA_POS日別売上Fを基準にするため、ここでは削除せず、A_日別売上F2の登録まで完了した後に削除する


-- ▼▼ Rev 13.2.12 ▼▼
/*  日別売上F2更新 */

	SET @intError = 300
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別売上F2
	WHERE A_日別売上F2.企業CD = @KigyoCd
	AND A_日別売上F2.店舗CD = @Tenpo
	AND A_日別売上F2.売上日 = @UriDate
	AND A_日別売上F2.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別売上F
		WHERE WA_POS日別売上F.企業CD = @KigyoCd
		AND WA_POS日別売上F.店舗CD = @Tenpo
		AND WA_POS日別売上F.売上日 = @UriDate
	)--※WA_POS日別売上F2の登録はView内でWA_POS日別売上Fの存在有無によって判断しているため、既存データの更新判断はWA_POS日別売上Fを元に判断する

	IF @numChkData = 0
	BEGIN
		--※WA_POS日別売上Fが存在すればA_日別売上F2の登録ロジックは通るのでWA_POS日別売上Fを削除時の判断基準とする
		DELETE A_日別売上F2 FROM A_日別売上F2 INNER JOIN WA_POS日別売上F 
			ON A_日別売上F2.企業CD = WA_POS日別売上F.企業CD
		   AND A_日別売上F2.店舗CD = WA_POS日別売上F.店舗CD
		   AND A_日別売上F2.売上日 = WA_POS日別売上F.売上日
		WHERE WA_POS日別売上F.企業CD = @KigyoCd
		  AND WA_POS日別売上F.店舗CD = @Tenpo
		  AND WA_POS日別売上F.売上日 = @UriDate
	
		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
	
		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別売上F2
		WHERE A_日別売上F2.企業CD = @KigyoCd
		  AND A_日別売上F2.店舗CD = @Tenpo
		  AND A_日別売上F2.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			/* 実データ登録 */
			IF @intInputDataTourokuKubun = 2 AND @intGassanCheckNGFlg = 1
				BEGIN
					/* 合算不可の場合：POSのデータをそのまま登録 */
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
						, 割引券支払合計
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
						, 割引券支払合計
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
					FROM WA_POS日別売上F2
					WHERE WA_POS日別売上F2.企業CD = @KigyoCd
					AND WA_POS日別売上F2.店舗CD = @Tenpo
					AND WA_POS日別売上F2.売上日 = @UriDate

					SET @intError = @@error
					IF @@error <> 0 GOTO Error_Proc
				END
			ELSE
				BEGIN
					/* 上書き or 合算可の場合：事前入力データを加味して登録 */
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
						, 割引券支払合計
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
						, 割引券支払合計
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
					FROM VA_POS日別売上2_事前入力考慮
					WHERE VA_POS日別売上2_事前入力考慮.企業CD = @KigyoCd
					AND VA_POS日別売上2_事前入力考慮.店舗CD = @Tenpo
					AND VA_POS日別売上2_事前入力考慮.売上日 = @UriDate

					SET @intError = @@error
					IF @@error <> 0 GOTO Error_Proc
				END
		END
	END

	/* ワークデータの削除 */

	--※A_日別売上F2の登録判断にWA_POS日別売上Fを利用しているため、A_日別売上F2の登録まで完了した後にWA_POS日別売上F(2)をまとめて削除する

	DELETE FROM WA_POS日別売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	DELETE FROM WA_POS日別売上F2 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

-- ▲▲ Rev 13.2.12 ▲▲


/*  日別チケット売上F更新 */
	SET @intError = 400
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別ﾁｹｯﾄ売上F
	WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
	AND A_日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
	AND A_日別ﾁｹｯﾄ売上F.売上日 = @UriDate
	AND A_日別ﾁｹｯﾄ売上F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別ﾁｹｯﾄ売上F
		WHERE WA_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
		AND WA_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
		AND WA_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別ﾁｹｯﾄ売上F FROM A_日別ﾁｹｯﾄ売上F INNER JOIN WA_POS日別ﾁｹｯﾄ売上F 
			ON A_日別ﾁｹｯﾄ売上F.企業CD = WA_POS日別ﾁｹｯﾄ売上F.企業CD
		   AND A_日別ﾁｹｯﾄ売上F.店舗CD = WA_POS日別ﾁｹｯﾄ売上F.店舗CD
		   AND A_日別ﾁｹｯﾄ売上F.売上日 = WA_POS日別ﾁｹｯﾄ売上F.売上日
		WHERE WA_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
		  AND WA_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
		  AND WA_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate
	
		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	
		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別ﾁｹｯﾄ売上F
		WHERE A_日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
		  AND A_日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
		  AND A_日別ﾁｹｯﾄ売上F.売上日 = @UriDate
	
		IF  @numChkData IS NULL 
		BEGIN
			IF @MenuKbn = 1 OR @MenuKbn = 2
			BEGIN
				/* サーバ優先の場合 */
				INSERT INTO A_日別ﾁｹｯﾄ売上F(
					企業CD, 店舗CD, 売上日, ﾁｹｯﾄCD, ﾁｹｯﾄ名称, 件数, 金額, ﾕｰｻﾞID, 更新日付)
					SELECT WA_POS日別ﾁｹｯﾄ売上F.企業CD, WA_POS日別ﾁｹｯﾄ売上F.店舗CD
						, WA_POS日別ﾁｹｯﾄ売上F.売上日, WA_POS日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
						, CASE WHEN M_売上ﾁｹｯﾄ.名称 IS NULL THEN '' ELSE M_売上ﾁｹｯﾄ.名称 END
						, WA_POS日別ﾁｹｯﾄ売上F.件数, WA_POS日別ﾁｹｯﾄ売上F.金額
						, WA_POS日別ﾁｹｯﾄ売上F.ﾕｰｻﾞID, WA_POS日別ﾁｹｯﾄ売上F.更新日付
					FROM WA_POS日別ﾁｹｯﾄ売上F LEFT JOIN M_売上ﾁｹｯﾄ ON
						WA_POS日別ﾁｹｯﾄ売上F.企業CD = M_売上ﾁｹｯﾄ.企業CD
						AND WA_POS日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = M_売上ﾁｹｯﾄ.ﾁｹｯﾄCD
					WHERE WA_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
						AND WA_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
						AND WA_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate
			END
			ELSE
			BEGIN
				/* ローカル優先の場合 */
				INSERT INTO A_日別ﾁｹｯﾄ売上F 
					SELECT * FROM WA_POS日別ﾁｹｯﾄ売上F
					WHERE WA_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
					  AND WA_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
					  AND WA_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate	
			END
	
			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別ﾁｹｯﾄ売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/*  日別支払明細F更新 */

--	SET @intError = 500
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別売上支払明細F
	WHERE A_日別売上支払明細F.企業CD = @KigyoCd
	AND A_日別売上支払明細F.店舗CD = @Tenpo
	AND A_日別売上支払明細F.売上日 = @UriDate
	AND A_日別売上支払明細F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別売上支払明細F
		WHERE WA_POS日別売上支払明細F.企業CD = @KigyoCd
		AND WA_POS日別売上支払明細F.店舗CD = @Tenpo
		AND WA_POS日別売上支払明細F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別売上支払明細F FROM A_日別売上支払明細F INNER JOIN WA_POS日別売上支払明細F 
			ON A_日別売上支払明細F.企業CD = WA_POS日別売上支払明細F.企業CD
		   AND A_日別売上支払明細F.店舗CD = WA_POS日別売上支払明細F.店舗CD
		   AND A_日別売上支払明細F.売上日 = WA_POS日別売上支払明細F.売上日
		WHERE WA_POS日別売上支払明細F.企業CD = @KigyoCd
		  AND WA_POS日別売上支払明細F.店舗CD = @Tenpo
		  AND WA_POS日別売上支払明細F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別売上支払明細F
		WHERE A_日別売上支払明細F.企業CD = @KigyoCd
		  AND A_日別売上支払明細F.店舗CD = @Tenpo
		  AND A_日別売上支払明細F.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別売上支払明細F  
			SELECT * FROM WA_POS日別売上支払明細F 
			WHERE WA_POS日別売上支払明細F.企業CD = @KigyoCd
			  AND WA_POS日別売上支払明細F.店舗CD = @Tenpo
			  AND WA_POS日別売上支払明細F.売上日 = @UriDate	
	
			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別売上支払明細F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/* add-sta 2008/10/30 */
/* 日別売上支払明細F2 */
--	SET @intError = 500
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別売上支払明細F2
	WHERE A_日別売上支払明細F2.企業CD = @KigyoCd
	AND A_日別売上支払明細F2.店舗CD = @Tenpo
	AND A_日別売上支払明細F2.売上日 = @UriDate
	AND A_日別売上支払明細F2.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別売上支払明細F2
		WHERE WA_POS日別売上支払明細F2.企業CD = @KigyoCd
		AND WA_POS日別売上支払明細F2.店舗CD = @Tenpo
		AND WA_POS日別売上支払明細F2.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別売上支払明細F2 FROM A_日別売上支払明細F2 INNER JOIN WA_POS日別売上支払明細F2 
			ON A_日別売上支払明細F2.企業CD = WA_POS日別売上支払明細F2.企業CD
		   AND A_日別売上支払明細F2.店舗CD = WA_POS日別売上支払明細F2.店舗CD
		   AND A_日別売上支払明細F2.売上日 = WA_POS日別売上支払明細F2.売上日
		WHERE WA_POS日別売上支払明細F2.企業CD = @KigyoCd
		  AND WA_POS日別売上支払明細F2.店舗CD = @Tenpo
		  AND WA_POS日別売上支払明細F2.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別売上支払明細F2
		WHERE A_日別売上支払明細F2.企業CD = @KigyoCd
		  AND A_日別売上支払明細F2.店舗CD = @Tenpo
		  AND A_日別売上支払明細F2.売上日 = @UriDate
		
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別売上支払明細F2  
			SELECT * FROM WA_POS日別売上支払明細F2 
			WHERE WA_POS日別売上支払明細F2.企業CD = @KigyoCd
			  AND WA_POS日別売上支払明細F2.店舗CD = @Tenpo
			  AND WA_POS日別売上支払明細F2.売上日 = @UriDate
	
			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別売上支払明細F2
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc
/* add-end 2008/10/30 */

/*  日別値引明細F更新 */

--	SET @intError = 500
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別値引明細F
	WHERE A_日別値引明細F.企業CD = @KigyoCd
	AND A_日別値引明細F.店舗CD = @Tenpo
	AND A_日別値引明細F.売上日 = @UriDate
	AND A_日別値引明細F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別値引明細F
		WHERE WA_POS日別値引明細F.企業CD = @KigyoCd
		AND WA_POS日別値引明細F.店舗CD = @Tenpo
		AND WA_POS日別値引明細F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別値引明細F FROM A_日別値引明細F INNER JOIN WA_POS日別値引明細F 
			ON A_日別値引明細F.企業CD = WA_POS日別値引明細F.企業CD
		   AND A_日別値引明細F.店舗CD = WA_POS日別値引明細F.店舗CD
		   AND A_日別値引明細F.売上日 = WA_POS日別値引明細F.売上日
		WHERE WA_POS日別値引明細F.企業CD = @KigyoCd
		  AND WA_POS日別値引明細F.店舗CD = @Tenpo
		  AND WA_POS日別値引明細F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別値引明細F
		WHERE A_日別値引明細F.企業CD = @KigyoCd
		  AND A_日別値引明細F.店舗CD = @Tenpo
		  AND A_日別値引明細F.売上日 = @UriDate
	
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別値引明細F  
			SELECT * FROM WA_POS日別値引明細F 
			WHERE WA_POS日別値引明細F.企業CD = @KigyoCd
			  AND WA_POS日別値引明細F.店舗CD = @Tenpo
			  AND WA_POS日別値引明細F.売上日 = @UriDate	

			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別値引明細F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/* add-sta 2008/10/30 */
/* 日別値引明細F2 */
--	SET @intError = 500
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別値引明細F2
	WHERE A_日別値引明細F2.企業CD = @KigyoCd
	AND A_日別値引明細F2.店舗CD = @Tenpo
	AND A_日別値引明細F2.売上日 = @UriDate
	AND A_日別値引明細F2.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別値引明細F2
		WHERE WA_POS日別値引明細F2.企業CD = @KigyoCd
		AND WA_POS日別値引明細F2.店舗CD = @Tenpo
		AND WA_POS日別値引明細F2.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別値引明細F2 FROM A_日別値引明細F2 INNER JOIN WA_POS日別値引明細F2 
			ON A_日別値引明細F2.企業CD = WA_POS日別値引明細F2.企業CD
		   AND A_日別値引明細F2.店舗CD = WA_POS日別値引明細F2.店舗CD
		   AND A_日別値引明細F2.売上日 = WA_POS日別値引明細F2.売上日
		WHERE WA_POS日別値引明細F2.企業CD = @KigyoCd
		  AND WA_POS日別値引明細F2.店舗CD = @Tenpo
		  AND WA_POS日別値引明細F2.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別値引明細F2
		WHERE A_日別値引明細F2.企業CD = @KigyoCd
		  AND A_日別値引明細F2.店舗CD = @Tenpo
		  AND A_日別値引明細F2.売上日 = @UriDate
	
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別値引明細F2  
			SELECT * FROM WA_POS日別値引明細F2 
			WHERE WA_POS日別値引明細F2.企業CD = @KigyoCd
			  AND WA_POS日別値引明細F2.店舗CD = @Tenpo
			  AND WA_POS日別値引明細F2.売上日 = @UriDate	

			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別値引明細F2 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc
/* add-end 2008/10/30 */

/*  日別客層F更新 追加 */

--	SET @intError = 600
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別客層F
	WHERE A_日別客層F.企業CD = @KigyoCd
	AND A_日別客層F.店舗CD = @Tenpo
	AND A_日別客層F.売上日 = @UriDate
	AND A_日別客層F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別客層F
		WHERE WA_POS日別客層F.企業CD = @KigyoCd
		AND WA_POS日別客層F.店舗CD = @Tenpo
		AND WA_POS日別客層F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別客層F FROM A_日別客層F INNER JOIN WA_POS日別客層F 
			ON A_日別客層F.企業CD = WA_POS日別客層F.企業CD
		   AND A_日別客層F.店舗CD = WA_POS日別客層F.店舗CD
		   AND A_日別客層F.売上日 = WA_POS日別客層F.売上日
		WHERE WA_POS日別客層F.企業CD = @KigyoCd
		  AND WA_POS日別客層F.店舗CD = @Tenpo
		  AND WA_POS日別客層F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別客層F
		WHERE A_日別客層F.企業CD = @KigyoCd
		  AND A_日別客層F.店舗CD = @Tenpo
		  AND A_日別客層F.売上日 = @UriDate
	
		IF  @numChkData IS NULL 
		BEGIN
			INSERT INTO A_日別客層F  
			SELECT * FROM WA_POS日別客層F 
			WHERE WA_POS日別客層F.企業CD = @KigyoCd
			  AND WA_POS日別客層F.店舗CD = @Tenpo
			  AND WA_POS日別客層F.売上日 = @UriDate	

			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
--			IF @@error <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別客層F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/*  日別時間別客層F更新 追加 */

--	SET @intError = 700

	DELETE A_日別時間別客層F FROM A_日別時間別客層F INNER JOIN WA_POS日別時間別客層F 
		ON A_日別時間別客層F.企業CD = WA_POS日別時間別客層F.企業CD
	   AND A_日別時間別客層F.店舗CD = WA_POS日別時間別客層F.店舗CD
	   AND A_日別時間別客層F.売上日 = WA_POS日別時間別客層F.売上日
	WHERE WA_POS日別時間別客層F.企業CD = @KigyoCd
	  AND WA_POS日別時間別客層F.店舗CD = @Tenpo
	  AND WA_POS日別時間別客層F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_日別時間別客層F
	WHERE A_日別時間別客層F.企業CD = @KigyoCd
	  AND A_日別時間別客層F.店舗CD = @Tenpo
	  AND A_日別時間別客層F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO A_日別時間別客層F  
		SELECT * FROM WA_POS日別時間別客層F 
		WHERE WA_POS日別時間別客層F.企業CD = @KigyoCd
		  AND WA_POS日別時間別客層F.店舗CD = @Tenpo
		  AND WA_POS日別時間別客層F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WA_POS日別時間別客層F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/*  日別時間別客層2017F更新 追加 */

--	SET @intError = 700

	DELETE A_日別時間別客層2017F FROM A_日別時間別客層2017F INNER JOIN WA_POS日別時間別客層2017F 
		ON A_日別時間別客層2017F.企業CD = WA_POS日別時間別客層2017F.企業CD
	   AND A_日別時間別客層2017F.店舗CD = WA_POS日別時間別客層2017F.店舗CD
	   AND A_日別時間別客層2017F.売上日 = WA_POS日別時間別客層2017F.売上日
	WHERE WA_POS日別時間別客層2017F.企業CD = @KigyoCd
	  AND WA_POS日別時間別客層2017F.店舗CD = @Tenpo
	  AND WA_POS日別時間別客層2017F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_日別時間別客層2017F
	WHERE A_日別時間別客層2017F.企業CD = @KigyoCd
	  AND A_日別時間別客層2017F.店舗CD = @Tenpo
	  AND A_日別時間別客層2017F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO A_日別時間別客層2017F  
		SELECT * FROM WA_POS日別時間別客層2017F 
		WHERE WA_POS日別時間別客層2017F.企業CD = @KigyoCd
		  AND WA_POS日別時間別客層2017F.店舗CD = @Tenpo
		  AND WA_POS日別時間別客層2017F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WA_POS日別時間別客層2017F
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc


/*  日別AG売上F更新 追加 */

--	SET @intError = 800

	DELETE A_日別AG売上F FROM A_日別AG売上F INNER JOIN WA_POS日別AG売上F 
		ON A_日別AG売上F.企業CD = WA_POS日別AG売上F.企業CD
	   AND A_日別AG売上F.店舗CD = WA_POS日別AG売上F.店舗CD
	   AND A_日別AG売上F.売上日 = WA_POS日別AG売上F.売上日
	WHERE WA_POS日別AG売上F.企業CD = @KigyoCd
	  AND WA_POS日別AG売上F.店舗CD = @Tenpo
	  AND WA_POS日別AG売上F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_日別AG売上F
	WHERE A_日別AG売上F.企業CD = @KigyoCd
	  AND A_日別AG売上F.店舗CD = @Tenpo
	  AND A_日別AG売上F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO A_日別AG売上F  
		SELECT * FROM WA_POS日別AG売上F 
		WHERE WA_POS日別AG売上F.企業CD = @KigyoCd
		  AND WA_POS日別AG売上F.店舗CD = @Tenpo
		  AND WA_POS日別AG売上F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WA_POS日別AG売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/* add-sta 2008/10/30 */
/* A_エラー日別メニューF */
	delete A_ｴﾗｰ日別ﾒﾆｭｰF from A_ｴﾗｰ日別ﾒﾆｭｰF inner join WA_POSｴﾗｰ日別ﾒﾆｭｰF
		on A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD
	   and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD
	   and A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = WA_POSｴﾗｰ日別ﾒﾆｭｰF.売上日
	where WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError = @@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	select @numChkData = 企業CD from A_ｴﾗｰ日別ﾒﾆｭｰF
	where A_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  and A_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  and A_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = @UriDate

	IF @numChkData IS NULL
	BEGIN
/*
		insert into A_ｴﾗｰ日別ﾒﾆｭｰF (
			企業CD, 店舗CD, 売上日
			, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD
			, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称
			, 数量, 売価, 原価
			, 売価金額, 原価金額
			, 確認ﾌﾗｸﾞ, ﾕｰｻﾞID, 更新日付
		)
		select
			WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD, WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WA_POSｴﾗｰ日別ﾒﾆｭｰF.売上日
			, WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD
			, '', '', M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
			, WA_POSｴﾗｰ日別ﾒﾆｭｰF.数量, WA_POSｴﾗｰ日別ﾒﾆｭｰF.売価, WA_POSｴﾗｰ日別ﾒﾆｭｰF.原価
			, WA_POSｴﾗｰ日別ﾒﾆｭｰF.売価金額, WA_POSｴﾗｰ日別ﾒﾆｭｰF.原価金額
			, 0, WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾕｰｻﾞID, WA_POSｴﾗｰ日別ﾒﾆｭｰF.更新日付
		from WA_POSｴﾗｰ日別ﾒﾆｭｰF left join M_ｴﾗｰ店舗ﾒﾆｭｰ
		   on WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.企業CD
		  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.店舗CD
		  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
		  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
		where WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = @KigyoCd
		  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @Tenpo
		  and WA_POSｴﾗｰ日別ﾒﾆｭｰF.売上日 = @UriDate
*/

		INSERT INTO A_ｴﾗｰ日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
								 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
		SELECT  				 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
							     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
		FROM 
			(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
	               	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
					CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
					CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
					CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
					CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
					CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
					CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
					数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
           	 FROM 
	           	(SELECT 
	                  	 WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD,
						 WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD,
						 M_店舗.業態CD,
						 WA_POSｴﾗｰ日別ﾒﾆｭｰF.売上日,
	                   	 WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						 WA_POSｴﾗｰ日別ﾒﾆｭｰF.数量,
						 WA_POSｴﾗｰ日別ﾒﾆｭｰF.売価金額,
	                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
	                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.売価 ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
	                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.原価 ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新原価 END AS GENKA,
	                   	 WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾕｰｻﾞID,
					     WA_POSｴﾗｰ日別ﾒﾆｭｰF.更新日付
						 FROM M_店舗 LEFT JOIN WA_POSｴﾗｰ日別ﾒﾆｭｰF 
					        ON M_店舗.企業CD = WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD
						   AND M_店舗.店舗CD = WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD
						 LEFT JOIN M_ｴﾗｰ店舗ﾒﾆｭｰ
						    ON WA_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.企業CD
						   AND WA_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.店舗CD
	  					   AND WA_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
	         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
	            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
	           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
	           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
	         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
	            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
	           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
	           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
	         WHERE M_MENU.企業CD = @KigyoCd  
	           AND M_MENU.店舗CD = @Tenpo
			   AND M_MENU.売上日 = @UriDate) AS MENU

		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

	END

	delete from WA_POSｴﾗｰ日別ﾒﾆｭｰF
	where 企業CD = @KigyoCd
	  and 店舗CD = @Tenpo
	  and 売上日 = @UriDate

	SET @intError = @@error
	IF @intError <> 0 GOTO Error_Proc
/* add-end 2008/10/30 */

/* add-sta 2012/02/14 */
/* 日別クレジット売上 */
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM A_日別ｸﾚｼﾞｯﾄ売上F
	WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
	AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
	AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
	AND A_日別ｸﾚｼﾞｯﾄ売上F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WA_POS日別ｸﾚｼﾞｯﾄ売上F
		WHERE WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
		AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
		AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE A_日別ｸﾚｼﾞｯﾄ売上F FROM A_日別ｸﾚｼﾞｯﾄ売上F INNER JOIN WA_POS日別ｸﾚｼﾞｯﾄ売上F 
			ON A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD
		   AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD
		   AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = WA_POS日別ｸﾚｼﾞｯﾄ売上F.売上日
		WHERE WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
		  AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
		  AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM A_日別ｸﾚｼﾞｯﾄ売上F
		WHERE A_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
		  AND A_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
		  AND A_日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
	
		IF  @numChkData IS NULL 
		BEGIN
			IF @MenuKbn = 1 OR @MenuKbn = 2
			BEGIN
				/* サーバ優先の場合 */
				INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F(
					企業CD, 店舗CD, 売上日, ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, 件数, 金額, ｷｬﾝｾﾙ件数, ｷｬﾝｾﾙ金額, ﾕｰｻﾞID, 更新日付)
					SELECT WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD, WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD
						, WA_POS日別ｸﾚｼﾞｯﾄ売上F.売上日, WA_POS日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD
						, CASE WHEN M_ｸﾚｼﾞｯﾄ会社.ｸﾚｼﾞｯﾄ会社名称 IS NULL THEN '' ELSE M_ｸﾚｼﾞｯﾄ会社.ｸﾚｼﾞｯﾄ会社名称 END
						, WA_POS日別ｸﾚｼﾞｯﾄ売上F.件数, WA_POS日別ｸﾚｼﾞｯﾄ売上F.金額
						, WA_POS日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数, WA_POS日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額
						, WA_POS日別ｸﾚｼﾞｯﾄ売上F.ﾕｰｻﾞID, WA_POS日別ｸﾚｼﾞｯﾄ売上F.更新日付
					FROM WA_POS日別ｸﾚｼﾞｯﾄ売上F LEFT JOIN M_ｸﾚｼﾞｯﾄ会社 ON
						WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = M_ｸﾚｼﾞｯﾄ会社.企業CD
						AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = M_ｸﾚｼﾞｯﾄ会社.店舗CD
						AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD = M_ｸﾚｼﾞｯﾄ会社.ｸﾚｼﾞｯﾄ会社CD
					WHERE WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
						AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
						AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
			END
			ELSE
			BEGIN
				/* ローカル優先の場合 */
			INSERT INTO A_日別ｸﾚｼﾞｯﾄ売上F  
			SELECT * FROM WA_POS日別ｸﾚｼﾞｯﾄ売上F 
			WHERE WA_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
			  AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
			  AND WA_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate	
			END

			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WA_POS日別ｸﾚｼﾞｯﾄ売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
/* add-end 2012/02/14 */

/*  A_取消ﾚｼｰﾄHF 追加 */

	SET @intError = 800

	DELETE A_取消ﾚｼｰﾄHF FROM A_取消ﾚｼｰﾄHF INNER JOIN WA_POS取消ﾚｼｰﾄHF 
		ON A_取消ﾚｼｰﾄHF.企業CD = WA_POS取消ﾚｼｰﾄHF.企業CD
	   AND A_取消ﾚｼｰﾄHF.店舗CD = WA_POS取消ﾚｼｰﾄHF.店舗CD
	   AND A_取消ﾚｼｰﾄHF.売上日 = WA_POS取消ﾚｼｰﾄHF.売上日
	WHERE WA_POS取消ﾚｼｰﾄHF.企業CD = @KigyoCd
	  AND WA_POS取消ﾚｼｰﾄHF.店舗CD = @Tenpo
	  AND WA_POS取消ﾚｼｰﾄHF.売上日 = @UriDate

	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_取消ﾚｼｰﾄHF
	WHERE A_取消ﾚｼｰﾄHF.企業CD = @KigyoCd
	  AND A_取消ﾚｼｰﾄHF.店舗CD = @Tenpo
	  AND A_取消ﾚｼｰﾄHF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO A_取消ﾚｼｰﾄHF  
		SELECT * FROM WA_POS取消ﾚｼｰﾄHF 
		WHERE WA_POS取消ﾚｼｰﾄHF .企業CD = @KigyoCd
		  AND WA_POS取消ﾚｼｰﾄHF .店舗CD = @Tenpo
		  AND WA_POS取消ﾚｼｰﾄHF .売上日 = @UriDate	

		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WA_POS取消ﾚｼｰﾄHF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	IF @@error <> 0 GOTO Error_Proc


/*  A_取消ﾚｼｰﾄMF 追加 */

	SET @intError = 800

	DELETE A_取消ﾚｼｰﾄMF FROM A_取消ﾚｼｰﾄMF INNER JOIN WA_POS取消ﾚｼｰﾄMF 
		ON A_取消ﾚｼｰﾄMF.企業CD = WA_POS取消ﾚｼｰﾄMF.企業CD
	   AND A_取消ﾚｼｰﾄMF.店舗CD = WA_POS取消ﾚｼｰﾄMF.店舗CD
	   AND A_取消ﾚｼｰﾄMF.売上日 = WA_POS取消ﾚｼｰﾄMF.売上日
	WHERE WA_POS取消ﾚｼｰﾄMF.企業CD = @KigyoCd
	  AND WA_POS取消ﾚｼｰﾄMF.店舗CD = @Tenpo
	  AND WA_POS取消ﾚｼｰﾄMF.売上日 = @UriDate

	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM A_取消ﾚｼｰﾄMF
	WHERE A_取消ﾚｼｰﾄMF.企業CD = @KigyoCd
	  AND A_取消ﾚｼｰﾄMF.店舗CD = @Tenpo
	  AND A_取消ﾚｼｰﾄMF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		IF @MenuKbn = 1 OR @MenuKbn = 2
			/* サーバ優先の場合 */

			BEGIN
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
				AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
				AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
				AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate
	
			IF  @numChkData IS NULL 
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				INSERT INTO [A_取消ﾚｼｰﾄMF] ( 
				    [企業CD]
				  , [店舗CD]
				  , [売上日]
				  , [ﾚｼﾞNo]
				  , [会計日時]
				  , [ﾚｼｰﾄNo]
				  , [行番号]
				  , [ﾒﾆｭｰ取消区分]
				  , [ﾒﾆｭｰCD]
				  , [ﾒﾆｭｰ名称]
				  , [消費税区分]
				  , [数量]
				  , [金額]
				  , [ﾕｰｻﾞID]
				  , [更新日付]
				  , [消費税率区分]
				  ) 
				SELECT 
					WA_POS取消ﾚｼｰﾄMF.[企業CD]
				  , WA_POS取消ﾚｼｰﾄMF.[店舗CD]
				  , WA_POS取消ﾚｼｰﾄMF.[売上日]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾚｼﾞNo]
				  , WA_POS取消ﾚｼｰﾄMF.[会計日時]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾚｼｰﾄNo]
				  , WA_POS取消ﾚｼｰﾄMF.[行番号]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ取消区分]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				  , CASE WHEN @intMeishoFlg = 1 THEN
				    ISNULL(CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,'')
				    ELSE WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ名称] END AS ﾒﾆｭｰ名称
				  , WA_POS取消ﾚｼｰﾄMF.[消費税区分]
				  , WA_POS取消ﾚｼｰﾄMF.[数量]
				  , WA_POS取消ﾚｼｰﾄMF.[金額]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾕｰｻﾞID]
				  , WA_POS取消ﾚｼｰﾄMF.[更新日付]
				  , WA_POS取消ﾚｼｰﾄMF.[消費税率区分]
				 FROM WA_POS取消ﾚｼｰﾄMF 
				LEFT JOIN M_店舗
				 ON M_店舗.[企業CD] = WA_POS取消ﾚｼｰﾄMF.[企業CD]
				AND M_店舗.[店舗CD] = WA_POS取消ﾚｼｰﾄMF.[店舗CD]
				LEFT JOIN M_ﾒﾆｭｰ
				 ON M_ﾒﾆｭｰ.[企業CD] = WA_POS取消ﾚｼｰﾄMF.[企業CD]
				AND M_ﾒﾆｭｰ.[業態CD] = M_店舗.[業態CD]
				AND M_ﾒﾆｭｰ.[ﾒﾆｭｰCD] = WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				WHERE WA_POS取消ﾚｼｰﾄMF .企業CD = @KigyoCd
				  AND WA_POS取消ﾚｼｰﾄMF .店舗CD = @Tenpo
				  AND WA_POS取消ﾚｼｰﾄMF .売上日 = @UriDate	
			ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
				INSERT INTO [A_取消ﾚｼｰﾄMF] ( 
				    [企業CD]
				  , [店舗CD]
				  , [売上日]
				  , [ﾚｼﾞNo]
				  , [会計日時]
				  , [ﾚｼｰﾄNo]
				  , [行番号]
				  , [ﾒﾆｭｰ取消区分]
				  , [ﾒﾆｭｰCD]
				  , [ﾒﾆｭｰ名称]
				  , [消費税区分]
				  , [数量]
				  , [金額]
				  , [ﾕｰｻﾞID]
				  , [更新日付]
				  , [消費税率区分]
				  ) 
				SELECT 
					WA_POS取消ﾚｼｰﾄMF.[企業CD]
				  , WA_POS取消ﾚｼｰﾄMF.[店舗CD]
				  , WA_POS取消ﾚｼｰﾄMF.[売上日]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾚｼﾞNo]
				  , WA_POS取消ﾚｼｰﾄMF.[会計日時]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾚｼｰﾄNo]
				  , WA_POS取消ﾚｼｰﾄMF.[行番号]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ取消区分]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				  , CASE WHEN @intMeishoFlg = 1 THEN
					ISNULL(CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,'')
					ELSE WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ名称] END AS ﾒﾆｭｰ名称
				  , WA_POS取消ﾚｼｰﾄMF.[消費税区分]
				  , WA_POS取消ﾚｼｰﾄMF.[数量]
				  , WA_POS取消ﾚｼｰﾄMF.[金額]
				  , WA_POS取消ﾚｼｰﾄMF.[ﾕｰｻﾞID]
				  , WA_POS取消ﾚｼｰﾄMF.[更新日付]
				  , WA_POS取消ﾚｼｰﾄMF.[消費税率区分]
				 FROM WA_POS取消ﾚｼｰﾄMF 
				LEFT JOIN M_店舗ﾒﾆｭｰ
				 ON M_店舗ﾒﾆｭｰ.[企業CD] = WA_POS取消ﾚｼｰﾄMF.[企業CD]
				AND M_店舗ﾒﾆｭｰ.[店舗CD] = WA_POS取消ﾚｼｰﾄMF.[店舗CD]
				AND M_店舗ﾒﾆｭｰ.[ﾒﾆｭｰCD] = WA_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				WHERE WA_POS取消ﾚｼｰﾄMF .企業CD = @KigyoCd
				  AND WA_POS取消ﾚｼｰﾄMF .店舗CD = @Tenpo
				  AND WA_POS取消ﾚｼｰﾄMF .売上日 = @UriDate	
			END
		ELSE	
			/* ローカル優先の場合 */
			INSERT INTO A_取消ﾚｼｰﾄMF  
			SELECT * FROM WA_POS取消ﾚｼｰﾄMF 
			WHERE WA_POS取消ﾚｼｰﾄMF .企業CD = @KigyoCd
			  AND WA_POS取消ﾚｼｰﾄMF .店舗CD = @Tenpo
			  AND WA_POS取消ﾚｼｰﾄMF .売上日 = @UriDate	

		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WA_POS取消ﾚｼｰﾄMF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	IF @@error <> 0 GOTO Error_Proc


/*  AK_日別メニューF更新 */

--	SET @intError = 100

	DELETE AK_日別ﾒﾆｭｰF FROM AK_日別ﾒﾆｭｰF INNER JOIN WAK_POS日別ﾒﾆｭｰF 
		ON AK_日別ﾒﾆｭｰF.企業CD = WAK_POS日別ﾒﾆｭｰF.企業CD
	   AND AK_日別ﾒﾆｭｰF.店舗CD = WAK_POS日別ﾒﾆｭｰF.店舗CD
	   AND AK_日別ﾒﾆｭｰF.売上日 = WAK_POS日別ﾒﾆｭｰF.売上日
	WHERE WAK_POS日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND WAK_POS日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND WAK_POS日別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別ﾒﾆｭｰF
	WHERE AK_日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND AK_日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND AK_日別ﾒﾆｭｰF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
		/* ｻｰﾊﾞｰ優先 */
		/* エラーデータ(NEC-i連携用) */
			INSERT INTO AK_日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
			SELECT  				 企業CD,店舗CD,売上日,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,数量,0,0,売価金額,0,ﾕｰｻﾞID,更新日付 
			FROM WAK_POS日別ﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
/* chg-sta 2012/05/16 Rev 12.5.16 */
				  /*AND ﾒﾆｭｰCD = 0*/
				  AND ﾒﾆｭｰCD = '0'
/* chg-end 2012/05/16 Rev 12.5.16 */
			  

			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate

			/*ﾒﾆｭｰﾏｽﾀより設定*/
			IF  @numChkData IS NULL 
			BEGIN
				INSERT INTO AK_日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別ﾒﾆｭｰF.企業CD,
			                   	 M_店舗.業態CD,
								 WAK_POS日別ﾒﾆｭｰF.店舗CD,
								 WAK_POS日別ﾒﾆｭｰF.売上日,
			                   	 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別ﾒﾆｭｰF.数量,
								 WAK_POS日別ﾒﾆｭｰF.売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別ﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別ﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
			  					   AND WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
/* chg-sta 2012/05/16 Rev 12.5.16 */
				  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
				  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
/* chg-end 2012/05/16 Rev 12.5.16 */
					   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
--				IF @@error <> 0 GOTO Error_Proc
			END
			ELSE
			/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
			BEGIN
				INSERT INTO AK_日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別ﾒﾆｭｰF.企業CD,
								 WAK_POS日別ﾒﾆｭｰF.店舗CD,
								 M_店舗.業態CD,
								 WAK_POS日別ﾒﾆｭｰF.売上日,
			                   	 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別ﾒﾆｭｰF.数量,
								 WAK_POS日別ﾒﾆｭｰF.売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別ﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別ﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON WAK_POS日別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND WAK_POS日別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
			  					   AND WAK_POS日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
/* chg-sta 2012/05/16 Rev 12.5.16 */
				  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
				  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
/* chg-end 2012/05/16 Rev 12.5.16 */

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
--				IF @@error <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
		/* ﾛｰｶﾙ優先 */
			INSERT INTO AK_日別ﾒﾆｭｰF SELECT * FROM WAK_POS日別ﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
		END
	END
		
		
	DELETE FROM WAK_POS日別ﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

-- Add -S- Rev 13.3.21
/*  AK_日別INOUTﾒﾆｭｰF更新 */

	DELETE AK_日別INOUTﾒﾆｭｰF FROM AK_日別INOUTﾒﾆｭｰF INNER JOIN WAK_POS日別INOUTﾒﾆｭｰF 
		ON AK_日別INOUTﾒﾆｭｰF.企業CD = WAK_POS日別INOUTﾒﾆｭｰF.企業CD
	   AND AK_日別INOUTﾒﾆｭｰF.店舗CD = WAK_POS日別INOUTﾒﾆｭｰF.店舗CD
	   AND AK_日別INOUTﾒﾆｭｰF.売上日 = WAK_POS日別INOUTﾒﾆｭｰF.売上日
	WHERE WAK_POS日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
	  AND WAK_POS日別INOUTﾒﾆｭｰF.店舗CD = @Tenpo
	  AND WAK_POS日別INOUTﾒﾆｭｰF.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別INOUTﾒﾆｭｰF
	WHERE AK_日別INOUTﾒﾆｭｰF.企業CD = @KigyoCd
	  AND AK_日別INOUTﾒﾆｭｰF.店舗CD = @Tenpo
	  AND AK_日別INOUTﾒﾆｭｰF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
		/* ｻｰﾊﾞｰ優先 */
		/* エラーデータ(NEC-i連携用) */
			INSERT INTO AK_日別INOUTﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
									 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
			SELECT  				 企業CD,店舗CD,売上日,INOUT区分,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,数量,0,0,売価金額,0,ﾕｰｻﾞID,更新日付 
			FROM WAK_POS日別INOUTﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
				  AND ﾒﾆｭｰCD = '0'
			  

			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate

			/*ﾒﾆｭｰﾏｽﾀより設定*/
			IF  @numChkData IS NULL 
			BEGIN
				INSERT INTO AK_日別INOUTﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別INOUTﾒﾆｭｰF.企業CD,
			                   	 M_店舗.業態CD,
								 WAK_POS日別INOUTﾒﾆｭｰF.店舗CD,
								 WAK_POS日別INOUTﾒﾆｭｰF.売上日,
								 WAK_POS日別INOUTﾒﾆｭｰF.INOUT区分,
			                   	 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別INOUTﾒﾆｭｰF.数量,
								 WAK_POS日別INOUTﾒﾆｭｰF.売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別INOUTﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別INOUTﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別INOUTﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別INOUTﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別INOUTﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別INOUTﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
			  					   AND WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
				  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
					   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
			ELSE
			/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
			BEGIN
				INSERT INTO AK_日別INOUTﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別INOUTﾒﾆｭｰF.企業CD,
								 WAK_POS日別INOUTﾒﾆｭｰF.店舗CD,
								 M_店舗.業態CD,
								 WAK_POS日別INOUTﾒﾆｭｰF.売上日,
								 WAK_POS日別INOUTﾒﾆｭｰF.INOUT区分,
			                   	 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別INOUTﾒﾆｭｰF.数量,
								 WAK_POS日別INOUTﾒﾆｭｰF.売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別INOUTﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別INOUTﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別INOUTﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別INOUTﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別INOUTﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別INOUTﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別INOUTﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON WAK_POS日別INOUTﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND WAK_POS日別INOUTﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
			  					   AND WAK_POS日別INOUTﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
			/* エラーデータ(NEC-i連携用)対策 */
				  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
		/* ﾛｰｶﾙ優先 */
			INSERT INTO AK_日別INOUTﾒﾆｭｰF SELECT * FROM WAK_POS日別INOUTﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
		END
	END
		
		
	DELETE FROM WAK_POS日別INOUTﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
-- Add -E- Rev 13.3.21

/*  AK_日別時間別メニューF更新 */

--	SET @intError = 100

	DELETE AK_日別時間別ﾒﾆｭｰF FROM AK_日別時間別ﾒﾆｭｰF INNER JOIN WAK_POS日別時間別ﾒﾆｭｰF 
		ON AK_日別時間別ﾒﾆｭｰF.企業CD = WAK_POS日別時間別ﾒﾆｭｰF.企業CD
	   AND AK_日別時間別ﾒﾆｭｰF.店舗CD = WAK_POS日別時間別ﾒﾆｭｰF.店舗CD
	   AND AK_日別時間別ﾒﾆｭｰF.売上日 = WAK_POS日別時間別ﾒﾆｭｰF.売上日
	WHERE WAK_POS日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND WAK_POS日別時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND WAK_POS日別時間別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別時間別ﾒﾆｭｰF
	WHERE AK_日別時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND AK_日別時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND AK_日別時間別ﾒﾆｭｰF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* エラーデータ(NEC-i連携用) */
				INSERT INTO AK_日別時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,売上時,売上分,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付
				FROM WAK_POS日別時間別ﾒﾆｭｰF
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
/* chg-sta 2012/05/16 Rev 12.5.16 */
				  /*AND ﾒﾆｭｰCD = 0*/
				  AND ﾒﾆｭｰCD = '0'
/* chg-end 2012/05/16 Rev 12.5.16 */
				  
				  
		/* ｻｰﾊﾞｰ優先 */
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate

			/*ﾒﾆｭｰﾏｽﾀより設定*/
			IF  @numChkData IS NULL 
			BEGIN
				INSERT INTO AK_日別時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別時間別ﾒﾆｭｰF.企業CD,
			                   	 M_店舗.業態CD,
								 WAK_POS日別時間別ﾒﾆｭｰF.店舗CD,
								 WAK_POS日別時間別ﾒﾆｭｰF.売上日,
								 WAK_POS日別時間別ﾒﾆｭｰF.売上時,
								 WAK_POS日別時間別ﾒﾆｭｰF.売上分,
			                   	 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別時間別ﾒﾆｭｰF.O数量,
								 WAK_POS日別時間別ﾒﾆｭｰF.O売価金額,
								 WAK_POS日別時間別ﾒﾆｭｰF.S数量,
								 WAK_POS日別時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別時間別ﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別時間別ﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
			  					   AND WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
/* chg-sta 2012/05/16 Rev 12.5.16 */
					  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
/* chg-end 2012/05/16 Rev 12.5.16 */
					   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
--				IF @@error <> 0 GOTO Error_Proc
			END
			ELSE
			/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
			BEGIN
				INSERT INTO AK_日別時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別時間別ﾒﾆｭｰF.企業CD,
								 WAK_POS日別時間別ﾒﾆｭｰF.店舗CD,
								 M_店舗.業態CD,
								 WAK_POS日別時間別ﾒﾆｭｰF.売上日,
								 WAK_POS日別時間別ﾒﾆｭｰF.売上時,
								 WAK_POS日別時間別ﾒﾆｭｰF.売上分,
			                   	 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別時間別ﾒﾆｭｰF.O数量,
								 WAK_POS日別時間別ﾒﾆｭｰF.O売価金額,
								 WAK_POS日別時間別ﾒﾆｭｰF.S数量,
								 WAK_POS日別時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別時間別ﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別時間別ﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON WAK_POS日別時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND WAK_POS日別時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
			  					   AND WAK_POS日別時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
/* chg-sta 2012/05/16 Rev 12.5.16 */
					  /*AND M_MENU.ﾒﾆｭｰCD <> 0) AS MENU*/
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
/* chg-end 2012/05/16 Rev 12.5.16 */

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
--				IF @@error <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
		/* ﾛｰｶﾙ優先 */
			INSERT INTO AK_日別時間別ﾒﾆｭｰF SELECT * FROM WAK_POS日別時間別ﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
		END
	END
		
		
	DELETE FROM WAK_POS日別時間別ﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

-- Add -S- Rev 13.3.21
/*  AK_日別INOUT時間別ﾒﾆｭｰＦ更新 */

	DELETE AK_日別INOUT時間別ﾒﾆｭｰF FROM AK_日別INOUT時間別ﾒﾆｭｰF INNER JOIN WAK_POS日別INOUT時間別ﾒﾆｭｰF 
		ON AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD
	   AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD
	   AND AK_日別INOUT時間別ﾒﾆｭｰF.売上日 = WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上日
	WHERE WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別INOUT時間別ﾒﾆｭｰF
	WHERE AK_日別INOUT時間別ﾒﾆｭｰF.企業CD = @KigyoCd
	  AND AK_日別INOUT時間別ﾒﾆｭｰF.店舗CD = @Tenpo
	  AND AK_日別INOUT時間別ﾒﾆｭｰF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* エラーデータ(NEC-i連携用) */
				INSERT INTO AK_日別INOUT時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,0,0,ﾒﾆｭｰCD,'','',ﾒﾆｭｰ名称,売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付
				FROM WAK_POS日別INOUT時間別ﾒﾆｭｰF
				WHERE 企業CD = @KigyoCd
				  AND 店舗CD = @Tenpo
				  AND 売上日 = @UriDate
				  AND ﾒﾆｭｰCD = '0'
				  
				  
		/* ｻｰﾊﾞｰ優先 */
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
			  AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
			  AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
			  AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate

			/*ﾒﾆｭｰﾏｽﾀより設定*/
			IF  @numChkData IS NULL 
			BEGIN
				INSERT INTO AK_日別INOUT時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD,
			                   	 M_店舗.業態CD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上日,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上時,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上分,
			                   	 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.O数量,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.O売価金額,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.S数量,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別INOUT時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別INOUT時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_ﾒﾆｭｰ
								    ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
								   AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
			  					   AND WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
			           AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
					   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
			ELSE
			/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
			BEGIN
				INSERT INTO AK_日別INOUT時間別ﾒﾆｭｰF (企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
										 売価,原価,O数量,O売価金額,O原価金額,S数量,S売価金額,S原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT  				 企業CD,店舗CD,売上日,INOUT区分,売上時,売上分,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
									     売価,原価,O数量,O売価金額,原価*O数量,S数量,S売価金額,原価*S数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,INOUT区分,M_MENU.ﾒﾆｭｰCD, 
			               	CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							売上時,売上分,O数量,O売価金額,S数量,S売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
		           	 FROM 
			           	(SELECT 
			                  	 WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD,
								 M_店舗.業態CD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上日,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.INOUT区分,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上時,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売上分,
			                   	 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.O数量,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.O売価金額,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.S数量,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.S売価金額,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
			                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
								 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
			                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.売価 AS WAK_売価,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.原価 AS WAK_原価,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
								 WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾕｰｻﾞID,
							     WAK_POS日別INOUT時間別ﾒﾆｭｰF.更新日付
								 FROM M_店舗 LEFT JOIN WAK_POS日別INOUT時間別ﾒﾆｭｰF 
							        ON M_店舗.企業CD = WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD
								   AND M_店舗.店舗CD = WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD
								 LEFT JOIN M_店舗ﾒﾆｭｰ
								    ON WAK_POS日別INOUT時間別ﾒﾆｭｰF.企業CD = M_店舗ﾒﾆｭｰ.企業CD
								   AND WAK_POS日別INOUT時間別ﾒﾆｭｰF.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
			  					   AND WAK_POS日別INOUT時間別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
			         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
			            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
			           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
			           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
			         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
			            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
			           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
			           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
			         WHERE M_MENU.企業CD = @KigyoCd  
			           AND M_MENU.店舗CD = @Tenpo
					   AND M_MENU.売上日 = @UriDate
					  AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
		/* ﾛｰｶﾙ優先 */
			INSERT INTO AK_日別INOUT時間別ﾒﾆｭｰF SELECT * FROM WAK_POS日別INOUT時間別ﾒﾆｭｰF 
			WHERE 企業CD = @KigyoCd
			  AND 店舗CD = @Tenpo
			  AND 売上日 = @UriDate
		END
	END
		
		
	DELETE FROM WAK_POS日別INOUT時間別ﾒﾆｭｰF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
-- Add -E- Rev 13.3.21

/* AK_日別ﾒﾆｭｰﾌﾘｰ集計F 更新 */

	/* 既存データ削除 */
	DELETE AK_日別ﾒﾆｭｰﾌﾘｰ集計F FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F INNER JOIN WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
		ON AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
		AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
		AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
	WHERE WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
		AND WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @Tenpo
		AND WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @UriDate
		
	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	/* データ削除確認 */
	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F
	WHERE AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = @KigyoCd
		AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = @Tenpo
		AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 = @UriDate
		
	IF  @numChkData IS NULL 
	BEGIN
		/* ﾒﾆｭｰ設定区分ﾁｪｯｸ */
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* ｻｰﾊﾞｰ優先 */
			/* エラーデータ(NEC-i連携用) */
			INSERT INTO AK_日別ﾒﾆｭｰﾌﾘｰ集計F
				       (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
					    ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
						ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
						ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
						数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付)
			SELECT 企業CD,店舗CD,売上日,0,0,ﾒﾆｭｰCD,
				   ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
			       '','',ﾒﾆｭｰ名称,
				   ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
				   数量,0,0,売価金額,0,ﾕｰｻﾞID,更新日付 
			FROM WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
			WHERE 企業CD = @KigyoCd
				AND 店舗CD = @Tenpo
				AND 売上日 = @UriDate
				AND ﾒﾆｭｰCD = '0'

			/* 店舗ﾒﾆｭｰを登録している店舗か？ */
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
				AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
				AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
				AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate
	
			IF  @numChkData IS NULL 
			BEGIN
				/* ﾒﾆｭｰﾏｽﾀより設定 */
				INSERT INTO AK_日別ﾒﾆｭｰﾌﾘｰ集計F
						   (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
						    ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
					   ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
				       RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
					   ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
					   数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
				            CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	FROM 
				        (SELECT WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
				                M_店舗.業態CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日,
				                WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.数量,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額,
								CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.売価 ELSE M_ﾒﾆｭｰ.新売価 END AS BAIKA,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.原価 ELSE M_ﾒﾆｭｰ.新原価 END AS GENKA,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価 AS WAK_売価,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.原価 AS WAK_原価,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
				                WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付
						FROM M_店舗 LEFT JOIN WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
						ON M_店舗.企業CD = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
						AND M_店舗.店舗CD = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
						LEFT JOIN M_ﾒﾆｭｰ
						ON M_店舗.企業CD = M_ﾒﾆｭｰ.企業CD
						AND M_店舗.業態CD = M_ﾒﾆｭｰ.業態CD
				  		AND WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				LEFT JOIN M_ﾒﾆｭｰ部門 
				ON M_MENU.企業CD = M_ﾒﾆｭｰ部門.企業CD  
				AND M_MENU.業態CD = M_ﾒﾆｭｰ部門.業態CD  
				AND M_MENU.BUMON_CD = M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				ON M_ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				AND M_ﾒﾆｭｰ部門.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				WHERE M_MENU.企業CD = @KigyoCd  
				AND M_MENU.店舗CD = @Tenpo
				AND M_MENU.売上日 = @UriDate
				AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU						   

				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
			ELSE
			BEGIN
				/* 店舗ﾒﾆｭｰﾏｽﾀより設定 */
				INSERT INTO AK_日別ﾒﾆｭｰﾌﾘｰ集計F
						   (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
						    ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
							ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
							ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
				SELECT 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,
					   ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD,
					   RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
					   ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
					   数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
				FROM 
					(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
				            CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END ELSE WAK_ﾒﾆｭｰ部門CD END AS ﾒﾆｭｰ部門CD,
							CASE WHEN @intMeishoFlg = 1 THEN CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END ELSE WAK_ﾒﾆｭｰ名称 END AS ﾒﾆｭｰ名称,
							CASE WHEN @intBaikaFlg = 1 THEN CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END ELSE WAK_売価 END AS 売価,
							CASE WHEN @intGenkaFlg = 1 THEN CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END ELSE WAK_原価 END AS 原価, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END ELSE WAK_ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
							CASE WHEN @intTaikeiFlg = 1 THEN CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END ELSE WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
							ﾌﾘｰ1集計CD, ﾌﾘｰ2集計CD, ﾌﾘｰ3集計CD, ﾌﾘｰ1集計名称, ﾌﾘｰ2集計名称, ﾌﾘｰ3集計名称,
							数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
			           	FROM 
				        (SELECT WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD,
								M_店舗.業態CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売上日,
				                WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.数量,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価金額,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.売価 ELSE M_店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
				                CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.原価 ELSE M_店舗ﾒﾆｭｰ.新原価 END AS GENKA,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門CD AS WAK_ﾒﾆｭｰ部門CD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ名称 AS WAK_ﾒﾆｭｰ名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.売価 AS WAK_売価,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.原価 AS WAK_原価,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰ部門名称 AS WAK_ﾒﾆｭｰ部門名称,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 AS WAK_ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
				                WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾕｰｻﾞID,
								WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.更新日付
						FROM M_店舗 LEFT JOIN WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
						ON M_店舗.企業CD = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD
						AND M_店舗.店舗CD = WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD
						LEFT JOIN M_店舗ﾒﾆｭｰ
						ON WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD = M_店舗ﾒﾆｭｰ.企業CD
						AND WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD
				  		AND WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
				LEFT JOIN M_店舗ﾒﾆｭｰ部門 
				ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
				AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
				AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
				LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
				ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
				AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
				AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
				WHERE M_MENU.企業CD = @KigyoCd  
				AND M_MENU.店舗CD = @Tenpo
				AND M_MENU.売上日 = @UriDate
				AND M_MENU.ﾒﾆｭｰCD <> '0') AS MENU
					      
				SET @intError=@@error
				IF @intError <> 0 GOTO Error_Proc
			END
		END
		ELSE
		BEGIN
			/* ﾛｰｶﾙ優先 */
			INSERT INTO AK_日別ﾒﾆｭｰﾌﾘｰ集計F SELECT * FROM WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F 
			WHERE 企業CD = @KigyoCd
				AND 店舗CD = @Tenpo
				AND 売上日 = @UriDate
		END
	END

	/* ワークデータの削除 */
	DELETE FROM WAK_POS日別ﾒﾆｭｰﾌﾘｰ集計F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

/*  AK_日別時間F更新 */

--	SET @intError = 200

	DELETE AK_日別時間売上F FROM AK_日別時間売上F INNER JOIN WAK_POS日別時間売上F 
		ON AK_日別時間売上F.企業CD = WAK_POS日別時間売上F.企業CD
	   AND AK_日別時間売上F.店舗CD = WAK_POS日別時間売上F.店舗CD
	   AND AK_日別時間売上F.売上日 = WAK_POS日別時間売上F.売上日
	 WHERE WAK_POS日別時間売上F.企業CD = @KigyoCd
	   AND WAK_POS日別時間売上F.店舗CD = @Tenpo
	   AND WAK_POS日別時間売上F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別時間売上F
	WHERE AK_日別時間売上F.企業CD = @KigyoCd
	  AND AK_日別時間売上F.店舗CD = @Tenpo
  	  AND AK_日別時間売上F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別時間売上F (
			企業CD,店舗CD,売上日,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付)
		SELECT 
			企業CD,店舗CD,売上日,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付
		FROM WAK_POS日別時間売上F
		WHERE WAK_POS日別時間売上F.企業CD = @KigyoCd
		  AND WAK_POS日別時間売上F.店舗CD = @Tenpo
		  AND WAK_POS日別時間売上F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別時間売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

-- Add -S- Rev 13.3.21
/*  AK_日別INOUT時間売上F更新 */

	DELETE AK_日別時間売上F FROM AK_日別INOUT時間売上F INNER JOIN WAK_POS日別INOUT時間売上F 
		ON AK_日別INOUT時間売上F.企業CD = WAK_POS日別INOUT時間売上F.企業CD
	   AND AK_日別INOUT時間売上F.店舗CD = WAK_POS日別INOUT時間売上F.店舗CD
	   AND AK_日別INOUT時間売上F.売上日 = WAK_POS日別INOUT時間売上F.売上日
	 WHERE WAK_POS日別INOUT時間売上F.企業CD = @KigyoCd
	   AND WAK_POS日別INOUT時間売上F.店舗CD = @Tenpo
	   AND WAK_POS日別INOUT時間売上F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別INOUT時間売上F
	WHERE AK_日別INOUT時間売上F.企業CD = @KigyoCd
	  AND AK_日別INOUT時間売上F.店舗CD = @Tenpo
  	  AND AK_日別INOUT時間売上F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別INOUT時間売上F (
			企業CD,店舗CD,売上日,INOUT区分,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付)
		SELECT 
			企業CD,店舗CD,売上日,INOUT区分,時間,分,O組数,O客数,O金額,S組数,S客数,S金額,ﾕｰｻﾞID,更新日付
		FROM WAK_POS日別INOUT時間売上F
		WHERE WAK_POS日別INOUT時間売上F.企業CD = @KigyoCd
		  AND WAK_POS日別INOUT時間売上F.店舗CD = @Tenpo
		  AND WAK_POS日別INOUT時間売上F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別INOUT時間売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc
-- Add -E- Rev 13.3.21

/*  AK_日別売上F更新 */

--	SET @intError = 300

	DELETE AK_日別売上F FROM AK_日別売上F INNER JOIN WAK_POS日別売上F 
		ON AK_日別売上F.企業CD = WAK_POS日別売上F.企業CD
	   AND AK_日別売上F.店舗CD = WAK_POS日別売上F.店舗CD
	   AND AK_日別売上F.売上日 = WAK_POS日別売上F.売上日
	WHERE WAK_POS日別売上F.企業CD = @KigyoCd
	  AND WAK_POS日別売上F.店舗CD = @Tenpo
	  AND WAK_POS日別売上F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別売上F
	WHERE AK_日別売上F.企業CD = @KigyoCd
	  AND AK_日別売上F.店舗CD = @Tenpo
	  AND AK_日別売上F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別売上F 
		SELECT * FROM WAK_POS日別売上F
		WHERE WAK_POS日別売上F.企業CD = @KigyoCd
		  AND WAK_POS日別売上F.店舗CD = @Tenpo
		  AND WAK_POS日別売上F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc


-- ▼▼ Rev 13.2.12 ▼▼
/*  AK_日別売上F2更新 */

	DELETE AK_日別売上F2 FROM AK_日別売上F2 INNER JOIN WAK_POS日別売上F2 
		ON AK_日別売上F2.企業CD = WAK_POS日別売上F2.企業CD
	   AND AK_日別売上F2.店舗CD = WAK_POS日別売上F2.店舗CD
	   AND AK_日別売上F2.売上日 = WAK_POS日別売上F2.売上日
	WHERE WAK_POS日別売上F2.企業CD = @KigyoCd
	  AND WAK_POS日別売上F2.店舗CD = @Tenpo
	  AND WAK_POS日別売上F2.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別売上F2
	WHERE AK_日別売上F2.企業CD = @KigyoCd
	  AND AK_日別売上F2.店舗CD = @Tenpo
	  AND AK_日別売上F2.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別売上F2 
		SELECT * FROM WAK_POS日別売上F2
		WHERE WAK_POS日別売上F2.企業CD = @KigyoCd
		  AND WAK_POS日別売上F2.店舗CD = @Tenpo
		  AND WAK_POS日別売上F2.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別売上F2 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

-- ▲▲ Rev 13.2.12 ▲▲

/*  AK_日別チケット売上F更新 */

--	SET @intError = 400

	DELETE AK_日別ﾁｹｯﾄ売上F FROM AK_日別ﾁｹｯﾄ売上F INNER JOIN WAK_POS日別ﾁｹｯﾄ売上F 
		ON AK_日別ﾁｹｯﾄ売上F.企業CD = WAK_POS日別ﾁｹｯﾄ売上F.企業CD
	   AND AK_日別ﾁｹｯﾄ売上F.店舗CD = WAK_POS日別ﾁｹｯﾄ売上F.店舗CD
	   AND AK_日別ﾁｹｯﾄ売上F.売上日 = WAK_POS日別ﾁｹｯﾄ売上F.売上日
	WHERE WAK_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
	  AND WAK_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
	  AND WAK_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別ﾁｹｯﾄ売上F
	WHERE AK_日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
	  AND AK_日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
	  AND AK_日別ﾁｹｯﾄ売上F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		IF @MenuKbn = 1 OR @MenuKbn = 2
		BEGIN
			/* サーバ優先の場合 */
			INSERT INTO AK_日別ﾁｹｯﾄ売上F(
				企業CD, 店舗CD, 売上日, ﾁｹｯﾄCD, ﾁｹｯﾄ名称, 件数, 金額, ﾕｰｻﾞID, 更新日付)
				SELECT WAK_POS日別ﾁｹｯﾄ売上F.企業CD, WAK_POS日別ﾁｹｯﾄ売上F.店舗CD
					, WAK_POS日別ﾁｹｯﾄ売上F.売上日, WAK_POS日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD
					, CASE WHEN M_売上ﾁｹｯﾄ.名称 IS NULL THEN '' ELSE M_売上ﾁｹｯﾄ.名称 END
					, WAK_POS日別ﾁｹｯﾄ売上F.件数, WAK_POS日別ﾁｹｯﾄ売上F.金額
					, WAK_POS日別ﾁｹｯﾄ売上F.ﾕｰｻﾞID, WAK_POS日別ﾁｹｯﾄ売上F.更新日付
				FROM WAK_POS日別ﾁｹｯﾄ売上F LEFT JOIN M_売上ﾁｹｯﾄ ON
					WAK_POS日別ﾁｹｯﾄ売上F.企業CD = M_売上ﾁｹｯﾄ.企業CD
					AND WAK_POS日別ﾁｹｯﾄ売上F.ﾁｹｯﾄCD = M_売上ﾁｹｯﾄ.ﾁｹｯﾄCD
				WHERE WAK_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
					AND WAK_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
					AND WAK_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate
		END
		ELSE
		BEGIN
			/* ローカル優先の場合 */
			INSERT INTO AK_日別ﾁｹｯﾄ売上F 
				SELECT * FROM WAK_POS日別ﾁｹｯﾄ売上F
				WHERE WAK_POS日別ﾁｹｯﾄ売上F.企業CD = @KigyoCd
				  AND WAK_POS日別ﾁｹｯﾄ売上F.店舗CD = @Tenpo
				  AND WAK_POS日別ﾁｹｯﾄ売上F.売上日 = @UriDate	
		END

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別ﾁｹｯﾄ売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/*  AK_日別支払明細F更新 */

--	SET @intError = 500

	DELETE AK_日別売上支払明細F FROM AK_日別売上支払明細F INNER JOIN WAK_POS日別売上支払明細F 
		ON AK_日別売上支払明細F.企業CD = WAK_POS日別売上支払明細F.企業CD
	   AND AK_日別売上支払明細F.店舗CD = WAK_POS日別売上支払明細F.店舗CD
	   AND AK_日別売上支払明細F.売上日 = WAK_POS日別売上支払明細F.売上日
	WHERE WAK_POS日別売上支払明細F.企業CD = @KigyoCd
	  AND WAK_POS日別売上支払明細F.店舗CD = @Tenpo
	  AND WAK_POS日別売上支払明細F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別売上支払明細F
	WHERE AK_日別売上支払明細F.企業CD = @KigyoCd
	  AND AK_日別売上支払明細F.店舗CD = @Tenpo
	  AND AK_日別売上支払明細F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別売上支払明細F  
		SELECT * FROM WAK_POS日別売上支払明細F 
		WHERE WAK_POS日別売上支払明細F.企業CD = @KigyoCd
		  AND WAK_POS日別売上支払明細F.店舗CD = @Tenpo
		  AND WAK_POS日別売上支払明細F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別売上支払明細F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/* add-sta 2008/10/30 */
/* AK_日別売上支払明細F2 */
--	SET @intError = 500

	DELETE AK_日別売上支払明細F2 FROM AK_日別売上支払明細F2 INNER JOIN WAK_POS日別売上支払明細F2 
		ON AK_日別売上支払明細F2.企業CD = WAK_POS日別売上支払明細F2.企業CD
	   AND AK_日別売上支払明細F2.店舗CD = WAK_POS日別売上支払明細F2.店舗CD
	   AND AK_日別売上支払明細F2.売上日 = WAK_POS日別売上支払明細F2.売上日
	WHERE WAK_POS日別売上支払明細F2.企業CD = @KigyoCd
	  AND WAK_POS日別売上支払明細F2.店舗CD = @Tenpo
	  AND WAK_POS日別売上支払明細F2.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別売上支払明細F2
	WHERE AK_日別売上支払明細F2.企業CD = @KigyoCd
	  AND AK_日別売上支払明細F2.店舗CD = @Tenpo
	  AND AK_日別売上支払明細F2.売上日 = @UriDate
	
	IF  @numChkData IS NULL
	BEGIN
		INSERT INTO AK_日別売上支払明細F2
		SELECT * FROM WAK_POS日別売上支払明細F2
		WHERE WAK_POS日別売上支払明細F2.企業CD = @KigyoCd
		  AND WAK_POS日別売上支払明細F2.店舗CD = @Tenpo
		  AND WAK_POS日別売上支払明細F2.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別売上支払明細F2
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc
/* add-end 2008/10/30 */

/*  AK_日別値引明細F更新 */

--	SET @intError = 500

	DELETE AK_日別値引明細F FROM AK_日別値引明細F INNER JOIN WAK_POS日別値引明細F 
		ON AK_日別値引明細F.企業CD = WAK_POS日別値引明細F.企業CD
	   AND AK_日別値引明細F.店舗CD = WAK_POS日別値引明細F.店舗CD
	   AND AK_日別値引明細F.売上日 = WAK_POS日別値引明細F.売上日
	WHERE WAK_POS日別値引明細F.企業CD = @KigyoCd
	  AND WAK_POS日別値引明細F.店舗CD = @Tenpo
	  AND WAK_POS日別値引明細F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別値引明細F
	WHERE AK_日別値引明細F.企業CD = @KigyoCd
	  AND AK_日別値引明細F.店舗CD = @Tenpo
	  AND AK_日別値引明細F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別値引明細F  
		SELECT * FROM WAK_POS日別値引明細F 
		WHERE WAK_POS日別値引明細F.企業CD = @KigyoCd
		  AND WAK_POS日別値引明細F.店舗CD = @Tenpo
		  AND WAK_POS日別値引明細F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別値引明細F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/* add-sta 2008/10/30 */
/* AK_日別値引明細F2 */
--	SET @intError = 500

	DELETE AK_日別値引明細F2 FROM AK_日別値引明細F2 INNER JOIN WAK_POS日別値引明細F2 
		ON AK_日別値引明細F2.企業CD = WAK_POS日別値引明細F2.企業CD
	   AND AK_日別値引明細F2.店舗CD = WAK_POS日別値引明細F2.店舗CD
	   AND AK_日別値引明細F2.売上日 = WAK_POS日別値引明細F2.売上日
	WHERE WAK_POS日別値引明細F2.企業CD = @KigyoCd
	  AND WAK_POS日別値引明細F2.店舗CD = @Tenpo
	  AND WAK_POS日別値引明細F2.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別値引明細F2
	WHERE AK_日別値引明細F2.企業CD = @KigyoCd
	  AND AK_日別値引明細F2.店舗CD = @Tenpo
	  AND AK_日別値引明細F2.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別値引明細F2  
		SELECT * FROM WAK_POS日別値引明細F2 
		WHERE WAK_POS日別値引明細F2.企業CD = @KigyoCd
		  AND WAK_POS日別値引明細F2.店舗CD = @Tenpo
		  AND WAK_POS日別値引明細F2.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別値引明細F2
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc
/* add-end 2008/10/30 */

/*  AK_日別客層F更新 追加 */

--	SET @intError = 600

	DELETE AK_日別客層F FROM AK_日別客層F INNER JOIN WAK_POS日別客層F 
		ON AK_日別客層F.企業CD = WAK_POS日別客層F.企業CD
	   AND AK_日別客層F.店舗CD = WAK_POS日別客層F.店舗CD
	   AND AK_日別客層F.売上日 = WAK_POS日別客層F.売上日
	WHERE WAK_POS日別客層F.企業CD = @KigyoCd
	  AND WAK_POS日別客層F.店舗CD = @Tenpo
	  AND WAK_POS日別客層F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別客層F
	WHERE AK_日別客層F.企業CD = @KigyoCd
	  AND AK_日別客層F.店舗CD = @Tenpo
	  AND AK_日別客層F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別客層F  
		SELECT * FROM WAK_POS日別客層F 
		WHERE WAK_POS日別客層F.企業CD = @KigyoCd
		  AND WAK_POS日別客層F.店舗CD = @Tenpo
		  AND WAK_POS日別客層F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別客層F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/*  AK_日別時間別客層F更新 追加 */

--	SET @intError = 700

	DELETE AK_日別時間別客層F FROM AK_日別時間別客層F INNER JOIN WAK_POS日別時間別客層F 
		ON AK_日別時間別客層F.企業CD = WAK_POS日別時間別客層F.企業CD
	   AND AK_日別時間別客層F.店舗CD = WAK_POS日別時間別客層F.店舗CD
	   AND AK_日別時間別客層F.売上日 = WAK_POS日別時間別客層F.売上日
	WHERE WAK_POS日別時間別客層F.企業CD = @KigyoCd
	  AND WAK_POS日別時間別客層F.店舗CD = @Tenpo
	  AND WAK_POS日別時間別客層F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別時間別客層F
	WHERE AK_日別時間別客層F.企業CD = @KigyoCd
	  AND AK_日別時間別客層F.店舗CD = @Tenpo
	  AND AK_日別時間別客層F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別時間別客層F  
		SELECT * FROM WAK_POS日別時間別客層F 
		WHERE WAK_POS日別時間別客層F.企業CD = @KigyoCd
		  AND WAK_POS日別時間別客層F.店舗CD = @Tenpo
		  AND WAK_POS日別時間別客層F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別時間別客層F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc


/*  AK_日別時間別客層2017F更新 追加 */

--	SET @intError = 700

	DELETE AK_日別時間別客層2017F FROM AK_日別時間別客層2017F INNER JOIN WAK_POS日別時間別客層2017F 
		ON AK_日別時間別客層2017F.企業CD = WAK_POS日別時間別客層2017F.企業CD
	   AND AK_日別時間別客層2017F.店舗CD = WAK_POS日別時間別客層2017F.店舗CD
	   AND AK_日別時間別客層2017F.売上日 = WAK_POS日別時間別客層2017F.売上日
	WHERE WAK_POS日別時間別客層2017F.企業CD = @KigyoCd
	  AND WAK_POS日別時間別客層2017F.店舗CD = @Tenpo
	  AND WAK_POS日別時間別客層2017F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別時間別客層2017F
	WHERE AK_日別時間別客層2017F.企業CD = @KigyoCd
	  AND AK_日別時間別客層2017F.店舗CD = @Tenpo
	  AND AK_日別時間別客層2017F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別時間別客層2017F  
		SELECT * FROM WAK_POS日別時間別客層2017F 
		WHERE WAK_POS日別時間別客層2017F.企業CD = @KigyoCd
		  AND WAK_POS日別時間別客層2017F.店舗CD = @Tenpo
		  AND WAK_POS日別時間別客層2017F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別時間別客層2017F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc


/*  AK_日別AG売上F更新 追加 */

--	SET @intError = 800

	DELETE AK_日別AG売上F FROM AK_日別AG売上F INNER JOIN WAK_POS日別AG売上F 
		ON AK_日別AG売上F.企業CD = WAK_POS日別AG売上F.企業CD
	   AND AK_日別AG売上F.店舗CD = WAK_POS日別AG売上F.店舗CD
	   AND AK_日別AG売上F.売上日 = WAK_POS日別AG売上F.売上日
	WHERE WAK_POS日別AG売上F.企業CD = @KigyoCd
	  AND WAK_POS日別AG売上F.店舗CD = @Tenpo
	  AND WAK_POS日別AG売上F.売上日 = @UriDate

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_日別AG売上F
	WHERE AK_日別AG売上F.企業CD = @KigyoCd
	  AND AK_日別AG売上F.店舗CD = @Tenpo
	  AND AK_日別AG売上F.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_日別AG売上F  
		SELECT * FROM WAK_POS日別AG売上F 
		WHERE WAK_POS日別AG売上F.企業CD = @KigyoCd
		  AND WAK_POS日別AG売上F.店舗CD = @Tenpo
		  AND WAK_POS日別AG売上F.売上日 = @UriDate	

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc
--		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS日別AG売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
--	IF @@error <> 0 GOTO Error_Proc

/* add-sta 2008/10/30 */
/* AK_エラー日別メニューF */
	delete AK_ｴﾗｰ日別ﾒﾆｭｰF from AK_ｴﾗｰ日別ﾒﾆｭｰF inner join WAK_POSｴﾗｰ日別ﾒﾆｭｰF
		on AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD
	   and AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD
	   and AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売上日
	where WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売上日 = @UriDate

	SET @intError = @@error
	IF @intError <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	select @numChkData = 企業CD from AK_ｴﾗｰ日別ﾒﾆｭｰF
	where AK_ｴﾗｰ日別ﾒﾆｭｰF.企業CD = @KigyoCd
	  and AK_ｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @Tenpo
	  and AK_ｴﾗｰ日別ﾒﾆｭｰF.売上日 = @UriDate

	IF @numChkData IS NULL
	BEGIN
/*		insert into AK_ｴﾗｰ日別ﾒﾆｭｰF (
			企業CD, 店舗CD, 売上日
			, ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, ﾒﾆｭｰ部門CD, ﾒﾆｭｰCD
			, ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, ﾒﾆｭｰ部門名称, ﾒﾆｭｰ名称
			, 数量, 売価, 原価
			, 売価金額, 原価金額
			, 確認ﾌﾗｸﾞ, ﾕｰｻﾞID, 更新日付
		)
		select
			WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売上日
			, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD
			, '', '', IsNull(M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称,'')
			, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.数量, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売価, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.原価
			, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売価金額, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.原価金額
			, 0, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾕｰｻﾞID, WAK_POSｴﾗｰ日別ﾒﾆｭｰF.更新日付
		from WAK_POSｴﾗｰ日別ﾒﾆｭｰF left join M_ｴﾗｰ店舗ﾒﾆｭｰ
		   on WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.企業CD
		  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.店舗CD
		  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
		  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
		where WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = @KigyoCd
		  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = @Tenpo
		  and WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売上日 = @UriDate
*/
	
		INSERT INTO AK_ｴﾗｰ日別ﾒﾆｭｰF (企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,ﾒﾆｭｰ部門名称,ﾒﾆｭｰ名称,
								 数量,売価,原価,売価金額,原価金額,ﾕｰｻﾞID,更新日付) 
		SELECT  				 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,RTrim(ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称),RTrim(ﾒﾆｭｰ部門名称),RTrim(ﾒﾆｭｰ名称),
							     数量,売価,原価,売価金額,原価*数量,ﾕｰｻﾞID,更新日付 
		FROM 
			(SELECT M_MENU.企業CD,M_MENU.店舗CD,M_MENU.売上日,M_MENU.ﾒﾆｭｰCD, 
	               	CASE WHEN M_MENU.BUMON_CD IS NULL THEN 0 ELSE M_MENU.BUMON_CD END AS ﾒﾆｭｰ部門CD,
					CASE WHEN M_MENU.MENU_NM IS NULL THEN '' ELSE M_MENU.MENU_NM END AS ﾒﾆｭｰ名称,
					CASE WHEN M_MENU.BAIKA IS NULL THEN 0 ELSE M_MENU.BAIKA END AS 売価,
					CASE WHEN M_MENU.GENKA IS NULL THEN 0 ELSE M_MENU.GENKA END AS 原価, 
					CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 IS NULL THEN '' ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称 END AS ﾒﾆｭｰ部門名称, 
					CASE WHEN M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD IS NULL THEN 0 ELSE M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟCD, 
					CASE WHEN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 IS NULL THEN '' ELSE M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称 END AS ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称, 
					数量,売価金額,M_MENU.ﾕｰｻﾞID,M_MENU.更新日付 
           	 FROM 
	           	(SELECT 
	                  	 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD,
						 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD,
						 M_店舗.業態CD,
						 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売上日,
	                   	 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
						 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.数量,
						 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.売価金額,
	                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD END AS BUMON_CD,
	                   	 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END AS MENU_NM,
						 CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.売価 ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新売価 END AS BAIKA,
	                     CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN 0 WHEN 新予約日 > 売上日 THEN M_ｴﾗｰ店舗ﾒﾆｭｰ.原価 ELSE M_ｴﾗｰ店舗ﾒﾆｭｰ.新原価 END AS GENKA,
	                   	 WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾕｰｻﾞID,
					     WAK_POSｴﾗｰ日別ﾒﾆｭｰF.更新日付
						 FROM M_店舗 LEFT JOIN WAK_POSｴﾗｰ日別ﾒﾆｭｰF 
					        ON M_店舗.企業CD = WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD
						   AND M_店舗.店舗CD = WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD
						 LEFT JOIN M_ｴﾗｰ店舗ﾒﾆｭｰ
						    ON WAK_POSｴﾗｰ日別ﾒﾆｭｰF.企業CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.企業CD
						   AND WAK_POSｴﾗｰ日別ﾒﾆｭｰF.店舗CD = M_ｴﾗｰ店舗ﾒﾆｭｰ.店舗CD
	  					   AND WAK_POSｴﾗｰ日別ﾒﾆｭｰF.ﾒﾆｭｰCD = M_ｴﾗｰ店舗ﾒﾆｭｰ.ﾒﾆｭｰCD) AS M_MENU 
	         LEFT JOIN M_店舗ﾒﾆｭｰ部門 
	            ON M_MENU.企業CD = M_店舗ﾒﾆｭｰ部門.企業CD  
	           AND M_MENU.店舗CD = M_店舗ﾒﾆｭｰ部門.店舗CD  
	           AND M_MENU.BUMON_CD = M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD 
	         LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ 
	            ON M_店舗ﾒﾆｭｰ部門.企業CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD  
	           AND M_MENU.業態CD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD  
	           AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
	         WHERE M_MENU.企業CD = @KigyoCd  
	           AND M_MENU.店舗CD = @Tenpo
			   AND M_MENU.売上日 = @UriDate) AS MENU

		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

	END

	delete from WAK_POSｴﾗｰ日別ﾒﾆｭｰF
	where 企業CD = @KigyoCd
	  and 店舗CD = @Tenpo
	  and 売上日 = @UriDate

	SET @intError = @@error
	IF @intError <> 0 GOTO Error_Proc
/* add-end 2008/10/30 */

/* add-sta 2012/02/14 */
/* AK_日別クレジット売上F */
	SET @numChkData = NULL
	/* ASPIT上で更新されている場合にはPOSからのデータを処理しない */
	SELECT @numChkData=COUNT(*) FROM AK_日別ｸﾚｼﾞｯﾄ売上F
	WHERE AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
	AND AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
	AND AK_日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
	AND AK_日別ｸﾚｼﾞｯﾄ売上F.ﾕｰｻﾞID not in (
		SELECT ﾕｰｻﾞID FROM WAK_POS日別ｸﾚｼﾞｯﾄ売上F
		WHERE WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
		AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
		AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
	)

	IF @numChkData = 0
	BEGIN
		DELETE AK_日別ｸﾚｼﾞｯﾄ売上F FROM AK_日別ｸﾚｼﾞｯﾄ売上F INNER JOIN WAK_POS日別ｸﾚｼﾞｯﾄ売上F 
			ON AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD
		   AND AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD
		   AND AK_日別ｸﾚｼﾞｯﾄ売上F.売上日 = WAK_POS日別ｸﾚｼﾞｯﾄ売上F.売上日
		WHERE WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
		  AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
		  AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate

		SET @intError=@@error
		IF @intError <> 0 GOTO Error_Proc

		SET @numChkData = NULL
		SELECT @numChkData=企業CD FROM AK_日別ｸﾚｼﾞｯﾄ売上F
		WHERE AK_日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
		  AND AK_日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
		  AND AK_日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
	
		IF  @numChkData IS NULL 
		BEGIN
			IF @MenuKbn = 1 OR @MenuKbn = 2
			BEGIN
				/* サーバ優先の場合 */
				INSERT INTO AK_日別ｸﾚｼﾞｯﾄ売上F(
					企業CD, 店舗CD, 売上日, ｸﾚｼﾞｯﾄ会社CD, ｸﾚｼﾞｯﾄ会社名称, 件数, 金額, ｷｬﾝｾﾙ件数, ｷｬﾝｾﾙ金額, ﾕｰｻﾞID, 更新日付)
					SELECT WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD
						, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.売上日, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD
						, CASE WHEN M_ｸﾚｼﾞｯﾄ会社.ｸﾚｼﾞｯﾄ会社名称 IS NULL THEN '' ELSE M_ｸﾚｼﾞｯﾄ会社.ｸﾚｼﾞｯﾄ会社名称 END
						, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.件数, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.金額
						, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ件数, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.ｷｬﾝｾﾙ金額
						, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.ﾕｰｻﾞID, WAK_POS日別ｸﾚｼﾞｯﾄ売上F.更新日付
					FROM WAK_POS日別ｸﾚｼﾞｯﾄ売上F LEFT JOIN M_ｸﾚｼﾞｯﾄ会社 ON
						WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = M_ｸﾚｼﾞｯﾄ会社.企業CD
						AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = M_ｸﾚｼﾞｯﾄ会社.店舗CD
						AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.ｸﾚｼﾞｯﾄ会社CD = M_ｸﾚｼﾞｯﾄ会社.ｸﾚｼﾞｯﾄ会社CD
					WHERE WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
						AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
						AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate
			END
			ELSE
			BEGIN
				/* ローカル優先の場合 */
			INSERT INTO AK_日別ｸﾚｼﾞｯﾄ売上F  
			SELECT * FROM WAK_POS日別ｸﾚｼﾞｯﾄ売上F 
			WHERE WAK_POS日別ｸﾚｼﾞｯﾄ売上F.企業CD = @KigyoCd
			  AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.店舗CD = @Tenpo
			  AND WAK_POS日別ｸﾚｼﾞｯﾄ売上F.売上日 = @UriDate	
			END

			SET @intError=@@error
			IF @intError <> 0 GOTO Error_Proc
		END
	END

	DELETE FROM WAK_POS日別ｸﾚｼﾞｯﾄ売上F 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	SET @intError=@@error
	IF @intError <> 0 GOTO Error_Proc
/* add-end 2012/02/14 */

/*  AK_取消ﾚｼｰﾄHF 追加 */

	SET @intError = 800

	DELETE AK_取消ﾚｼｰﾄHF FROM AK_取消ﾚｼｰﾄHF INNER JOIN WAK_POS取消ﾚｼｰﾄHF 
		ON AK_取消ﾚｼｰﾄHF.企業CD = WAK_POS取消ﾚｼｰﾄHF.企業CD
	   AND AK_取消ﾚｼｰﾄHF.店舗CD = WAK_POS取消ﾚｼｰﾄHF.店舗CD
	   AND AK_取消ﾚｼｰﾄHF.売上日 = WAK_POS取消ﾚｼｰﾄHF.売上日
	WHERE WAK_POS取消ﾚｼｰﾄHF.企業CD = @KigyoCd
	  AND WAK_POS取消ﾚｼｰﾄHF.店舗CD = @Tenpo
	  AND WAK_POS取消ﾚｼｰﾄHF.売上日 = @UriDate

	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_取消ﾚｼｰﾄHF
	WHERE AK_取消ﾚｼｰﾄHF.企業CD = @KigyoCd
	  AND AK_取消ﾚｼｰﾄHF.店舗CD = @Tenpo
	  AND AK_取消ﾚｼｰﾄHF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		INSERT INTO AK_取消ﾚｼｰﾄHF  
		SELECT * FROM WAK_POS取消ﾚｼｰﾄHF 
		WHERE WAK_POS取消ﾚｼｰﾄHF .企業CD = @KigyoCd
		  AND WAK_POS取消ﾚｼｰﾄHF .店舗CD = @Tenpo
		  AND WAK_POS取消ﾚｼｰﾄHF .売上日 = @UriDate	

		IF @@error <> 0 GOTO Error_Proc
	END
		
	DELETE FROM WAK_POS取消ﾚｼｰﾄHF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	IF @@error <> 0 GOTO Error_Proc


/*  AK_取消ﾚｼｰﾄMF 追加 */

	SET @intError = 800

	DELETE AK_取消ﾚｼｰﾄMF FROM AK_取消ﾚｼｰﾄMF INNER JOIN WAK_POS取消ﾚｼｰﾄMF 
		ON AK_取消ﾚｼｰﾄMF.企業CD = WAK_POS取消ﾚｼｰﾄMF.企業CD
	   AND AK_取消ﾚｼｰﾄMF.店舗CD = WAK_POS取消ﾚｼｰﾄMF.店舗CD
	   AND AK_取消ﾚｼｰﾄMF.売上日 = WAK_POS取消ﾚｼｰﾄMF.売上日
	WHERE WAK_POS取消ﾚｼｰﾄMF.企業CD = @KigyoCd
	  AND WAK_POS取消ﾚｼｰﾄMF.店舗CD = @Tenpo
	  AND WAK_POS取消ﾚｼｰﾄMF.売上日 = @UriDate

	IF @@error <> 0 GOTO Error_Proc

	SET @numChkData = NULL
	SELECT @numChkData=企業CD FROM AK_取消ﾚｼｰﾄMF
	WHERE AK_取消ﾚｼｰﾄMF.企業CD = @KigyoCd
	  AND AK_取消ﾚｼｰﾄMF.店舗CD = @Tenpo
	  AND AK_取消ﾚｼｰﾄMF.売上日 = @UriDate
	
	IF  @numChkData IS NULL 
	BEGIN
		IF @MenuKbn = 1 OR @MenuKbn = 2
			/* サーバ優先の場合 */

			BEGIN
			SET @numChkData = NULL
			SELECT @numChkData=企業CD FROM M_店舗ﾒﾆｭｰ
			WHERE M_店舗ﾒﾆｭｰ.企業CD = @KigyoCd
				AND M_店舗ﾒﾆｭｰ.店舗CD = @Tenpo
				AND M_店舗ﾒﾆｭｰ.予約日 <= @UriDate
				AND M_店舗ﾒﾆｭｰ.終了日 >= @UriDate
	
			IF  @numChkData IS NULL 
				/*ﾒﾆｭｰﾏｽﾀより設定*/
				INSERT INTO [AK_取消ﾚｼｰﾄMF] ( 
				    [企業CD]
				  , [店舗CD]
				  , [売上日]
				  , [ﾚｼﾞNo]
				  , [会計日時]
				  , [ﾚｼｰﾄNo]
				  , [行番号]
				  , [ﾒﾆｭｰ取消区分]
				  , [ﾒﾆｭｰCD]
				  , [ﾒﾆｭｰ名称]
				  , [消費税区分]
				  , [数量]
				  , [金額]
				  , [ﾕｰｻﾞID]
				  , [更新日付]
				  , [消費税率区分]
				  ) 
				SELECT 
					WAK_POS取消ﾚｼｰﾄMF.[企業CD]
				  , WAK_POS取消ﾚｼｰﾄMF.[店舗CD]
				  , WAK_POS取消ﾚｼｰﾄMF.[売上日]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾚｼﾞNo]
				  , WAK_POS取消ﾚｼｰﾄMF.[会計日時]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾚｼｰﾄNo]
				  , WAK_POS取消ﾚｼｰﾄMF.[行番号]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ取消区分]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				  , CASE WHEN @intMeishoFlg = 1 THEN
					ISNULL(CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,'')
					ELSE WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ名称] END AS ﾒﾆｭｰ名称
				  , WAK_POS取消ﾚｼｰﾄMF.[消費税区分]
				  , WAK_POS取消ﾚｼｰﾄMF.[数量]
				  , WAK_POS取消ﾚｼｰﾄMF.[金額]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾕｰｻﾞID]
				  , WAK_POS取消ﾚｼｰﾄMF.[更新日付]
				  , WAK_POS取消ﾚｼｰﾄMF.[消費税率区分]
				 FROM WAK_POS取消ﾚｼｰﾄMF 
				LEFT JOIN M_店舗
				 ON M_店舗.[企業CD] = WAK_POS取消ﾚｼｰﾄMF.[企業CD]
				AND M_店舗.[店舗CD] = WAK_POS取消ﾚｼｰﾄMF.[店舗CD]
				LEFT JOIN M_ﾒﾆｭｰ
				 ON M_ﾒﾆｭｰ.[企業CD] = WAK_POS取消ﾚｼｰﾄMF.[企業CD]
				AND M_ﾒﾆｭｰ.[業態CD] = M_店舗.[業態CD]
				AND M_ﾒﾆｭｰ.[ﾒﾆｭｰCD] = WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				WHERE WAK_POS取消ﾚｼｰﾄMF .企業CD = @KigyoCd
				  AND WAK_POS取消ﾚｼｰﾄMF .店舗CD = @Tenpo
				  AND WAK_POS取消ﾚｼｰﾄMF .売上日 = @UriDate	
			ELSE
				/*店舗ﾒﾆｭｰﾏｽﾀより設定*/
				INSERT INTO [AK_取消ﾚｼｰﾄMF] ( 
				    [企業CD]
				  , [店舗CD]
				  , [売上日]
				  , [ﾚｼﾞNo]
				  , [会計日時]
				  , [ﾚｼｰﾄNo]
				  , [行番号]
				  , [ﾒﾆｭｰ取消区分]
				  , [ﾒﾆｭｰCD]
				  , [ﾒﾆｭｰ名称]
				  , [消費税区分]
				  , [数量]
				  , [金額]
				  , [ﾕｰｻﾞID]
				  , [更新日付]
				  , [消費税率区分]
				  ) 
				SELECT 
					WAK_POS取消ﾚｼｰﾄMF.[企業CD]
				  , WAK_POS取消ﾚｼｰﾄMF.[店舗CD]
				  , WAK_POS取消ﾚｼｰﾄMF.[売上日]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾚｼﾞNo]
				  , WAK_POS取消ﾚｼｰﾄMF.[会計日時]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾚｼｰﾄNo]
				  , WAK_POS取消ﾚｼｰﾄMF.[行番号]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ取消区分]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				  , CASE WHEN @intMeishoFlg = 1 THEN
					ISNULL(CASE WHEN 予約日 > 売上日 OR 終了日 < 売上日 THEN '' WHEN 新予約日 > 売上日 THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称 ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END,'')
					ELSE WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰ名称] END AS ﾒﾆｭｰ名称
				  , WAK_POS取消ﾚｼｰﾄMF.[消費税区分]
				  , WAK_POS取消ﾚｼｰﾄMF.[数量]
				  , WAK_POS取消ﾚｼｰﾄMF.[金額]
				  , WAK_POS取消ﾚｼｰﾄMF.[ﾕｰｻﾞID]
				  , WAK_POS取消ﾚｼｰﾄMF.[更新日付]
				  , WAK_POS取消ﾚｼｰﾄMF.[消費税率区分]
				 FROM WAK_POS取消ﾚｼｰﾄMF 
				LEFT JOIN M_店舗ﾒﾆｭｰ
				 ON M_店舗ﾒﾆｭｰ.[企業CD] = WAK_POS取消ﾚｼｰﾄMF.[企業CD]
				AND M_店舗ﾒﾆｭｰ.[店舗CD] = WAK_POS取消ﾚｼｰﾄMF.[店舗CD]
				AND M_店舗ﾒﾆｭｰ.[ﾒﾆｭｰCD] = WAK_POS取消ﾚｼｰﾄMF.[ﾒﾆｭｰCD]
				WHERE WAK_POS取消ﾚｼｰﾄMF .企業CD = @KigyoCd
				  AND WAK_POS取消ﾚｼｰﾄMF .店舗CD = @Tenpo
				  AND WAK_POS取消ﾚｼｰﾄMF .売上日 = @UriDate	
			END
		ELSE	
			/* ローカル優先の場合 */
			INSERT INTO AK_取消ﾚｼｰﾄMF  
			SELECT * FROM WAK_POS取消ﾚｼｰﾄMF 
			WHERE WAK_POS取消ﾚｼｰﾄMF .企業CD = @KigyoCd
			  AND WAK_POS取消ﾚｼｰﾄMF .店舗CD = @Tenpo
			  AND WAK_POS取消ﾚｼｰﾄMF .売上日 = @UriDate	

		IF @@error <> 0 GOTO Error_Proc
	END
	
		
	DELETE FROM WAK_POS取消ﾚｼｰﾄMF 	
	WHERE 企業CD = @KigyoCd
	  AND 店舗CD = @Tenpo
	  AND 売上日 = @UriDate	

	IF @@error <> 0 GOTO Error_Proc

	RETURN 0

/* エラー時処理 */
Error_Proc:

	RETURN @intError
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

