if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K商品マスタSPスペック属性部]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K商品マスタSPスペック属性部]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PWUM_K商品マスタSPスペック属性部
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K商品マスタSPスペック属性部
 *	機能概要	: WUM_K商品マスタSPスペック属性部用のﾌﾟﾛｼｰｼﾞｬ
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
	-- UM_K商品マスタSPスペック属性部
	---------------------------------------------------------
	-- 削除処理
--	DELETE FROM [UM_K商品マスタSPスペック属性部] 
--	WHERE [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
	TRUNCATE TABLE [UM_K商品マスタSPスペック属性部]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K商品マスタSPスペック属性部]
		([仕入先CD]
		,[JIコード]
		,[ＳＰスペックコード]
		,[作成日]
		,[作成時刻]
		,[予備フラグ１]
		,[予備フラグ２]
		,[予備フラグ３]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([JIコード])
		,dbo.fn_Trim([ＳＰスペックコード])
		,dbo.fn_Trim([作成日])
		,dbo.fn_Trim([作成時刻])
		,dbo.fn_Trim([予備フラグ１])
		,dbo.fn_Trim([予備フラグ２])
		,dbo.fn_Trim([予備フラグ３])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K商品マスタSPスペック属性部]
	WHERE dbo.fn_Trim([ＳＰスペックコード])<>'*****'
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [UM_K商品マスタSPスペック属性部]
--		WHERE [UM_K商品マスタSPスペック属性部].[仕入先CD] = @varShiiresakiCd
--		  AND [UM_K商品マスタSPスペック属性部].[JIコード] = dbo.fn_Trim([WUM_K商品マスタSPスペック属性部].[JIコード])
--		  AND [UM_K商品マスタSPスペック属性部].[ＳＰスペックコード] = dbo.fn_Trim([WUM_K商品マスタSPスペック属性部].[ＳＰスペックコード])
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
