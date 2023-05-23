if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_W_DL_S_仕入伝票MF作成2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_W_DL_S_仕入伝票MF作成2]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PS_W_DL_S_仕入伝票MF作成2
	 @varSessionId				varchar(60)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@numPatternCode			numeric(5, 0)
	,@numKigyoCode				numeric(8, 0)
	,@numStartup				numeric(1, 0)
	,@varDateColName			varchar(50)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
	,@varOutputBeginDate		varchar(10)
	,@varProcessStartDateTime	varchar(19)
	,@numChushutsuKubun			numeric(1, 0)
	,@numDenpyoKubun			numeric(1, 0)
	,@numExistsShiiresaki		numeric(1, 0)
	,@numExistsBumon			numeric(1, 0)
	,@numExistsKamoku			numeric(1, 0)
	,@numExistsDaiBunrui		numeric(1, 0)
	,@numExistsChuBunrui		numeric(1, 0)
	,@numShokuzaiCodeKubun		numeric(1, 0)
	,@varShokuzaiCodeFrom		varchar(13)
	,@varShokuzaiCodeTo			varchar(13)
	,@numExistsShokuzaiCode		numeric(1, 0)
	,@varShokuzaiName			varchar(50)
	,@varJishaKanriKoumoku		varchar(50)
	,@varJisshiDateF			varchar(10)
	,@varJisshiDateT			varchar(10)
	,@numTeikyoTimeCode			numeric(8, 0)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PS_W_DL_S_仕入伝票MF作成2]
 *  機能概要    : マスタデータ等をW_DL_S_仕入伝票MFへ設定
 *  引数        : @varSessionId		: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @numPatternCode			: パターンCD
 *              : @numKigyoCode				: 企業CD
 *              : @numStartup				: 起動タイプ（1:仕入実績DL画面起動）
 *              : @varDateColName			: 対象期間項目名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *              : @varOutputBeginDate		: 出力対象開始日
 *              : @varProcessStartDateTime	: 処理開始日時
 *              : @numChushutsuKubun		: 抽出区分
 *              : @numDenpyoKubun			: 伝票区分
 *              : @numExistsShiiresaki		: 抽出条件選択有無（仕入先）
 *              : @numExistsBumon			: 抽出条件選択有無（部門）
 *              : @numExistsKamoku			: 抽出条件選択有無（科目）
 *              : @numExistsDaiBunrui		: 抽出条件選択有無（大分類）
 *              : @numExistsChuBunrui		: 抽出条件選択有無（中分類）
 *              : @numShokuzaiCodeKubun		: 食材コード区分
 *              : @varShokuzaiCodeFrom		: 食材コードFrom
 *              : @varShokuzaiCodeTo		: 食材コードTo
 *              : @numExistsShokuzaiCode	: 抽出条件選択有無（食材CD(複数)）
 *              : @varShokuzaiName			: 食材名称
 *              : @varJishaKanriKoumoku		: 自社管理項目
 *              : @varJisshiDateF			: 実施日From
 *              : @varJisshiDateT			: 実施日To
 *              : @numTeikyoTimeCode		: 提供時間CD
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.6.15   No.16_007 ホンダ開発(#208) 新規作成 by 吉村
 *              : Rev 16.10.7   引数に企業CD追加(レスポンス対応) by 福岡
 *              : Rev 23.5.23   V2A9-98 食の安心情報サービス　リニューアル（s-1162） by 白水
 ************************************************************************/

	-- [M_大分類]
	UPDATE [W_DL_S_仕入伝票MF] SET
		 [大分類名称] = [M_大分類].[大分類名称]
	FROM [M_大分類] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票MF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票MF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票MF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票MF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票MF].[企業CD] = [M_大分類].[企業CD]
	  AND [W_DL_S_仕入伝票MF].[大分類CD] = [M_大分類].[大分類CD]

	-- [M_中分類]
	UPDATE [W_DL_S_仕入伝票MF] SET
		 [中分類名称] = [M_中分類].[中分類名称]
	FROM [M_中分類] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票MF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票MF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票MF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票MF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票MF].[企業CD] = [M_中分類].[企業CD]
	  AND [W_DL_S_仕入伝票MF].[大分類CD] = [M_中分類].[大分類CD]
	  AND [W_DL_S_仕入伝票MF].[中分類CD] = [M_中分類].[中分類CD]

	-- [M_業者企業食材],[M_単位]
	UPDATE [W_DL_S_仕入伝票MF] SET
		 [規格] = [M_業者企業食材].[規格]
		,[単価単位] = [M_単位].[単位名称]
		,[JANCD] = [M_業者企業食材].[JANCD]
	FROM [M_業者企業食材] WITH(NOLOCK)
	LEFT JOIN
		[M_単位] WITH(NOLOCK)
	 ON [M_単位].[単位CD] = [M_業者企業食材].[単価単位]
	WHERE [W_DL_S_仕入伝票MF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票MF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票MF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票MF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票MF].[企業CD] = [M_業者企業食材].[企業CD]
	  AND [W_DL_S_仕入伝票MF].[業者CD] = [M_業者企業食材].[業者CD]
	  AND [W_DL_S_仕入伝票MF].[業者食材CD] = [M_業者企業食材].[業者食材CD]

	-- [MNT_提供時間]
	UPDATE [W_DL_S_仕入伝票MF] SET
		 [提供時間名称] = [MNT_提供時間].[提供時間名称]
	FROM [MNT_提供時間] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票MF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票MF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票MF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票MF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票MF].[企業CD] = [MNT_提供時間].[企業CD]
	  AND [W_DL_S_仕入伝票MF].[提供時間CD] = [MNT_提供時間].[提供時間CD]
	
	IF @@error = 0
	BEGIN
		RETURN 0
	END
	ELSE
	BEGIN
		RETURN -1
	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
