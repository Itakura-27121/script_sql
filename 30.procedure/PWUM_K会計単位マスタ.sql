if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K会計単位マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K会計単位マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K会計単位マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K会計単位マスタ
 *	機能概要	: WUM_K会計単位マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varSplitFileName	: 分割ファイル名
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
 *              : Rev 13.8.8 項目『予備エリア１』追加 国分ｸﾞﾙｰﾌﾟ外表示対応 by tamura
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
	-- UM_K会計単位マスタ
	---------------------------------------------------------
	-- 削除処理
	DELETE
	  FROM UM_K会計単位マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND EXISTS
	       (SELECT 'X'
	          FROM MNT_連携ファイル名グループコード関連
	         WHERE MNT_連携ファイル名グループコード関連.連携ファイル名 = @varSplitFileName
	           AND MNT_連携ファイル名グループコード関連.グループコード = UM_K会計単位マスタ.グループコード
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K会計単位マスタ]
		([仕入先CD]
		,[会計単位]
		,[会計単位名]
		,[予備エリア１]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([会計単位])
		,dbo.fn_Trim([会計単位名])
		,dbo.fn_Trim([予備エリア１])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K会計単位マスタ]
	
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
