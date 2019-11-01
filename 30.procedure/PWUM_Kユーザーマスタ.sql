if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_Kユーザーマスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_Kユーザーマスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_Kユーザーマスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_Kユーザーマスタ
 *	機能概要	: WUM_Kユーザーマスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: "[aspitdbdev2008].[aspit]."とべた書きしている箇所がある
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *	更新履歴	: Rev 12.11.26 項目追加に伴う修正 by 山村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
'*              : Rev 13.8.8   国分ｸﾞﾙｰﾌﾟ外表示対応 by tamura
 ************************************************************************/
DECLARE @varRiyoshaKbn		int				/* 利用者区分 */
DECLARE @varUserId			varchar(8)		/* ﾕｰｻﾞID */
DECLARE @varGroupOutUserId	varchar(8)		/* 国分ｸﾞﾙｰﾌﾟ外 ﾕｰｻﾞID */
DECLARE @varUpdUserId		varchar(10)		/* 更新ﾕｰｻﾞID */
DECLARE @varUpdateDate		varchar(19)		/* 更新日付 */
DECLARE @varGroupOut		int				/* 国分ｸﾞﾙｰﾌﾟ外 予備エリア１設定値用*/
DECLARE @return_value		int
	
	SET @varRiyoshaKbn=2
	SET @varUserId='kokubSSO'
	SET @varGroupOutUserId='KGOSSO'
	SET @varUpdUserId='SFP200'
	SET @varUpdateDate=SUBSTRING(@varCreateDate,1,4)+'/'+SUBSTRING(@varCreateDate,5,2)+'/'+SUBSTRING(@varCreateDate,7,2)+' '+SUBSTRING(@varCreateDate,9,2)+':'+SUBSTRING(@varCreateDate,11,2)+':'+SUBSTRING(@varCreateDate,13,2)
	SET @varGroupOut=1
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- WK→マスタへデータ取込
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	
	---------------------------------------------------------
	-- UM_Kユーザーマスタ
	---------------------------------------------------------
	-- 削除処理
--	DELETE FROM [UM_Kユーザーマスタ] 
--	WHERE [UM_Kユーザーマスタ].[仕入先CD] = @varShiiresakiCd
	TRUNCATE TABLE [UM_Kユーザーマスタ]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_Kユーザーマスタ]
		([仕入先CD]
		,[ユーザーID]
		,[社員氏名漢字（姓）]
		,[社員氏名漢字（名）]
		,[社員氏名半角カナ（姓）]
		,[社員氏名半角カナ（名）]
		,[パスワード]
		,[会計単位]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([ユーザーID])
		,dbo.fn_Trim([社員氏名漢字（姓）])
		,dbo.fn_Trim([社員氏名漢字（名）])
		,dbo.fn_Trim([社員氏名半角カナ（姓）])
		,dbo.fn_Trim([社員氏名半角カナ（名）])
		,dbo.fn_Trim([パスワード])
		,dbo.fn_Trim([会計単位])
		,@varUpdUserId
		,@varUpdateDate
	FROM [WUM_Kユーザーマスタ]
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [UM_Kユーザーマスタ]
--		WHERE [UM_Kユーザーマスタ].[仕入先CD] = @varShiiresakiCd
--		  AND [UM_Kユーザーマスタ].[ユーザーID] = dbo.fn_Trim([WUM_Kユーザーマスタ].[ユーザーID])
--	)
	
	IF @@error <> 0 GOTO Error_RollBack
	
	DELETE FROM [aspitdbdev2008].[aspit].[dbo].[MT_環境設定_SSOﾕｰｻﾞ変換]
	WHERE [利用者区分]=@varRiyoshaKbn
	AND [企業CD]=@varShiiresakiCd
	
	IF @@error <> 0 GOTO Error_RollBack
	
	---------------------------------------------------------
	-- MT_環境設定_SSOﾕｰｻﾞ変換
	---------------------------------------------------------
	INSERT INTO [aspitdbdev2008].[aspit].[dbo].[MT_環境設定_SSOﾕｰｻﾞ変換]
		([利用者区分]
		,[企業CD]
		,[ﾕｰｻﾞID]
		,[POSTﾕｰｻﾞID]
		,[更新ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varRiyoshaKbn
		,@varShiiresakiCd
--		,@varUserId
		,CASE WHEN UM_K会計単位マスタ.予備エリア１ = @varGroupOut THEN @varGroupOutUserId ELSE @varUserId END
		,[ユーザーID]
		,@varUpdUserId
		,@varUpdateDate
	FROM [WUM_Kユーザーマスタ]
	LEFT JOIN [UM_K会計単位マスタ]
	ON  [UM_K会計単位マスタ].[仕入先CD] = @varShiiresakiCd
	AND [UM_K会計単位マスタ].[会計単位] = [WUM_Kユーザーマスタ].[会計単位]
--	WHERE NOT EXISTS
--		(SELECT 'X' FROM [aspitdbdev2008].[aspit].[dbo].[MT_環境設定_SSOﾕｰｻﾞ変換]
--		 WHERE [利用者区分]=@varRiyoshaKbn
--		   AND [企業CD]=@varShiiresakiCd
--		   AND [POSTﾕｰｻﾞID]=[WUM_Kユーザーマスタ].[ユーザーID]
--		)
	
	IF @@error <> 0 GOTO Error_RollBack

	---------------------------------------------------------
	-- MT_環境設定_SSOﾕｰｻﾞ変換
	---------------------------------------------------------
	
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
