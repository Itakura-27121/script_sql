if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K外観画像管理マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K外観画像管理マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K外観画像管理マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K外観画像管理マスタ
 *	機能概要	: WUM_K外観画像管理マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: ストアド内でのトランザクションは行わない（ストアド自体の時間切れ対策）
 *	更新履歴	: Rev 13.10.25 新規作成 by tamura
 *				: Rev 18.1.26 No.17_083 商品情報システム 画像連携改修 画像path判定条件から外れるため、更新リスト登録を除去 by 鈴木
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
	-- UM_K外観画像管理マスタ
	---------------------------------------------------------
	-- 削除処理
	DELETE FROM [UM_K外観画像管理マスタ]
	WHERE EXISTS (
		  SELECT 'X' FROM [WUM_K外観画像管理マスタ]
		  WHERE [UM_K外観画像管理マスタ].[ＪＡＮコード] = [WUM_K外観画像管理マスタ].[ＪＡＮコード]
	)
	
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K外観画像管理マスタ]
		([ＪＡＮコード]
		,[画像保存path]
		,[作成日]
		,[作成時刻]
		,[更新日]
		,[更新時刻]
		,[予備フラグ１]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 dbo.fn_Trim([ＪＡＮコード])
		,dbo.fn_Trim([画像保存path])
		,dbo.fn_Trim([作成日])
		,dbo.fn_Trim([作成時刻])
		,dbo.fn_Trim([更新日])
		,dbo.fn_Trim([更新時刻])
		,dbo.fn_Trim([予備フラグ１])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K外観画像管理マスタ]
	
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
