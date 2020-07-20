if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PUM_K仕入先マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PUM_K仕入先マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PUM_K仕入先マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PUM_K仕入先マスタ
 *	機能概要	: UM_K仕入先マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: ★★★廃止★★★No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
 ************************************************************************/
DECLARE @varUserId		varchar(10)		/* 更新ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)		/* 更新日付 */
DECLARE @return_value	int
	
	SET @varUserId='SFP200'
	SET @varUpdateDate=SUBSTRING(@varCreateDate,1,4)+'/'+SUBSTRING(@varCreateDate,5,2)+'/'+SUBSTRING(@varCreateDate,7,2)+' '+SUBSTRING(@varCreateDate,9,2)+':'+SUBSTRING(@varCreateDate,11,2)+':'+SUBSTRING(@varCreateDate,13,2)
	
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- "仕入先名_検索用"の作成
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	
	---------------------------------------------------------
	-- UM_K仕入先マスタ
	---------------------------------------------------------
	-- 更新処理
	UPDATE [UM_K仕入先マスタ] SET
		 [仕入先名_検索用] = dbo.fn_Trim([検索用仕入先カナ名]) + ' ' + dbo.fn_ZTrim([検索用仕入先名漢字名])
		,[検索用仕入先カナ名] = dbo.fn_Trim([検索用仕入先カナ名])
		,[検索用仕入先名漢字名] = dbo.fn_ZTrim([検索用仕入先名漢字名])
		,[登録年月日] = dbo.fn_Trim([登録年月日])
		,[有効年月] = dbo.fn_Trim([有効年月])
		,[郵便番号] = dbo.fn_Trim([郵便番号])
		,[住所カナ] = dbo.fn_Trim([住所カナ])
		,[住所漢字] = dbo.fn_ZTrim([住所漢字])
		,[電話番号] = dbo.fn_Trim([電話番号])
		,[請求書送付先郵便番号] = dbo.fn_Trim([請求書送付先郵便番号])
		,[請求書送付先住所] = dbo.fn_ZTrim([請求書送付先住所])
		,[請求書送付先社名] = dbo.fn_ZTrim([請求書送付先社名])
		,[請求書送付先宛先] = dbo.fn_ZTrim([請求書送付先宛先])
		,[予算コード] = dbo.fn_Trim([予算コード])
		,[新_適用開始日] = dbo.fn_Trim([新_適用開始日])
		,[新_仕入先名カナ] = dbo.fn_Trim([新_仕入先名カナ])
		,[新_社名・屋号漢字] = dbo.fn_ZTrim([新_社名・屋号漢字])
		,[新_口座細分名漢字] = dbo.fn_ZTrim([新_口座細分名漢字])
		,[新_代表者名漢字] = dbo.fn_ZTrim([新_代表者名漢字])
		,[旧_適用開始日] = dbo.fn_Trim([旧_適用開始日])
		,[旧_仕入先名カナ] = dbo.fn_Trim([旧_仕入先名カナ])
		,[旧_社名・屋号漢字] = dbo.fn_ZTrim([旧_社名・屋号漢字])
		,[旧_口座細分名漢字] = dbo.fn_ZTrim([旧_口座細分名漢字])
		,[旧_代表者名漢字] = dbo.fn_ZTrim([旧_代表者名漢字])
		,[営業問合せ先部署名] = dbo.fn_ZTrim([営業問合せ先部署名])
		,[営業問合せ先郵便番号] = dbo.fn_Trim([営業問合せ先郵便番号])
		,[営業問合せ先住所] = dbo.fn_ZTrim([営業問合せ先住所])
		,[営業問合せ先電話番号] = dbo.fn_Trim([営業問合せ先電話番号])
		,[コメント欄] = dbo.fn_ZTrim([コメント欄])
		,[メーカーコード] = dbo.fn_Trim([メーカーコード])
		,[ＧＬＮコード] = dbo.fn_Trim([ＧＬＮコード])
		,[仕入先コード種類] = dbo.fn_Trim([仕入先コード種類])
		,[ログレコード番号] = dbo.fn_Trim([ログレコード番号])
		,[入力会計単位] = dbo.fn_Trim([入力会計単位])
		,[処理区分] = dbo.fn_Trim([処理区分])
		,[ﾕｰｻﾞID] = @varUserId
		,[更新日付] = @varUpdateDate
	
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
