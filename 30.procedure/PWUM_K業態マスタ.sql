if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K業態マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K業態マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K業態マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K業態マスタ
 *	機能概要	: WUM_K業態マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: ストアド内でのトランザクションは行わない（ストアド自体の時間切れ対策）
 *	更新履歴	: Rev 12.11.21 新規作成 by 山村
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
	-- UM_K業態マスタ
	---------------------------------------------------------
	-- 削除処理
--	DELETE FROM [UM_K業態マスタ] 
--	WHERE [UM_K業態マスタ].[仕入先CD] = @varShiiresakiCd
	TRUNCATE TABLE [UM_K業態マスタ]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K業態マスタ]
		([仕入先CD]
		,[業態コード]
		,[業態名]
		,[業態大コード]
		,[対象チャネル（会員店区分）]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([業態コード])
		,dbo.fn_Trim([業態名])
		,dbo.fn_Trim([業態大コード])
		,dbo.fn_Trim([対象チャネル（会員店区分）])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K業態マスタ]
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [UM_K業態マスタ]
--		WHERE [UM_K業態マスタ].[仕入先CD] = @varShiiresakiCd
--		  AND [UM_K業態マスタ].[業態] = dbo.fn_Trim([WUM_K業態マスタ].[業態])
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
