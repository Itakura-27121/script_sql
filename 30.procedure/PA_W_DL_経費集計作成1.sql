if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_経費集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_経費集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_経費集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_経費集計作成1]
 *  機能概要    : F_経費実績Fのデータを集計してW_DL_経費集計へ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_経費集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_経費集計]
	(
	     [SESSIONID]
	    ,[作成日時]
	    ,[サーバー名]
	    ,[企業CD]
	    ,[店舗CD]
	    ,[年月日]
	    ,[販売管理費実績金額]
	    ,[人件費実績金額]
	) 
	SELECT
	     [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	    ,[W_DL_抽出対象企業店舗年月日].[作成日時]
	    ,[W_DL_抽出対象企業店舗年月日].[サーバー名]
	    ,[W_DL_抽出対象企業店舗年月日].[企業CD]
	    ,[W_DL_抽出対象企業店舗年月日].[店舗CD]
	    ,[W_DL_抽出対象企業店舗年月日].[年月日]
	    ,経費集計.販売管理費実績金額
	    ,経費集計.人件費実績金額
	 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
	 LEFT JOIN
	 (SELECT
	     [F_経費実績F].[企業CD]
	    ,[F_経費実績F].[店舗CD]
	    ,[F_経費実績F].[年月日]
	    ,SUM(CASE WHEN [M_科目].[人件費区分] = 0 THEN [F_経費実績F].[実績金額] ELSE 0 END) AS 販売管理費実績金額
	    ,SUM(CASE WHEN [M_科目].[人件費区分] = 1 THEN [F_経費実績F].[実績金額] ELSE 0 END) AS 人件費実績金額
	  FROM [F_経費実績F] WITH(NOLOCK)
	  LEFT JOIN [M_科目] WITH(NOLOCK)
	  ON [M_科目].[企業CD] = [F_経費実績F].[企業CD]
	  AND [M_科目].[科目CD] = [F_経費実績F].[科目CD]
	  GROUP BY
	     [F_経費実績F].[企業CD]
	    ,[F_経費実績F].[店舗CD]
	    ,[F_経費実績F].[年月日]
	 )
	  AS 経費集計
	  ON 経費集計.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND 経費集計.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND 経費集計.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 WHERE [W_DL_抽出対象企業店舗年月日].[SESSIONID] = @varSessionId
	   AND [W_DL_抽出対象企業店舗年月日].[作成日時] = @varCreateDate
	   AND [W_DL_抽出対象企業店舗年月日].[サーバー名] = @varServerName
	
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
