if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_W_DL_S_仕入伝票MF作成3_EatAnd]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_W_DL_S_仕入伝票MF作成3_EatAnd]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PS_W_DL_S_仕入伝票MF作成3_EatAnd
	 @varSessionId				varchar(20)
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
 *  オブジェクト: [PS_W_DL_S_仕入伝票MF作成3_EatAnd]
 *  機能概要    : S_売上伝票MFのデータをW_DL_S_売上伝票MFへ登録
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
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_S_売上伝票MF]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	AND [パターンCD] = @numPatternCode
	
	INSERT INTO [W_DL_S_売上伝票MF]
	(
		 [SESSIONID]
		,[作成日時]
		,[サーバー名]
		,[パターンCD]
		,[企業CD]
		,[企業伝票番号]
		,[行番号]
		,[出荷数量]
		,[売上数量]
		,[店舗売上単価]
		,[店舗売上金額]
		,[売上単価]
		,[売上金額]
		,[摘要CD]
		,[摘要文言]
	)
	SELECT
		 [W_DL_S_仕入伝票MF].[SESSIONID]
		,[W_DL_S_仕入伝票MF].[作成日時]
		,[W_DL_S_仕入伝票MF].[サーバー名]
		,[W_DL_S_仕入伝票MF].[パターンCD]
		,[S_売上伝票MF].[企業CD]
		,[S_売上伝票MF].[企業伝票番号]
		,[S_売上伝票MF].[行番号]
		,[S_売上伝票MF].[出荷数量]
		,[S_売上伝票MF].[売上数量]
		,[S_売上伝票MF].[店舗売上単価]
		,[S_売上伝票MF].[店舗売上金額]
		,[S_売上伝票MF].[売上単価]
		,[S_売上伝票MF].[売上金額]
		,[S_売上伝票MF].[摘要CD]
		,[S_売上伝票MF].[摘要文言]
	FROM [S_売上伝票MF] WITH(NOLOCK)
	INNER JOIN
		[W_DL_S_仕入伝票MF] WITH(NOLOCK)
	 ON [W_DL_S_仕入伝票MF].[企業CD] = [S_売上伝票MF].[企業CD]
	AND [W_DL_S_仕入伝票MF].[企業伝票番号] = [S_売上伝票MF].[企業伝票番号]
	AND [W_DL_S_仕入伝票MF].[行番号] = [S_売上伝票MF].[行番号]
	WHERE
		[W_DL_S_仕入伝票MF].[SESSIONID] = @varSessionId
	AND [W_DL_S_仕入伝票MF].[作成日時] = @varCreateDate
	AND [W_DL_S_仕入伝票MF].[サーバー名] = @varServerName
	AND [W_DL_S_仕入伝票MF].[パターンCD] = @numPatternCode
	
	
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
