if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K予算グループマスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K予算グループマスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K予算グループマスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K予算グループマスタ
 *	機能概要	: WUM_K予算グループマスタ用のﾌﾟﾛｼｰｼﾞｬ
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
	-- UM_K予算グループマスタ
	---------------------------------------------------------
	-- 削除処理
	DELETE
	  FROM UM_K予算グループマスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND EXISTS
	       (SELECT 'X'
	          FROM MNT_連携ファイル名グループコード関連
	         WHERE MNT_連携ファイル名グループコード関連.連携ファイル名 = @varSplitFileName
	           AND MNT_連携ファイル名グループコード関連.グループコード = UM_K予算グループマスタ.グループコード
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K予算グループマスタ]
		([仕入先CD]
		,[グループコード]
		,[予算グループコード]
		,[予算グループ名]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([グループコード])
		,dbo.fn_Trim([予算グループコード])
		,dbo.fn_Trim([予算グループ名])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K予算グループマスタ]
	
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
