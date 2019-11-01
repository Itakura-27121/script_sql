if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K代表JANマスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K代表JANマスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K代表JANマスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K代表JANマスタ
 *	機能概要	: WUM_K代表JANマスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 19.02.04 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 ************************************************************************/
DECLARE @varUserId		varchar(10)		/* 更新ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)		/* 更新日付 */
DECLARE @return_value	int
	
	SET @varUserId='SFP200'
	SET @varUpdateDate=SUBSTRING(@varCreateDate,1,4)+'/'+SUBSTRING(@varCreateDate,5,2)+'/'+SUBSTRING(@varCreateDate,7,2)+' '+SUBSTRING(@varCreateDate,9,2)+':'+SUBSTRING(@varCreateDate,11,2)+':'+SUBSTRING(@varCreateDate,13,2)
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- 削除・登録・変更されたデータについて、代表JANのリンク元JFコードに紐づくJFコードを画像情報更新リストに追加する
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	
	---------------------------------------------------------
	-- WM_画像情報更新リスト
	---------------------------------------------------------
	-- 登録処理
	INSERT INTO [WM_画像情報更新リスト]
		([仕入先CD]
			,[JIコード]
			,[ﾕｰｻﾞID]
			,[更新日付])
	SELECT
		[UM_K商品リンクマスタ].[仕入先CD]
		,[UM_K商品リンクマスタ].[JFコード]
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K代表JANマスタ] WITH(NOLOCK)
	FULL JOIN [UM_K代表JANマスタ] WITH(NOLOCK)
	  ON [UM_K代表JANマスタ].[仕入先CD] = @varShiiresakiCd
	 AND [UM_K代表JANマスタ].[JFコード] = [WUM_K代表JANマスタ].[JFコード]
	INNER JOIN [UM_K商品リンクマスタ] WITH(NOLOCK)
	  ON [UM_K商品リンクマスタ].[仕入先CD] = @varShiiresakiCd
	 AND [UM_K商品リンクマスタ].[リンク元JFコード] = ISNULL([WUM_K代表JANマスタ].[JFコード],[UM_K代表JANマスタ].[JFコード])
	      -- 追加 or 削除 or 予備エリア変更 を抽出
	WHERE ISNULL([WUM_K代表JANマスタ].[予備エリア(8)],'') <> ISNULL([UM_K代表JANマスタ].[予備エリア(8)],'')
	      -- 登録済商品は除外
	  AND NOT EXISTS
		(SELECT * 
		   FROM [WM_画像情報更新リスト] WITH(NOLOCK)
		  WHERE [WM_画像情報更新リスト].[仕入先CD] = [UM_K商品リンクマスタ].[仕入先CD]
			AND [WM_画像情報更新リスト].[JIコード] = [UM_K商品リンクマスタ].[JFコード])
	      -- 優先順１位の画像が存在する場合は抽出対象外（リンク参照不要）
	  AND NOT EXISTS
		(SELECT * 
		   FROM [MNT_DFS画像PATH] WITH(NOLOCK)
		  WHERE [MNT_DFS画像PATH].[仕入先CD] = [UM_K商品リンクマスタ].[仕入先CD]
		    AND [MNT_DFS画像PATH].[JIコード] = [UM_K商品リンクマスタ].[JFコード]
		    AND [MNT_DFS画像PATH].[JIコード] = [MNT_DFS画像PATH].[画像パス取得元JIコード])

	IF @@error <> 0 GOTO Error_RollBack

	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- WK→マスタへデータ取込
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--

	---------------------------------------------------------
	-- UM_K代表JANマスタ
	---------------------------------------------------------
	-- 削除処理
	TRUNCATE TABLE [UM_K代表JANマスタ] 
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K代表JANマスタ]
		([仕入先CD]
		,[JFコード]
		,[共通商品コード]
		,[予備エリア(8)])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([JFコード])
		,dbo.fn_Trim([共通商品コード])
		,dbo.fn_Trim([予備エリア(8)])
	FROM [WUM_K代表JANマスタ]
	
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
