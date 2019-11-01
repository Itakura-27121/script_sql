if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_仕入集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_仕入集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_仕入集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_仕入集計作成1]
 *  機能概要    : S_仕入伝票HFのデータを集計してW_DL_仕入集計へ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 18.8.8   No.18_034 売上データダウンロード項目追加の件②(s-853) INSERT処理を年月日ごとのカーソルによるループ処理へ修正 by 藤本
 ************************************************************************/
 DECLARE @TaishoDate VARCHAR(10)
	
	-- 事前削除
	DELETE FROM [W_DL_仕入集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	
	--年月日カーソル準備
	DECLARE DateCursor CURSOR FOR
        SELECT 年月日
	      FROM W_DL_抽出対象企業店舗年月日
	     WHERE [SESSIONID] = @varSessionId
	       AND [作成日時] = @varCreateDate
	       AND [サーバー名] = @varServerName
		GROUP BY 年月日
	
	OPEN DateCursor

	FETCH NEXT FROM DateCursor
    INTO @TaishoDate;

	WHILE @@FETCH_STATUS = 0
	BEGIN

		-- SQL発行
		INSERT INTO [W_DL_仕入集計]
		(
			 [SESSIONID]
			,[作成日時]
			,[サーバー名]
			,[企業CD]
			,[店舗CD]
			,[精算仕入日]
			,[経費科目店舗伝票合計金額]
			,[経費科目店舗伝票外税対象金額]
			,[経費科目店舗伝票外税消費税金額]
			,[経費科目伝票合計金額]
			,[経費科目伝票外税対象金額]
			,[経費科目伝票外税消費税金額]
			,[仕入科目店舗伝票合計金額]
			,[仕入科目店舗伝票外税対象金額]
			,[仕入科目店舗伝票外税消費税金額]
			,[仕入科目伝票合計金額]
			,[仕入科目伝票外税対象金額]
			,[仕入科目伝票外税消費税金額]
		)
		SELECT
			 [W_DL_抽出対象企業店舗年月日].[SESSIONID]
			,[W_DL_抽出対象企業店舗年月日].[作成日時]
			,[W_DL_抽出対象企業店舗年月日].[サーバー名]
			,[W_DL_抽出対象企業店舗年月日].[企業CD]
			,[W_DL_抽出対象企業店舗年月日].[店舗CD]
			,[W_DL_抽出対象企業店舗年月日].[年月日] AS [精算仕入日]
			,仕入集計.経費科目店舗伝票合計金額
			,仕入集計.経費科目店舗伝票外税対象金額
			,仕入集計.経費科目店舗伝票外税消費税金額
			,仕入集計.経費科目伝票合計金額
			,仕入集計.経費科目伝票外税対象金額
			,仕入集計.経費科目伝票外税消費税金額
			,仕入集計.仕入科目店舗伝票合計金額
			,仕入集計.仕入科目店舗伝票外税対象金額
			,仕入集計.仕入科目店舗伝票外税消費税金額
			,仕入集計.仕入科目伝票合計金額
			,仕入集計.仕入科目伝票外税対象金額
			,仕入集計.仕入科目伝票外税消費税金額
		 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
		 LEFT JOIN
		 (SELECT
			 [S_仕入伝票HF].[企業CD]
			,[S_仕入伝票HF].[店舗CD]
			,[S_仕入伝票HF].[精算仕入日]
			,SUM(CASE WHEN [M_科目].[経費区分] = 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[店舗伝票合計金額] ELSE 0 END) AS 経費科目店舗伝票合計金額
			,SUM(CASE WHEN [M_科目].[経費区分] = 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[店舗伝票外税対象金額] ELSE 0 END) AS 経費科目店舗伝票外税対象金額
			,SUM(CASE WHEN [M_科目].[経費区分] = 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[店舗伝票外税消費税金額] ELSE 0 END) AS 経費科目店舗伝票外税消費税金額
			,SUM(CASE WHEN [M_科目].[経費区分] = 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[伝票合計金額] ELSE 0 END) AS 経費科目伝票合計金額
			,SUM(CASE WHEN [M_科目].[経費区分] = 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[伝票外税対象金額] ELSE 0 END) AS 経費科目伝票外税対象金額
			,SUM(CASE WHEN [M_科目].[経費区分] = 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[伝票外税消費税金額] ELSE 0 END) AS 経費科目伝票外税消費税金額
			,SUM(CASE WHEN [M_科目].[経費区分] <> 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[店舗伝票合計金額] ELSE 0 END) AS 仕入科目店舗伝票合計金額
			,SUM(CASE WHEN [M_科目].[経費区分] <> 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[店舗伝票外税対象金額] ELSE 0 END) AS 仕入科目店舗伝票外税対象金額
			,SUM(CASE WHEN [M_科目].[経費区分] <> 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[店舗伝票外税消費税金額] ELSE 0 END) AS 仕入科目店舗伝票外税消費税金額
			,SUM(CASE WHEN [M_科目].[経費区分] <> 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[伝票合計金額] ELSE 0 END) AS 仕入科目伝票合計金額
			,SUM(CASE WHEN [M_科目].[経費区分] <> 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[伝票外税対象金額] ELSE 0 END) AS 仕入科目伝票外税対象金額
			,SUM(CASE WHEN [M_科目].[経費区分] <> 1 THEN (CASE WHEN [S_仕入伝票HF].[伝票区分]=1 THEN -1 ELSE 1 END) * [S_仕入伝票HF].[伝票外税消費税金額] ELSE 0 END) AS 仕入科目伝票外税消費税金額
		  FROM [S_仕入伝票HF] WITH(NOLOCK)
		  LEFT JOIN [M_科目] WITH(NOLOCK)
		  ON [M_科目].[企業CD] = [S_仕入伝票HF].[企業CD]
		  AND [M_科目].[科目CD] = [S_仕入伝票HF].[科目CD]
		  WHERE [S_仕入伝票HF].[精算仕入日] = @TaishoDate
		  GROUP BY
			 [S_仕入伝票HF].[企業CD]
			,[S_仕入伝票HF].[店舗CD]
			,[S_仕入伝票HF].[精算仕入日]
		 )
		  AS 仕入集計
		  ON 仕入集計.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
		 AND 仕入集計.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
		 AND 仕入集計.[精算仕入日] = [W_DL_抽出対象企業店舗年月日].[年月日]
		 WHERE [W_DL_抽出対象企業店舗年月日].[SESSIONID] = @varSessionId
		   AND [W_DL_抽出対象企業店舗年月日].[作成日時] = @varCreateDate
		   AND [W_DL_抽出対象企業店舗年月日].[サーバー名] = @varServerName
		   AND [W_DL_抽出対象企業店舗年月日].[年月日] = @TaishoDate
	
		IF @@error <> 0
		BEGIN
			CLOSE DateCursor;
			DEALLOCATE DateCursor;
			RETURN -1
		END
	
		FETCH NEXT FROM DateCursor
		INTO @TaishoDate;

	END
	
	CLOSE DateCursor;
	DEALLOCATE DateCursor;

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
