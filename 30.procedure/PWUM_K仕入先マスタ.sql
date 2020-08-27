if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K仕入先マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K仕入先マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K仕入先マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K仕入先マスタ
 *	機能概要	: WUM_K仕入先マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varSplitFileName	: 分割ファイル名
 *	戻値		: なし
 *	備考		: ストアド内でのトランザクションは行わない（ストアド自体の時間切れ対策）
 *	更新履歴	: Rev 20.7.14 新規作成 No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 ************************************************************************/
DECLARE @varUserId		varchar(10)		/* 更新ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)		/* 更新日付 */
DECLARE @return_value	int
	
	SET @varUserId='SFP200'
	SET @varUpdateDate=SUBSTRING(@varCreateDate,1,4)+'/'+SUBSTRING(@varCreateDate,5,2)+'/'+SUBSTRING(@varCreateDate,7,2)+' '+SUBSTRING(@varCreateDate,9,2)+':'+SUBSTRING(@varCreateDate,11,2)+':'+SUBSTRING(@varCreateDate,13,2)
	
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- WK→マスタへデータ取込
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	
	---------------------------------------------------------
	-- UM_K仕入先マスタ（データ量が多いため一括だとタイムアウトするので会計単位毎に処理実行）
	---------------------------------------------------------
	DECLARE CUR_KAIKEI CURSOR LOCAL FOR
	SELECT 会計単位
	  FROM UM_K会計単位マスタ WITH(NOLOCK)
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND グループコード IN
	       (SELECT グループコード
	          FROM MNT_連携ファイル名グループコード関連 WITH(NOLOCK)
	         WHERE 仕入先CD = @varShiiresakiCd
	           AND 連携ファイル名 = @varSplitFileName
	       )
	
	--カーソルオープン
	OPEN CUR_KAIKEI;
	--初回の処理対象会計単位を取得
	DECLARE @varKaikeiTanni varchar(2)
	FETCH NEXT FROM CUR_KAIKEI
	INTO @varKaikeiTanni;
	
	--▽▽▽ 会計単位毎ループ ここから ▽▽▽
	WHILE @@FETCH_STATUS = 0
	BEGIN
		
		-- 削除処理
		DELETE
		  FROM UM_K仕入先マスタ
		 WHERE 仕入先CD = @varShiiresakiCd
		   AND 会計単位 = @varKaikeiTanni
		
		IF @@error <> 0 GOTO Error_RollBack
		
		-- 登録処理
		INSERT INTO [UM_K仕入先マスタ]
			([仕入先CD]
			,[会計単位]
			,[仕入先コード]
			,[仕入先名_検索用]
			,[検索用仕入先カナ名]
			,[検索用仕入先名漢字名]
			,[登録年月日]
			,[有効年月]
			,[郵便番号]
			,[住所カナ]
			,[住所漢字]
			,[電話番号]
			,[請求書送付先郵便番号]
			,[請求書送付先住所]
			,[請求書送付先社名]
			,[請求書送付先宛先]
			,[予算コード]
			,[新_適用開始日]
			,[新_仕入先名カナ]
			,[新_社名・屋号漢字]
			,[新_口座細分名漢字]
			,[新_代表者名漢字]
			,[新_事業所コード（１）]
			,[新_事業所コード（２）]
			,[新_事業所コード（３）]
			,[新_事業所コード（４）]
			,[新_事業所コード（５）]
			,[新_MD番号（１）]
			,[新_MD番号（２）]
			,[新_MD番号（３）]
			,[新_MD番号（４）]
			,[新_MD番号（５）]
			,[新_元帳種別サイン（１）]
			,[新_元帳種別サイン（２）]
			,[新_元帳種別サイン（３）]
			,[新_元帳種別サイン（４）]
			,[新_元帳種別サイン（５）]
			,[新_元帳締日（１）]
			,[新_元帳締日（２）]
			,[新_元帳締日（３）]
			,[新_元帳締日（４）]
			,[新_元帳締日（５）]
			,[新_元帳作成サイクル（１）]
			,[新_元帳作成サイクル（２）]
			,[新_元帳作成サイクル（３）]
			,[新_元帳作成サイクル（４）]
			,[新_元帳作成サイクル（５）]
			,[新_仕入先税区分（１）]
			,[新_仕入先税区分（２）]
			,[新_仕入先税区分（３）]
			,[新_仕入先税区分（４）]
			,[新_仕入先税区分（５）]
			,[新_振込手数料負担区分（１）]
			,[新_振込手数料負担区分（２）]
			,[新_振込手数料負担区分（３）]
			,[新_振込手数料負担区分（４）]
			,[新_振込手数料負担区分（５）]
			,[新_口座予備エリア１（１）]
			,[新_口座予備エリア１（２）]
			,[新_口座予備エリア１（３）]
			,[新_口座予備エリア１（４）]
			,[新_口座予備エリア１（５）]
			,[新_口座予備エリア２（１）]
			,[新_口座予備エリア２（２）]
			,[新_口座予備エリア２（３）]
			,[新_口座予備エリア２（４）]
			,[新_口座予備エリア２（５）]
			,[新_口座予備エリア３（１）]
			,[新_口座予備エリア３（２）]
			,[新_口座予備エリア３（３）]
			,[新_口座予備エリア３（４）]
			,[新_口座予備エリア３（５）]
			,[新_取引相手先会計単位]
			,[新_ＮＥＷＣＯＤＥ]
			,[新_端数処理サイン]
			,[新_グループコード]
			,[新_使用不可区分]
			,[新_取引停止フラグ]
			,[新_グループ内取引先サイン]
			,[新_容器保証金不課税フラグ]
			,[新_増幅仕入先サイン]
			,[新_登録元会計単位]
			,[新_EDI実施有無]
			,[新_請求書媒体]
			,[新_予備１]
			,[新_予備２]
			,[新_予備３]
			,[新_予備４]
			,[新_予備５]
			,[旧_適用開始日]
			,[旧_仕入先名カナ]
			,[旧_社名・屋号漢字]
			,[旧_口座細分名漢字]
			,[旧_代表者名漢字]
			,[旧_事業所コード（１）]
			,[旧_事業所コード（２）]
			,[旧_事業所コード（３）]
			,[旧_事業所コード（４）]
			,[旧_事業所コード（５）]
			,[旧_MD番号（１）]
			,[旧_MD番号（２）]
			,[旧_MD番号（３）]
			,[旧_MD番号（４）]
			,[旧_MD番号（５）]
			,[旧_元帳種別サイン（１）]
			,[旧_元帳種別サイン（２）]
			,[旧_元帳種別サイン（３）]
			,[旧_元帳種別サイン（４）]
			,[旧_元帳種別サイン（５）]
			,[旧_元帳締日（１）]
			,[旧_元帳締日（２）]
			,[旧_元帳締日（３）]
			,[旧_元帳締日（４）]
			,[旧_元帳締日（５）]
			,[旧_元帳作成サイクル（１）]
			,[旧_元帳作成サイクル（２）]
			,[旧_元帳作成サイクル（３）]
			,[旧_元帳作成サイクル（４）]
			,[旧_元帳作成サイクル（５）]
			,[旧_仕入先税区分（１）]
			,[旧_仕入先税区分（２）]
			,[旧_仕入先税区分（３）]
			,[旧_仕入先税区分（４）]
			,[旧_仕入先税区分（５）]
			,[旧_振込手数料負担区分（１）]
			,[旧_振込手数料負担区分（２）]
			,[旧_振込手数料負担区分（３）]
			,[旧_振込手数料負担区分（４）]
			,[旧_振込手数料負担区分（５）]
			,[旧_口座予備エリア１（１）]
			,[旧_口座予備エリア１（２）]
			,[旧_口座予備エリア１（３）]
			,[旧_口座予備エリア１（４）]
			,[旧_口座予備エリア１（５）]
			,[旧_口座予備エリア２（１）]
			,[旧_口座予備エリア２（２）]
			,[旧_口座予備エリア２（３）]
			,[旧_口座予備エリア２（４）]
			,[旧_口座予備エリア２（５）]
			,[旧_口座予備エリア３（１）]
			,[旧_口座予備エリア３（２）]
			,[旧_口座予備エリア３（３）]
			,[旧_口座予備エリア３（４）]
			,[旧_口座予備エリア３（５）]
			,[旧_取引相手先会計単位]
			,[旧_ＮＥＷＣＯＤＥ]
			,[旧_端数処理サイン]
			,[旧_グループコード]
			,[旧_使用不可区分]
			,[旧_取引停止フラグ]
			,[旧_グループ内取引先サイン]
			,[旧_容器保証金不課税フラグ]
			,[旧_増幅仕入先サイン]
			,[旧_登録元会計単位]
			,[旧_EDI実施有無]
			,[旧_請求書媒体]
			,[旧_予備１]
			,[旧_予備２]
			,[旧_予備３]
			,[旧_予備４]
			,[旧_予備５]
			,[営業問合せ先部署名]
			,[営業問合せ先郵便番号]
			,[営業問合せ先住所]
			,[営業問合せ先電話番号]
			,[入金予定日銀行休日シフトサイン]
			,[支払予定日銀行休日シフトサイン]
			,[買掛金集約部門]
			,[コメント欄]
			,[メーカーコード]
			,[ＧＬＮコード]
			,[仕入先コード種類]
			,[代行サイン]
			,[ログレコード番号]
			,[入力会計単位]
			,[処理区分]
			,[作成日]
			,[更新日]
			,[入力担当者ID]
			,[入力端末ID]
			,[オンラインプログラムID]
			,[バッチプログラムID]
			,[マシン日付]
			,[マシン時刻]
			,[削除フラグ]
			,[予備フラグ１]
			,[予備フラグ２]
			,[予備フラグ３]
			,[予備フラグ４]
			,[予備フラグ５]
			,[予備フラグ６]
			,[予備フラグ７]
			,[予備フラグ８]
			,[予備フラグ９]
			,[予備フラグ１０]
			,[ﾕｰｻﾞID]
			,[更新日付])
		SELECT
			 @varShiiresakiCd
			,dbo.fn_Trim([会計単位])
			,dbo.fn_Trim([仕入先コード])
			,dbo.fn_Trim([検索用仕入先カナ名]) + ' ' + dbo.fn_ZTrim([検索用仕入先名漢字名])
			,dbo.fn_Trim([検索用仕入先カナ名])
			,dbo.fn_ZTrim([検索用仕入先名漢字名])
			,dbo.fn_Trim([登録年月日])
			,dbo.fn_Trim([有効年月])
			,dbo.fn_Trim([郵便番号])
			,dbo.fn_Trim([住所カナ])
			,dbo.fn_ZTrim([住所漢字])
			,dbo.fn_Trim([電話番号])
			,dbo.fn_Trim([請求書送付先郵便番号])
			,dbo.fn_ZTrim([請求書送付先住所])
			,dbo.fn_ZTrim([請求書送付先社名])
			,dbo.fn_ZTrim([請求書送付先宛先])
			,dbo.fn_Trim([予算コード])
			,dbo.fn_Trim([新_適用開始日])
			,dbo.fn_Trim([新_仕入先名カナ])
			,dbo.fn_ZTrim([新_社名・屋号漢字])
			,dbo.fn_ZTrim([新_口座細分名漢字])
			,dbo.fn_ZTrim([新_代表者名漢字])
			,dbo.fn_Trim([新_事業所コード（１）])
			,dbo.fn_Trim([新_事業所コード（２）])
			,dbo.fn_Trim([新_事業所コード（３）])
			,dbo.fn_Trim([新_事業所コード（４）])
			,dbo.fn_Trim([新_事業所コード（５）])
			,dbo.fn_Trim([新_MD番号（１）])
			,dbo.fn_Trim([新_MD番号（２）])
			,dbo.fn_Trim([新_MD番号（３）])
			,dbo.fn_Trim([新_MD番号（４）])
			,dbo.fn_Trim([新_MD番号（５）])
			,dbo.fn_Trim([新_元帳種別サイン（１）])
			,dbo.fn_Trim([新_元帳種別サイン（２）])
			,dbo.fn_Trim([新_元帳種別サイン（３）])
			,dbo.fn_Trim([新_元帳種別サイン（４）])
			,dbo.fn_Trim([新_元帳種別サイン（５）])
			,dbo.fn_Trim([新_元帳締日（１）])
			,dbo.fn_Trim([新_元帳締日（２）])
			,dbo.fn_Trim([新_元帳締日（３）])
			,dbo.fn_Trim([新_元帳締日（４）])
			,dbo.fn_Trim([新_元帳締日（５）])
			,dbo.fn_Trim([新_元帳作成サイクル（１）])
			,dbo.fn_Trim([新_元帳作成サイクル（２）])
			,dbo.fn_Trim([新_元帳作成サイクル（３）])
			,dbo.fn_Trim([新_元帳作成サイクル（４）])
			,dbo.fn_Trim([新_元帳作成サイクル（５）])
			,dbo.fn_Trim([新_仕入先税区分（１）])
			,dbo.fn_Trim([新_仕入先税区分（２）])
			,dbo.fn_Trim([新_仕入先税区分（３）])
			,dbo.fn_Trim([新_仕入先税区分（４）])
			,dbo.fn_Trim([新_仕入先税区分（５）])
			,dbo.fn_Trim([新_振込手数料負担区分（１）])
			,dbo.fn_Trim([新_振込手数料負担区分（２）])
			,dbo.fn_Trim([新_振込手数料負担区分（３）])
			,dbo.fn_Trim([新_振込手数料負担区分（４）])
			,dbo.fn_Trim([新_振込手数料負担区分（５）])
			,dbo.fn_Trim([新_口座予備エリア１（１）])
			,dbo.fn_Trim([新_口座予備エリア１（２）])
			,dbo.fn_Trim([新_口座予備エリア１（３）])
			,dbo.fn_Trim([新_口座予備エリア１（４）])
			,dbo.fn_Trim([新_口座予備エリア１（５）])
			,dbo.fn_Trim([新_口座予備エリア２（１）])
			,dbo.fn_Trim([新_口座予備エリア２（２）])
			,dbo.fn_Trim([新_口座予備エリア２（３）])
			,dbo.fn_Trim([新_口座予備エリア２（４）])
			,dbo.fn_Trim([新_口座予備エリア２（５）])
			,dbo.fn_Trim([新_口座予備エリア３（１）])
			,dbo.fn_Trim([新_口座予備エリア３（２）])
			,dbo.fn_Trim([新_口座予備エリア３（３）])
			,dbo.fn_Trim([新_口座予備エリア３（４）])
			,dbo.fn_Trim([新_口座予備エリア３（５）])
			,dbo.fn_Trim([新_取引相手先会計単位])
			,dbo.fn_Trim([新_ＮＥＷＣＯＤＥ])
			,dbo.fn_Trim([新_端数処理サイン])
			,dbo.fn_Trim([新_グループコード])
			,dbo.fn_Trim([新_使用不可区分])
			,dbo.fn_Trim([新_取引停止フラグ])
			,dbo.fn_Trim([新_グループ内取引先サイン])
			,dbo.fn_Trim([新_容器保証金不課税フラグ])
			,dbo.fn_Trim([新_増幅仕入先サイン])
			,dbo.fn_Trim([新_登録元会計単位])
			,dbo.fn_Trim([新_EDI実施有無])
			,dbo.fn_Trim([新_請求書媒体])
			,dbo.fn_Trim([新_予備１])
			,dbo.fn_Trim([新_予備２])
			,dbo.fn_Trim([新_予備３])
			,dbo.fn_Trim([新_予備４])
			,dbo.fn_Trim([新_予備５])
			,dbo.fn_Trim([旧_適用開始日])
			,dbo.fn_Trim([旧_仕入先名カナ])
			,dbo.fn_ZTrim([旧_社名・屋号漢字])
			,dbo.fn_ZTrim([旧_口座細分名漢字])
			,dbo.fn_ZTrim([旧_代表者名漢字])
			,dbo.fn_Trim([旧_事業所コード（１）])
			,dbo.fn_Trim([旧_事業所コード（２）])
			,dbo.fn_Trim([旧_事業所コード（３）])
			,dbo.fn_Trim([旧_事業所コード（４）])
			,dbo.fn_Trim([旧_事業所コード（５）])
			,dbo.fn_Trim([旧_MD番号（１）])
			,dbo.fn_Trim([旧_MD番号（２）])
			,dbo.fn_Trim([旧_MD番号（３）])
			,dbo.fn_Trim([旧_MD番号（４）])
			,dbo.fn_Trim([旧_MD番号（５）])
			,dbo.fn_Trim([旧_元帳種別サイン（１）])
			,dbo.fn_Trim([旧_元帳種別サイン（２）])
			,dbo.fn_Trim([旧_元帳種別サイン（３）])
			,dbo.fn_Trim([旧_元帳種別サイン（４）])
			,dbo.fn_Trim([旧_元帳種別サイン（５）])
			,dbo.fn_Trim([旧_元帳締日（１）])
			,dbo.fn_Trim([旧_元帳締日（２）])
			,dbo.fn_Trim([旧_元帳締日（３）])
			,dbo.fn_Trim([旧_元帳締日（４）])
			,dbo.fn_Trim([旧_元帳締日（５）])
			,dbo.fn_Trim([旧_元帳作成サイクル（１）])
			,dbo.fn_Trim([旧_元帳作成サイクル（２）])
			,dbo.fn_Trim([旧_元帳作成サイクル（３）])
			,dbo.fn_Trim([旧_元帳作成サイクル（４）])
			,dbo.fn_Trim([旧_元帳作成サイクル（５）])
			,dbo.fn_Trim([旧_仕入先税区分（１）])
			,dbo.fn_Trim([旧_仕入先税区分（２）])
			,dbo.fn_Trim([旧_仕入先税区分（３）])
			,dbo.fn_Trim([旧_仕入先税区分（４）])
			,dbo.fn_Trim([旧_仕入先税区分（５）])
			,dbo.fn_Trim([旧_振込手数料負担区分（１）])
			,dbo.fn_Trim([旧_振込手数料負担区分（２）])
			,dbo.fn_Trim([旧_振込手数料負担区分（３）])
			,dbo.fn_Trim([旧_振込手数料負担区分（４）])
			,dbo.fn_Trim([旧_振込手数料負担区分（５）])
			,dbo.fn_Trim([旧_口座予備エリア１（１）])
			,dbo.fn_Trim([旧_口座予備エリア１（２）])
			,dbo.fn_Trim([旧_口座予備エリア１（３）])
			,dbo.fn_Trim([旧_口座予備エリア１（４）])
			,dbo.fn_Trim([旧_口座予備エリア１（５）])
			,dbo.fn_Trim([旧_口座予備エリア２（１）])
			,dbo.fn_Trim([旧_口座予備エリア２（２）])
			,dbo.fn_Trim([旧_口座予備エリア２（３）])
			,dbo.fn_Trim([旧_口座予備エリア２（４）])
			,dbo.fn_Trim([旧_口座予備エリア２（５）])
			,dbo.fn_Trim([旧_口座予備エリア３（１）])
			,dbo.fn_Trim([旧_口座予備エリア３（２）])
			,dbo.fn_Trim([旧_口座予備エリア３（３）])
			,dbo.fn_Trim([旧_口座予備エリア３（４）])
			,dbo.fn_Trim([旧_口座予備エリア３（５）])
			,dbo.fn_Trim([旧_取引相手先会計単位])
			,dbo.fn_Trim([旧_ＮＥＷＣＯＤＥ])
			,dbo.fn_Trim([旧_端数処理サイン])
			,dbo.fn_Trim([旧_グループコード])
			,dbo.fn_Trim([旧_使用不可区分])
			,dbo.fn_Trim([旧_取引停止フラグ])
			,dbo.fn_Trim([旧_グループ内取引先サイン])
			,dbo.fn_Trim([旧_容器保証金不課税フラグ])
			,dbo.fn_Trim([旧_増幅仕入先サイン])
			,dbo.fn_Trim([旧_登録元会計単位])
			,dbo.fn_Trim([旧_EDI実施有無])
			,dbo.fn_Trim([旧_請求書媒体])
			,dbo.fn_Trim([旧_予備１])
			,dbo.fn_Trim([旧_予備２])
			,dbo.fn_Trim([旧_予備３])
			,dbo.fn_Trim([旧_予備４])
			,dbo.fn_Trim([旧_予備５])
			,dbo.fn_ZTrim([営業問合せ先部署名])
			,dbo.fn_Trim([営業問合せ先郵便番号])
			,dbo.fn_ZTrim([営業問合せ先住所])
			,dbo.fn_Trim([営業問合せ先電話番号])
			,dbo.fn_Trim([入金予定日銀行休日シフトサイン])
			,dbo.fn_Trim([支払予定日銀行休日シフトサイン])
			,dbo.fn_Trim([買掛金集約部門])
			,dbo.fn_ZTrim([コメント欄])
			,dbo.fn_Trim([メーカーコード])
			,dbo.fn_Trim([ＧＬＮコード])
			,dbo.fn_Trim([仕入先コード種類])
			,dbo.fn_Trim([代行サイン])
			,dbo.fn_Trim([ログレコード番号])
			,dbo.fn_Trim([入力会計単位])
			,dbo.fn_Trim([処理区分])
			,dbo.fn_Trim([作成日])
			,dbo.fn_Trim([更新日])
			,dbo.fn_Trim([入力担当者ID])
			,dbo.fn_Trim([入力端末ID])
			,dbo.fn_Trim([オンラインプログラムID])
			,dbo.fn_Trim([バッチプログラムID])
			,dbo.fn_Trim([マシン日付])
			,dbo.fn_Trim([マシン時刻])
			,dbo.fn_Trim([削除フラグ])
			,dbo.fn_Trim([予備フラグ１])
			,dbo.fn_Trim([予備フラグ２])
			,dbo.fn_Trim([予備フラグ３])
			,dbo.fn_Trim([予備フラグ４])
			,dbo.fn_Trim([予備フラグ５])
			,dbo.fn_Trim([予備フラグ６])
			,dbo.fn_Trim([予備フラグ７])
			,dbo.fn_Trim([予備フラグ８])
			,dbo.fn_Trim([予備フラグ９])
			,dbo.fn_Trim([予備フラグ１０])
			,@varUserId
			,@varUpdateDate
		FROM [WUM_K仕入先マスタ] WITH(NOLOCK)
		WHERE 会計単位 = @varKaikeiTanni
		
		IF @@error <> 0 GOTO Error_RollBack
		
		
		--次の処理対象会計単位を取得
		FETCH NEXT FROM CUR_KAIKEI
		INTO @varKaikeiTanni;
		
	END
	--△△△ 会計単位毎ループ ここまで △△△
	
	
	RETURN 0

/* エラー時処理 */
Error_RollBack:
	RETURN 99

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
