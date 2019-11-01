if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_応援集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_応援集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_応援集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_応援集計作成1]
 *  機能概要    : B_応援Fのデータを集計してW_DL_応援集計へ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 19.2.5   No.17_088 勤怠大改修PJ_2次（s-682） 勤怠2018対応 by 吉村
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_応援集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_応援集計]
	(
	     [SESSIONID]
	    ,[作成日時]
	    ,[サーバー名]
	    ,[企業CD]
	    ,[店舗CD]
	    ,[年月日]
	    ,[応援先負担交通費]
	) 
	SELECT
	     [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	    ,[W_DL_抽出対象企業店舗年月日].[作成日時]
	    ,[W_DL_抽出対象企業店舗年月日].[サーバー名]
	    ,[W_DL_抽出対象企業店舗年月日].[企業CD]
	    ,[W_DL_抽出対象企業店舗年月日].[店舗CD]
	    ,[W_DL_抽出対象企業店舗年月日].[年月日]
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 応援集計2018.応援先負担交通費 ELSE 応援集計.応援先負担交通費 END AS 応援先負担交通費
	 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
	 LEFT JOIN [M_勤怠基本] WITH(NOLOCK)
	   ON [M_勤怠基本].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 LEFT JOIN
	 (SELECT
	     [B_応援F].[企業CD]
	    ,[B_応援F].[店舗CD]
	    ,[B_応援F].[年月日]
	    ,SUM(CASE WHEN [B_応援F].[交通費支払元] = 1 THEN [B_応援F].[応援交通費] ELSE 0 END) AS 応援先負担交通費
	  FROM [B_応援F] WITH(NOLOCK)
	  GROUP BY
	     [B_応援F].[企業CD]
	    ,[B_応援F].[店舗CD]
	    ,[B_応援F].[年月日]
	 )
	  AS 応援集計
	  ON 応援集計.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND 応援集計.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND 応援集計.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 LEFT JOIN
	 (SELECT
	     [B_応援実績F].[企業CD]
	    ,[B_応援実績F].[店舗CD]
	    ,[B_応援実績F].[年月日]
	    ,SUM(CASE WHEN [B_応援実績F].[交通費支払元] = 1 THEN [B_応援実績F].[応援交通費] ELSE 0 END) AS 応援先負担交通費
	  FROM [B_応援実績F] WITH(NOLOCK)
	  GROUP BY
	     [B_応援実績F].[企業CD]
	    ,[B_応援実績F].[店舗CD]
	    ,[B_応援実績F].[年月日]
	 )
	  AS 応援集計2018
	  ON 応援集計2018.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND 応援集計2018.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND 応援集計2018.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日]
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
