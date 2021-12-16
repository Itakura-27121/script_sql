if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K要注意仕入先商品]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K要注意仕入先商品]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K要注意仕入先商品
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K要注意仕入先商品
 *	機能概要	: WUM_K要注意仕入先商品用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
'*              : Rev 21.12.1 No.275 商品情報検索 要注意仕入先仕様の改修（s-1127） by 川上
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
	-- UM_K要注意仕入先商品
	---------------------------------------------------------
	-- 削除処理
--	DELETE FROM [UM_K要注意仕入先商品] 
--	WHERE [UM_K要注意仕入先商品].[仕入先CD] = @varShiiresakiCd
	TRUNCATE TABLE [UM_K要注意仕入先商品] 
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K要注意仕入先商品]
		([仕入先CD]
		,[商品コード]
		,[予備フラグ1]
		,[会計単位]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([商品コード])
		,dbo.fn_Trim([予備フラグ1])
		,dbo.fn_Trim([会計単位])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K要注意仕入先商品]
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [UM_K要注意仕入先商品]
--		WHERE [UM_K要注意仕入先商品].[仕入先CD] = @varShiiresakiCd
--		  AND [UM_K要注意仕入先商品].[商品コード] = dbo.fn_Trim([WUM_K要注意仕入先商品].[商品コード])
--		  AND [UM_K要注意仕入先商品].[予備フラグ1] = dbo.fn_Trim([WUM_K要注意仕入先商品].[予備フラグ1])
--		  AND [UM_K要注意仕入先商品].[会計単位] = dbo.fn_Trim([WUM_K要注意仕入先商品].[会計単位])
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
