if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K統計マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K統計マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K統計マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K統計マスタ
 *	機能概要	: WUM_K統計マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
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
	-- UM_K統計マスタ
	---------------------------------------------------------
	-- 削除処理
--	DELETE FROM [UM_K統計マスタ] 
--	WHERE [UM_K統計マスタ].[仕入先CD] = @varShiiresakiCd
	TRUNCATE TABLE [UM_K統計マスタ] 
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K統計マスタ]
		([仕入先CD]
		,[統計コード]
		,[統計漢字名称]
		,[統計カナ名称]
		,[予算コード]
		,[統計別商品コード]
		,[統計部門]
		,[使用不可フラグ]
		,[共通レコード登録日]
		,[共通レコード登録時刻]
		,[共通レコード更新日]
		,[共通レコード更新時刻]
		,[共通レコード更新ユーザID]
		,[共通レコード更新プログラムID]
		,[共通レコード更新端末ID]
		,[共通レコード削除フラグ]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([統計コード])
		,dbo.fn_ZTrim([統計漢字名称])
		,dbo.fn_Trim([統計カナ名称])
		,dbo.fn_Trim([予算コード])
		,dbo.fn_Trim([統計別商品コード])
		,dbo.fn_Trim([統計部門])
		,dbo.fn_Trim([使用不可フラグ])
		,dbo.fn_Trim([共通レコード登録日])
		,dbo.fn_Trim([共通レコード登録時刻])
		,dbo.fn_Trim([共通レコード更新日])
		,dbo.fn_Trim([共通レコード更新時刻])
		,dbo.fn_Trim([共通レコード更新ユーザID])
		,dbo.fn_Trim([共通レコード更新プログラムID])
		,dbo.fn_Trim([共通レコード更新端末ID])
		,dbo.fn_Trim([共通レコード削除フラグ])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K統計マスタ]
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [UM_K統計マスタ]
--		WHERE [UM_K統計マスタ].[仕入先CD] = @varShiiresakiCd
--		  AND [UM_K統計マスタ].[統計コード] = dbo.fn_Trim([WUM_K統計マスタ].[統計コード])
--	)
	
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
