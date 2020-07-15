if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K得意先マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K得意先マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K得意先マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K得意先マスタ
 *	機能概要	: WUM_K得意先マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varSplitFileName	: 分割ファイル名
 *	戻値		: なし
 *	備考		: ストアド内でのトランザクションは行わない（ストアド自体の時間切れ対策）
 *	更新履歴	: Rev 12.11.21 新規作成 by 山村
 *              : Rev 20.7.14 No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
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
	-- UM_K得意先マスタ
	---------------------------------------------------------
	-- 削除処理（登録対象グループコードに所属する全ての会計単位）
	DELETE
	  FROM UM_K得意先マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND EXISTS
	       (SELECT 'X'
	          FROM MNT_連携ファイル名グループコード関連
	          LEFT JOIN
	               UM_K会計単位マスタ
	            ON UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.グループコード = MNT_連携ファイル名グループコード関連.グループコード
	         WHERE MNT_連携ファイル名グループコード関連.連携ファイル名 = @varSplitFileName
	           AND UM_K会計単位マスタ.会計単位 = UM_K得意先マスタ.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 削除処理（会計単位マスタが存在しないデータ）
	DELETE
	  FROM UM_K得意先マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND NOT EXISTS
	       (SELECT 'X'
	          FROM UM_K会計単位マスタ
	         WHERE UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.会計単位 = UM_K得意先マスタ.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 登録処理
	INSERT INTO [UM_K得意先マスタ]
		([仕入先CD]
		,[会計単位]
		,[得意先コード]
		,[検索用得意先名カナ名]
		,[検索用得意先名漢字名]
		,[登録年月日]
		,[有効年月]
		,[住所漢字]
		,[電話番号]
		,[新 適用開始日]
		,[新 郵便番号]
		,[新 業態コード]
		,[新 ＮＥＷＣＯＤＥ]
		,[新 量販店コード（指定企業コード）]
		,[新 物流用量販店コード]
		,[新 店舗コード]
		,[新 店舗名漢字]
		,[新 事業所コード（１）]
		,[新 事業所コード（２）]
		,[新 事業所コード（３）]
		,[新 事業所コード（４）]
		,[新 事業所コード（５）]
		,[新 帳数（１）]
		,[新 帳数（２）]
		,[新 帳数（３）]
		,[新 帳数（４）]
		,[新 帳数（５）]
		,[新 得意先税区分（１）]
		,[新 得意先税区分（２）]
		,[新 得意先税区分（３）]
		,[新 得意先税区分（４）]
		,[新 得意先税区分（５）]
		,[新 請求先コード（１）]
		,[新 請求先コード（２）]
		,[新 請求先コード（３）]
		,[新 請求先コード（４）]
		,[新 請求先コード（５）]
		,[旧 適用開始日]
		,[旧 郵便番号]
		,[旧 業態コード]
		,[旧 ＮＥＷＣＯＤＥ]
		,[旧 量販店コード（指定企業コード）]
		,[旧 物流用量販店コード]
		,[旧 店舗コード]
		,[旧 店舗名漢字]
		,[旧 事業所コード（１）]
		,[旧 事業所コード（２）]
		,[旧 事業所コード（３）]
		,[旧 事業所コード（４）]
		,[旧 事業所コード（５）]
		,[旧 帳数（１）]
		,[旧 帳数（２）]
		,[旧 帳数（３）]
		,[旧 帳数（４）]
		,[旧 帳数（５）]
		,[旧 得意先税区分（１）]
		,[旧 得意先税区分（２）]
		,[旧 得意先税区分（３）]
		,[旧 得意先税区分（４）]
		,[旧 得意先税区分（５）]
		,[旧 請求先コード（１）]
		,[旧 請求先コード（２）]
		,[旧 請求先コード（３）]
		,[旧 請求先コード（４）]
		,[旧 請求先コード（５）]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([会計単位])
		,dbo.fn_Trim([得意先コード])
		,dbo.fn_Trim([検索用得意先名カナ名])
		,dbo.fn_Trim([検索用得意先名漢字名])
		,dbo.fn_Trim([登録年月日])
		,dbo.fn_Trim([有効年月])
		,dbo.fn_Trim([住所漢字])
		,dbo.fn_Trim([電話番号])
		,dbo.fn_Trim([新 適用開始日])
		,dbo.fn_Trim([新 郵便番号])
		,dbo.fn_Trim([新 業態コード])
		,dbo.fn_Trim([新 ＮＥＷＣＯＤＥ])
		,dbo.fn_Trim([新 量販店コード（指定企業コード）])
		,dbo.fn_Trim([新 物流用量販店コード])
		,dbo.fn_Trim([新 店舗コード])
		,dbo.fn_Trim([新 店舗名漢字])
		,dbo.fn_Trim([新 事業所コード（１）])
		,dbo.fn_Trim([新 事業所コード（２）])
		,dbo.fn_Trim([新 事業所コード（３）])
		,dbo.fn_Trim([新 事業所コード（４）])
		,dbo.fn_Trim([新 事業所コード（５）])
		,dbo.fn_Trim([新 帳数（１）])
		,dbo.fn_Trim([新 帳数（２）])
		,dbo.fn_Trim([新 帳数（３）])
		,dbo.fn_Trim([新 帳数（４）])
		,dbo.fn_Trim([新 帳数（５）])
		,dbo.fn_Trim([新 得意先税区分（１）])
		,dbo.fn_Trim([新 得意先税区分（２）])
		,dbo.fn_Trim([新 得意先税区分（３）])
		,dbo.fn_Trim([新 得意先税区分（４）])
		,dbo.fn_Trim([新 得意先税区分（５）])
		,dbo.fn_Trim([新 請求先コード（１）])
		,dbo.fn_Trim([新 請求先コード（２）])
		,dbo.fn_Trim([新 請求先コード（３）])
		,dbo.fn_Trim([新 請求先コード（４）])
		,dbo.fn_Trim([新 請求先コード（５）])
		,dbo.fn_Trim([旧 適用開始日])
		,dbo.fn_Trim([旧 郵便番号])
		,dbo.fn_Trim([旧 業態コード])
		,dbo.fn_Trim([旧 ＮＥＷＣＯＤＥ])
		,dbo.fn_Trim([旧 量販店コード（指定企業コード）])
		,dbo.fn_Trim([旧 物流用量販店コード])
		,dbo.fn_Trim([旧 店舗コード])
		,dbo.fn_Trim([旧 店舗名漢字])
		,dbo.fn_Trim([旧 事業所コード（１）])
		,dbo.fn_Trim([旧 事業所コード（２）])
		,dbo.fn_Trim([旧 事業所コード（３）])
		,dbo.fn_Trim([旧 事業所コード（４）])
		,dbo.fn_Trim([旧 事業所コード（５）])
		,dbo.fn_Trim([旧 帳数（１）])
		,dbo.fn_Trim([旧 帳数（２）])
		,dbo.fn_Trim([旧 帳数（３）])
		,dbo.fn_Trim([旧 帳数（４）])
		,dbo.fn_Trim([旧 帳数（５）])
		,dbo.fn_Trim([旧 得意先税区分（１）])
		,dbo.fn_Trim([旧 得意先税区分（２）])
		,dbo.fn_Trim([旧 得意先税区分（３）])
		,dbo.fn_Trim([旧 得意先税区分（４）])
		,dbo.fn_Trim([旧 得意先税区分（５）])
		,dbo.fn_Trim([旧 請求先コード（１）])
		,dbo.fn_Trim([旧 請求先コード（２）])
		,dbo.fn_Trim([旧 請求先コード（３）])
		,dbo.fn_Trim([旧 請求先コード（４）])
		,dbo.fn_Trim([旧 請求先コード（５）])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K得意先マスタ]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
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
