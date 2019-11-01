if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K商品マスタ会計単位別属性部]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K商品マスタ会計単位別属性部]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K商品マスタ会計単位別属性部
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K商品マスタ会計単位別属性部
 *	機能概要	: WUM_K商品マスタ会計単位別属性部用のﾌﾟﾛｼｰｼﾞｬ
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
	-- UM_K商品マスタ会計単位別属性部
	---------------------------------------------------------
	-- 更新処理
	UPDATE [UM_K商品マスタ会計単位別属性部]
	SET
		 [国分商品コード] = [WUM_K商品マスタ会計単位別属性部].[国分商品コード]
		,[会計単位商品部門] = [WUM_K商品マスタ会計単位別属性部].[会計単位商品部門]
		,[ローカル統計コード] = [WUM_K商品マスタ会計単位別属性部].[ローカル統計コード]
		,[反転集計サイン] = [WUM_K商品マスタ会計単位別属性部].[反転集計サイン]
		,[サイト日数] = [WUM_K商品マスタ会計単位別属性部].[サイト日数]
		,[プログラムID] = [WUM_K商品マスタ会計単位別属性部].[プログラムID]
		,[入力担当者ID] = [WUM_K商品マスタ会計単位別属性部].[入力担当者ID]
		,[入力端末ID] = [WUM_K商品マスタ会計単位別属性部].[入力端末ID]
		,[作成日] = [WUM_K商品マスタ会計単位別属性部].[作成日]
		,[作成時刻] = [WUM_K商品マスタ会計単位別属性部].[作成時刻]
		,[更新日] = [WUM_K商品マスタ会計単位別属性部].[更新日]
		,[更新時刻] = [WUM_K商品マスタ会計単位別属性部].[更新時刻]
		,[削除フラグ] = [WUM_K商品マスタ会計単位別属性部].[削除フラグ]
		,[ログレコード番号] = [WUM_K商品マスタ会計単位別属性部].[ログレコード番号]
		,[ログ引数１] = [WUM_K商品マスタ会計単位別属性部].[ログ引数１]
		,[ログ引数２] = [WUM_K商品マスタ会計単位別属性部].[ログ引数２]
		,[ログ引数３] = [WUM_K商品マスタ会計単位別属性部].[ログ引数３]
		,[ログ引数４] = [WUM_K商品マスタ会計単位別属性部].[ログ引数４]
		,[ログ引数５] = [WUM_K商品マスタ会計単位別属性部].[ログ引数５]
		,[ログ引数６] = [WUM_K商品マスタ会計単位別属性部].[ログ引数６]
		,[ログ引数７] = [WUM_K商品マスタ会計単位別属性部].[ログ引数７]
		,[予備フラグ１] = [WUM_K商品マスタ会計単位別属性部].[予備フラグ１]
		,[予備フラグ２] = [WUM_K商品マスタ会計単位別属性部].[予備フラグ２]
		,[予備フラグ３] = [WUM_K商品マスタ会計単位別属性部].[予備フラグ３]
		,[ﾕｰｻﾞID] = @varUserId
		,[更新日付] = @varUpdateDate
	FROM [WUM_K商品マスタ会計単位別属性部]
	WHERE [UM_K商品マスタ会計単位別属性部].[仕入先CD] = @varShiiresakiCd
	  AND [UM_K商品マスタ会計単位別属性部].[JIコード] = [WUM_K商品マスタ会計単位別属性部].[JIコード]
	  AND [UM_K商品マスタ会計単位別属性部].[会計単位] = [WUM_K商品マスタ会計単位別属性部].[会計単位]
	  AND [WUM_K商品マスタ会計単位別属性部].[PROCESSID] = @varProcessId
	  AND [WUM_K商品マスタ会計単位別属性部].[作成日時] = @varCreateDate
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K商品マスタ会計単位別属性部]
		([仕入先CD]
		,[JIコード]
		,[会計単位]
		,[国分商品コード]
		,[会計単位商品部門]
		,[ローカル統計コード]
		,[反転集計サイン]
		,[サイト日数]
		,[プログラムID]
		,[入力担当者ID]
		,[入力端末ID]
		,[作成日]
		,[作成時刻]
		,[更新日]
		,[更新時刻]
		,[削除フラグ]
		,[ログレコード番号]
		,[ログ引数１]
		,[ログ引数２]
		,[ログ引数３]
		,[ログ引数４]
		,[ログ引数５]
		,[ログ引数６]
		,[ログ引数７]
		,[予備フラグ１]
		,[予備フラグ２]
		,[予備フラグ３]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,[JIコード]
		,[会計単位]
		,[国分商品コード]
		,[会計単位商品部門]
		,[ローカル統計コード]
		,[反転集計サイン]
		,[サイト日数]
		,[プログラムID]
		,[入力担当者ID]
		,[入力端末ID]
		,[作成日]
		,[作成時刻]
		,[更新日]
		,[更新時刻]
		,[削除フラグ]
		,[ログレコード番号]
		,[ログ引数１]
		,[ログ引数２]
		,[ログ引数３]
		,[ログ引数４]
		,[ログ引数５]
		,[ログ引数６]
		,[ログ引数７]
		,[予備フラグ１]
		,[予備フラグ２]
		,[予備フラグ３]
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K商品マスタ会計単位別属性部]
	WHERE [WUM_K商品マスタ会計単位別属性部].[PROCESSID] = @varProcessId
	  AND [WUM_K商品マスタ会計単位別属性部].[作成日時] = @varCreateDate
	  AND NOT EXISTS (
		SELECT 'X' FROM [UM_K商品マスタ会計単位別属性部]
		WHERE [UM_K商品マスタ会計単位別属性部].[仕入先CD] = @varShiiresakiCd
		  AND [UM_K商品マスタ会計単位別属性部].[JIコード] = [WUM_K商品マスタ会計単位別属性部].[JIコード]
		  AND [UM_K商品マスタ会計単位別属性部].[会計単位] = [WUM_K商品マスタ会計単位別属性部].[会計単位]
	)
	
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
