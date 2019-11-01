if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_Kカテゴリマスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_Kカテゴリマスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_Kカテゴリマスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_Kカテゴリマスタ
 *	機能概要	: WUM_Kカテゴリマスタ用のﾌﾟﾛｼｰｼﾞｬ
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
	-- MNT_DFS商品カテゴリ
	---------------------------------------------------------
	-- 削除処理
	TRUNCATE TABLE [MNT_DFS商品カテゴリ]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [MNT_DFS商品カテゴリ]
		([レコード種別]
		,[カテゴリコード_大]
		,[カテゴリコード_中]
		,[カテゴリコード_小]
		,[分類名称]
		,[該当商品群]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 dbo.fn_Trim([レコード種類])
		,dbo.fn_Trim([カテゴリーコード大])
		,dbo.fn_Trim([カテゴリーコード中])
		,dbo.fn_Trim([カテゴリーコード小])
		,dbo.fn_ZTrim([分類名称])
		,''
		,@varUserId
		,@varUpdateDate
	FROM [WUM_Kカテゴリマスタ]
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [MNT_DFS商品カテゴリ]
--		WHERE [MNT_DFS商品カテゴリ].[レコード種類] = dbo.fn_Trim([WUM_Kカテゴリマスタ].[レコード種類])
--		  AND [MNT_DFS商品カテゴリ].[カテゴリコード_大] = dbo.fn_Trim([WUM_Kカテゴリマスタ].[カテゴリーコード大])
--		  AND [MNT_DFS商品カテゴリ].[カテゴリコード_中] = dbo.fn_Trim([WUM_Kカテゴリマスタ].[カテゴリーコード中])
--		  AND [MNT_DFS商品カテゴリ].[カテゴリコード_小] = dbo.fn_Trim([WUM_Kカテゴリマスタ].[カテゴリーコード小])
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
