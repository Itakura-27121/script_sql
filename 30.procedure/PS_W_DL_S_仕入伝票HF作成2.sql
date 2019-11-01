if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_W_DL_S_仕入伝票HF作成2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_W_DL_S_仕入伝票HF作成2]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PS_W_DL_S_仕入伝票HF作成2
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
 *  オブジェクト: [PS_W_DL_S_仕入伝票HF作成2]
 *  機能概要    : マスタデータ等をW_DL_S_仕入伝票HFへ設定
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
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 
 *  更新履歴    : Rev 16.6.15   No.16_007 ホンダ開発(#208) 新規作成 by 吉村
 *			    : Rev 16.9.28   バグ修正 by 吉村
 *              : Rev 16.10.7   引数に企業CD追加(レスポンス対応) by 福岡
 ************************************************************************/

	-- [M_企業]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [企業名称] = [M_企業].[企業名称]
	FROM [M_企業] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_企業].[企業CD]

	-- [M_店舗],[M_地区],[M_業態]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [店舗名称] = [M_店舗].[店舗名称]
		,[地区CD] = [M_地区].[地区CD]
		,[地区名称] = [M_地区].[地区名称]
		,[業態CD] = [M_業態].[業態CD]
		,[業態名称] = [M_業態].[業態名称]
	FROM [M_店舗] WITH(NOLOCK)
	LEFT JOIN
		[M_地区] WITH(NOLOCK)
	 ON [M_地区].[企業CD] = [M_店舗].[企業CD]
	AND [M_地区].[地区CD] = [M_店舗].[地区CD]
	LEFT JOIN
		[M_業態] WITH(NOLOCK)
	 ON [M_業態].[企業CD] = [M_店舗].[企業CD]
	AND [M_業態].[業態CD] = [M_店舗].[業態CD]
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_店舗].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[店舗CD] = [M_店舗].[店舗CD]

	-- [M_部門]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [部門名称] = IsNull([M_部門].[部門名称],'')
	FROM [M_部門] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_部門].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[店舗CD] = [M_部門].[店舗CD]
	  AND [W_DL_S_仕入伝票HF].[部門CD] = [M_部門].[部門CD]

	-- [M_仕入先]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [仕入先略称] = [M_仕入先].[仕入先略称]
	FROM [M_仕入先] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[仕入先CD] = [M_仕入先].[仕入先CD]

	-- [M_企業仕入先]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [自社仕入先CD] = [M_企業仕入先].[自社仕入先CD]
		,[自社仕入先略称] = [M_企業仕入先].[仕入先略称]
	FROM [M_企業仕入先] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_企業仕入先].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[仕入先CD] = [M_企業仕入先].[仕入先CD]

	-- [M_仕入先営業所]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [仕入先営業所CD] = [M_仕入先営業所].[営業所CD]
		,[仕入先営業所名称] = [M_仕入先営業所].[営業所名称]
	FROM [M_仕入先営業所] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[仕入先CD] = [M_仕入先営業所].[仕入先CD]
	  AND [W_DL_S_仕入伝票HF].[仕入先営業所CD] = [M_仕入先営業所].[営業所CD]

	-- [M_科目]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [科目名称] = [M_科目].[科目名称]
	FROM [M_科目] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_科目].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[科目CD] = [M_科目].[科目CD]

	-- [M_納品先]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [納品先CD] = [M_納品先].[納品先CD]
		,[納品先名称] = [M_納品先].[納品先名称]
		,[納品先住所] = [M_納品先].[納品先住所]
	FROM [M_納品先部門関連付け] WITH(NOLOCK)
	LEFT JOIN
		[M_納品先] WITH(NOLOCK)
	 ON [M_納品先].[企業CD] = [M_納品先部門関連付け].[企業CD]
	AND [M_納品先].[納品先CD] = [M_納品先部門関連付け].[納品先CD]
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_納品先部門関連付け].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[店舗CD] = [M_納品先部門関連付け].[店舗CD]
	  AND [W_DL_S_仕入伝票HF].[部門CD] = [M_納品先部門関連付け].[部門CD]

	-- [S_仕入伝票ｻﾌﾞHF]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [配送ﾊﾟﾀｰﾝCD] = [S_仕入伝票ｻﾌﾞHF].[配送ﾊﾟﾀｰﾝCD]
		,[配送ﾊﾟﾀｰﾝ名称] = CASE WHEN [S_仕入伝票ｻﾌﾞHF].[配送ﾊﾟﾀｰﾝCD] = 0 THEN '基本配送' ELSE '' END
	FROM [S_仕入伝票ｻﾌﾞHF] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [S_仕入伝票ｻﾌﾞHF].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[企業伝票番号] = [S_仕入伝票ｻﾌﾞHF].[企業伝票番号]

	-- [M_仕入先配送ﾊﾟﾀｰﾝ]
	UPDATE [W_DL_S_仕入伝票HF] SET
		 [配送ﾊﾟﾀｰﾝ名称] = CASE WHEN [W_DL_S_仕入伝票HF].[配送ﾊﾟﾀｰﾝCD] = 0 THEN '基本配送' ELSE ISNULL([M_仕入先配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝ名称],'') END
	FROM [M_仕入先配送ﾊﾟﾀｰﾝ] WITH(NOLOCK)
	WHERE [W_DL_S_仕入伝票HF].[SESSIONID] = @varSessionId
	  AND [W_DL_S_仕入伝票HF].[作成日時] = @varCreateDate
	  AND [W_DL_S_仕入伝票HF].[サーバー名] = @varServerName
	  AND [W_DL_S_仕入伝票HF].[パターンCD] = @numPatternCode
	  AND [W_DL_S_仕入伝票HF].[企業CD] = [M_仕入先配送ﾊﾟﾀｰﾝ].[企業CD]
	  AND [W_DL_S_仕入伝票HF].[仕入先CD] = [M_仕入先配送ﾊﾟﾀｰﾝ].[仕入先CD]
	  AND [W_DL_S_仕入伝票HF].[配送ﾊﾟﾀｰﾝCD] = [M_仕入先配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]
	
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
