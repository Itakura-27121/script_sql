if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_応援入集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_応援入集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



ALTER  PROCEDURE [dbo].[PA_W_DL_応援入集計作成1]
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_応援入集計作成1]
 *  機能概要    : B_応援Fのデータを集計してW_DL_応援入集計へ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 名称変更[PA_W_DL_応援集計作成1] → [PA_W_DL_応援入集計作成1]
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 19.2.5   No.17_088 勤怠大改修PJ_2次（s-682） 勤怠2018対応 by 吉村
 *              : Rev 20.6.18  No.119 【売上データダウンロード】FL管理用データの計算式に応援時間と人件費追加させる（s-1051）  力久
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_応援入集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_応援入集計] ( 
	  [作成日時]
	  , [SESSIONID]
	  , [サーバー名]
	  , [企業CD]
	  , [店舗CD]
	  , [年月日]
	  , [応援先負担交通費]
	  , [応援時間]
	  , [人件費]
	) 
	SELECT
	  [W_DL_抽出対象企業店舗年月日].[作成日時]
	  , [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	  , [W_DL_抽出対象企業店舗年月日].[サーバー名]
	  , [W_DL_抽出対象企業店舗年月日].[企業CD]
	  , [W_DL_抽出対象企業店舗年月日].[店舗CD]
	  , [W_DL_抽出対象企業店舗年月日].[年月日]
	  , CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 応援集計2018.応援先負担交通費 ELSE 応援集計.応援先負担交通費 END AS 応援先負担交通費
	  , CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 応援集計2018.応援時間         ELSE 応援集計.応援時間         END AS 応援時間
	  , CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 応援集計2018.人件費           ELSE 応援集計.人件費           END AS 人件費 
	FROM [W_DL_抽出対象企業店舗年月日] WITH (NOLOCK) 
	  LEFT JOIN [M_勤怠基本] WITH (NOLOCK) 
		ON [M_勤怠基本].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD] 
	  LEFT JOIN ( 
		SELECT
		  [応援].[企業CD]
		  , [応援].[店舗CD]
		  , [応援].[年月日]
		  , SUM(CASE WHEN [応援].[交通費支払元] = 1 THEN [応援].[応援交通費] ELSE 0 END) AS 応援先負担交通費
		  , SUM(ISNULL([応援].[実労働時間], 0)) AS 応援時間
		  , SUM(ISNULL([応援].[人件費]    , 0)) AS 人件費 
		FROM [B_応援F] AS 応援 WITH (NOLOCK) 
		GROUP BY
		  [応援].[企業CD]
		  , [応援].[店舗CD]
		  , [応援].[年月日]
	  ) AS 応援集計 
		ON 応援集計.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD] 
		AND 応援集計.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD] 
		AND 応援集計.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日] 
	  LEFT JOIN ( 
		SELECT
		  [応援実績].[企業CD]
		  , [応援実績].[店舗CD]
		  , [応援実績].[年月日]
		  , SUM(CASE WHEN [応援実績].[交通費支払元] = 1 THEN [応援実績].[応援交通費] ELSE 0 END) AS 応援先負担交通費
		  , SUM(ISNULL([応援実績].[実労働時間], 0)) AS 応援時間
		  , SUM(ISNULL([応援実績].[人件費]    , 0)) AS 人件費 
		FROM [B_応援実績F] AS 応援実績 WITH (NOLOCK) 
		GROUP BY
		  [応援実績].[企業CD]
		  , [応援実績].[店舗CD]
		  , [応援実績].[年月日]
	  ) AS 応援集計2018 
		ON 応援集計2018.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD] 
		AND 応援集計2018.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD] 
		AND 応援集計2018.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日] 
	WHERE
	  [W_DL_抽出対象企業店舗年月日].[SESSIONID] = @varSessionId 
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
