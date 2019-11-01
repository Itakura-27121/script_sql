if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_画像情報取込]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_画像情報取込]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PM_画像情報取込
	 @varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_画像情報取込
 *	機能概要	: JIIデータ取り込み（SFP250)用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: PROCESSID
 *				: varCreateDate		: 作成日時
 *	備考		: 
 *	更新履歴	: Rev 13.10.24 新規作成 by tamura
 ************************************************************************/
DECLARE @varUserId		varchar(10)		/* 更新ﾕｰｻﾞID */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @return_value	int
	
	SET @varUserId='SFP250'
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	
	--BEGIN TRANSACTION	/* トランザクション */
	
	
	SELECT * FROM [WM_画像情報更新リスト] WITH(TABLOCK, UPDLOCK)
	WHERE [WM_画像情報更新リスト].[仕入先CD] = @varShiiresakiCd
	AND EXISTS 
	(SELECT * FROM [MNT_DFS画像PATH] WITH(NOLOCK)
		WHERE [MNT_DFS画像PATH].[仕入先CD] = [WM_画像情報更新リスト].[仕入先CD]
		AND   [MNT_DFS画像PATH].[JIコード] = [WM_画像情報更新リスト].[JIコード]
	)
	
	IF @@error <> 0 GOTO Error_RollBack
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- MNT_DFS画像PATH 削除
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	DELETE FROM [MNT_DFS画像PATH]
	WHERE [MNT_DFS画像PATH].[仕入先CD] = @varShiiresakiCd
	AND EXISTS 
	(SELECT * FROM [WM_画像情報更新リスト]
		WHERE [WM_画像情報更新リスト].[仕入先CD] = [MNT_DFS画像PATH].[仕入先CD]
		AND   [WM_画像情報更新リスト].[JIコード] = [MNT_DFS画像PATH].[JIコード]
	)	
	
	IF @@error <> 0 GOTO Error_RollBack
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- MNT_DFS画像PATH 登録
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	INSERT INTO  MNT_DFS画像PATH
	([仕入先CD]
	,[JIコード]
	,[画像保存path]
	,[ﾕｰｻﾞID]
	,[更新日付]
	)
	SELECT 
	@varShiiresakiCd
	,[WM_画像情報更新リスト].[JIコード]
	,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN  
		CASE WHEN ([M_DFS商品情報_基本].[メーカーコード] IS NULL OR [M_DFS商品情報_基本].[共通商品コード] IS NULL OR [M_DFS商品情報_基本].[メーカープライベートコード] IS NULL) THEN
			''
		ELSE
			'GAIKAN2\' + [M_DFS商品情報_基本].[メーカーコード] + '^' + [M_DFS商品情報_基本].[共通商品コード] + '^' + (CASE WHEN [M_DFS商品情報_基本].[メーカープライベートコード] <> '' THEN [M_DFS商品情報_基本].[メーカープライベートコード] ELSE '0000000000000' END) + '^G01.jpg'
		END
	ELSE
		CASE WHEN [UM_K商品マスタ基本属性部].[画像保存サイン] = '1' THEN
			[UM_K商品マスタ基本属性部].[画像保存path] + '_01.jpg'
		WHEN  [UM_K商品マスタ基本属性部].[画像保存サイン] = '0' AND [UM_K外観画像管理マスタ].[ＪＡＮコード] IS NOT NULL THEN
			[UM_K外観画像管理マスタ].[画像保存path] + '_01.jpg'
		ELSE
			CASE WHEN [UM_K商品マスタ営業用属性部].[予備フラグ（４）] = '1' THEN
				'needlessness.jpg'
			ELSE
				CASE WHEN ([M_DFS商品情報_基本].[メーカーコード] IS NULL OR [M_DFS商品情報_基本].[共通商品コード] IS NULL OR [M_DFS商品情報_基本].[メーカープライベートコード] IS NULL) THEN
					''
				ELSE		
					'GAIKAN2\' + [M_DFS商品情報_基本].[メーカーコード] + '^' + [M_DFS商品情報_基本].[共通商品コード] + '^' + (CASE WHEN [M_DFS商品情報_基本].[メーカープライベートコード] <> '' THEN [M_DFS商品情報_基本].[メーカープライベートコード] ELSE '0000000000000' END) + '^G01.jpg'
				END
			END
		END
	END
	,@varUserId
	,@varSysDate
	
	FROM [WM_画像情報更新リスト]
	LEFT JOIN [UM_K商品マスタ基本属性部] WITH(NOLOCK)
	ON [WM_画像情報更新リスト].[JIコード] = [UM_K商品マスタ基本属性部].[JIコード]
	AND [UM_K商品マスタ基本属性部].[仕入先CD] = @varShiiresakiCd
	LEFT JOIN [UM_K商品マスタ営業用属性部] WITH(NOLOCK)
	ON [WM_画像情報更新リスト].[JIコード] = [UM_K商品マスタ営業用属性部].[JIコード]
	AND [UM_K商品マスタ営業用属性部].[仕入先CD] = @varShiiresakiCd
	LEFT JOIN [UM_K外観画像管理マスタ] WITH(NOLOCK)
	ON (CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[ＪＡＮコード],'') = '' OR [UM_K商品マスタ基本属性部].[ＪＡＮなし区分] = '1' OR [UM_K商品マスタ基本属性部].[ＪＡＮコード] = '0000000000000') THEN [UM_K商品マスタ基本属性部].[メーカーコード] + [UM_K商品マスタ基本属性部].[国分商品コード]  ELSE [UM_K商品マスタ基本属性部].[ＪＡＮコード] END) = [UM_K外観画像管理マスタ].[ＪＡＮコード]
	LEFT JOIN [M_DFS商品情報_基本] WITH(NOLOCK)
	ON [WM_画像情報更新リスト].[JIコード] = [M_DFS商品情報_基本].[JIコード]

	
	WHERE [WM_画像情報更新リスト].[仕入先CD] = @varShiiresakiCd
	 
	IF @@error <> 0 GOTO Error_RollBack
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- WM_画像情報更新リスト 削除
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	DELETE FROM [WM_画像情報更新リスト]
	WHERE [WM_画像情報更新リスト].[仕入先CD] = @varShiiresakiCd
	
	IF @@error <> 0 GOTO Error_RollBack

	--COMMIT TRANSACTION		/* コミット */
	RETURN 0

/* エラー時処理 */
Error_RollBack:
	--ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 99

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
